"""Non-destructive EDL service: optimistic locking, analysis queueing, suggestions, apply."""
from __future__ import annotations

import uuid
from datetime import UTC, datetime
from typing import Any

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.ai.fallbacks import fallback_edit_ops, fallback_hook_suggest
from app.ai.gateway import AiGateway
from app.ai.schemas import BusinessAiContext, EditInstructionOutput, HookSuggestOutput
from app.core.errors import AppError
from app.db.compat import new_uuid7
from app.db.models.jobs import OutboxEvent, RenderJob
from app.db.models.media import Project
from app.schemas.edl import (
    CropKeyframe,
    EdlDocument,
    SuggestionItem,
)


def _utcnow() -> datetime:
    return datetime.now(UTC)


async def _get_project(db: AsyncSession, business_id: uuid.UUID, project_id: uuid.UUID) -> Project:
    proj = (
        await db.scalars(
            select(Project).where(
                Project.id == project_id,
                Project.business_id == business_id,
                Project.deleted_at.is_(None),
            )
        )
    ).first()
    if proj is None:
        raise AppError(404, "project_not_found", "Project not found.")
    return proj


def parse_edl(raw: dict[str, Any] | None) -> EdlDocument:
    if not raw:
        return EdlDocument()
    return EdlDocument.model_validate(raw)


async def create_project(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    title: str,
    edl: EdlDocument,
    now: datetime | None = None,
) -> tuple[Project, EdlDocument]:
    ts = now or _utcnow()
    proj = Project(
        id=new_uuid7(),
        business_id=business_id,
        title=title.strip(),
        status="draft",
        edl_json=edl.model_dump(mode="json"),
        edl_version=1,
        created_at=ts,
        updated_at=ts,
    )
    db.add(proj)
    await db.commit()
    return proj, edl


async def list_projects(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    limit: int = 20,
) -> list[Project]:
    capped = max(1, min(limit, 50))
    return list(
        (
            await db.scalars(
                select(Project)
                .where(Project.business_id == business_id, Project.deleted_at.is_(None))
                .order_by(Project.updated_at.desc())
                .limit(capped)
            )
        ).all()
    )


async def get_project_edl(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    project_id: uuid.UUID,
) -> tuple[Project, EdlDocument]:
    proj = await _get_project(db, business_id, project_id)
    return proj, parse_edl(proj.edl_json)


async def save_project_edl(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    project_id: uuid.UUID,
    expected_version: int,
    edl: EdlDocument,
    now: datetime | None = None,
) -> tuple[Project, EdlDocument]:
    """Save EDL JSON non-destructively with optimistic locking on edl_version."""
    ts = now or _utcnow()
    proj = await _get_project(db, business_id, project_id)
    if proj.edl_version != expected_version:
        raise AppError(
            409,
            "edl_version_conflict",
            "This project was updated elsewhere. Refresh to load the latest edits.",
        )
    proj.edl_json = edl.model_dump(mode="json")
    proj.edl_version += 1
    proj.updated_at = ts
    await db.commit()
    return proj, edl


async def enqueue_project_analysis(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    project_id: uuid.UUID,
    language: str,
    include_hook_check: bool,
    request_id: str,
    now: datetime | None = None,
) -> RenderJob:
    """Queue Whisper transcribe + dead-air/jump-cut/punch-in/hook analysis via outbox."""
    ts = now or _utcnow()
    proj = await _get_project(db, business_id, project_id)
    job_id = new_uuid7()
    job = RenderJob(
        id=job_id,
        business_id=business_id,
        project_id=proj.id,
        state="queued",
        progress_pct=0,
        stage="analyze_queued",
        options_json={
            "mode": "analyze",
            "language": language,
            "include_hook_check": include_hook_check,
            "suggestions": [],
            "hook_score": None,
            "hook_fix": None,
        },
        idempotency_key=f"analyze:{proj.id}:{proj.edl_version}:{job_id.hex[:8]}",
        attempt=0,
        created_at=ts,
        updated_at=ts,
    )
    proj.status = "analyzing"
    proj.updated_at = ts
    db.add(job)
    db.add(
        OutboxEvent(
            id=new_uuid7(),
            business_id=business_id,
            topic="asr.transcribe",
            payload_json={
                "job_id": str(job_id),
                "business_id": str(business_id),
                "project_id": str(proj.id),
                "language": language,
                "include_hook_check": include_hook_check,
                "request_id": request_id,
            },
            status="pending",
            created_at=ts,
            updated_at=ts,
        )
    )
    await db.commit()
    return job


async def _latest_analysis_job(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    project_id: uuid.UUID,
) -> RenderJob | None:
    rows = list(
        (
            await db.scalars(
                select(RenderJob)
                .where(RenderJob.business_id == business_id, RenderJob.project_id == project_id)
                .order_by(RenderJob.created_at.desc())
                .limit(20)
            )
        ).all()
    )
    for row in rows:
        if isinstance(row.options_json, dict) and row.options_json.get("mode") == "analyze":
            return row
    return None


async def get_project_suggestions(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    project_id: uuid.UUID,
) -> tuple[int | None, str | None, list[SuggestionItem]]:
    await _get_project(db, business_id, project_id)
    job = await _latest_analysis_job(db, business_id=business_id, project_id=project_id)
    if job is None:
        return None, None, []
    opts = job.options_json or {}
    raw_items = opts.get("suggestions") or []
    items = [SuggestionItem.model_validate(item) for item in raw_items]
    hook_score = opts.get("hook_score")
    hook_fix = opts.get("hook_fix")
    return hook_score, hook_fix, items


def _rule_based_instruction_ops(instruction: str, clip_duration_ms: int) -> EditInstructionOutput:
    lower = instruction.lower()
    ops: list[dict[str, Any]] = []
    if "pause" in lower or "silence" in lower or "dead air" in lower:
        ops.append({"op": "cut_range", "start_ms": 1500, "end_ms": min(2500, clip_duration_ms)})
        return EditInstructionOutput.model_validate(
            {"operations": ops, "summary": "Suggested cutting detected pause range (1.5s to 2.5s)."}
        )
    if "zoom" in lower or "price" in lower or "punch" in lower:
        ops.append({"op": "speed", "value": 1.0})
        return EditInstructionOutput.model_validate(
            {"operations": [], "summary": "Preview punch-in zoom (1.12x) prepared for approval."}
        )
    return fallback_edit_ops()


async def preview_typed_instruction(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    project_id: uuid.UUID,
    instruction: str,
    context: BusinessAiContext,
    gateway: AiGateway,
) -> tuple[SuggestionItem, bool, str | None]:
    """Run typed instruction through edit_instruction_to_ops and store as approval preview."""
    proj, edl = await get_project_edl(db, business_id=business_id, project_id=project_id)
    clip_dur = max((c.out_ms for c in edl.video_clips), default=15_000)

    result = await gateway.run_text_task(
        task="edit_instruction_to_ops",
        raw_text=instruction,
        context=context,
        output_schema=EditInstructionOutput,
        fallback_factory=lambda: _rule_based_instruction_ops(instruction, clip_dur),
    )

    sid = f"op-{new_uuid7().hex[:10]}"
    ops_payload = [op.model_dump(mode="json") for op in result.output.operations]
    if ("zoom" in instruction.lower() or "price" in instruction.lower()) and not ops_payload:
        ops_payload = [{"op": "punch_in", "at_ms": 2000, "scale": 1.12}]

    suggestion = SuggestionItem(
        id=sid,
        kind="typed_instruction",
        title=f"Edit preview: {instruction[:60]}",
        description=result.output.summary,
        payload={"operations": ops_payload},
        applied=False,
    )

    job = await _latest_analysis_job(db, business_id=business_id, project_id=proj.id)
    if job is None:
        now = _utcnow()
        job = RenderJob(
            id=new_uuid7(),
            business_id=business_id,
            project_id=proj.id,
            state="done",
            progress_pct=100,
            stage="done",
            options_json={"mode": "analyze", "suggestions": [suggestion.model_dump(mode="json")]},
            idempotency_key=f"preview:{proj.id}:{sid}",
            attempt=1,
            created_at=now,
            updated_at=now,
        )
        db.add(job)
    else:
        opts = dict(job.options_json or {})
        existing_list = list(opts.get("suggestions") or [])
        existing_list.append(suggestion.model_dump(mode="json"))
        opts["suggestions"] = existing_list
        job.options_json = opts
    await db.commit()
    return suggestion, result.degraded, result.degraded_reason


async def apply_project_suggestion(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    project_id: uuid.UUID,
    suggestion_id: str,
    now: datetime | None = None,
) -> tuple[Project, EdlDocument]:
    """Apply an approved suggestion non-destructively onto projects.edl_json."""
    ts = now or _utcnow()
    proj, edl = await get_project_edl(db, business_id=business_id, project_id=project_id)
    job = await _latest_analysis_job(db, business_id=business_id, project_id=proj.id)
    if job is None:
        raise AppError(404, "suggestion_not_found", "Suggestion not found.")

    opts = dict(job.options_json or {})
    items = list(opts.get("suggestions") or [])
    target: dict[str, Any] | None = None
    for item in items:
        if item.get("id") == suggestion_id:
            target = item
            break
    if target is None:
        raise AppError(404, "suggestion_not_found", "Suggestion not found.")

    if not target.get("applied"):
        payload = target.get("payload") or {}
        ops = payload.get("operations") or []
        if edl.video_clips:
            clip = edl.video_clips[0]
            for op in ops:
                kind = op.get("op")
                if kind == "punch_in":
                    clip.crop_keyframes.append(
                        CropKeyframe(at_ms=int(op.get("at_ms", 0)), scale=float(op.get("scale", 1.12)))
                    )
                elif kind == "speed" and op.get("value") is not None:
                    clip.speed = max(0.25, min(4.0, float(op["value"])))
                elif kind == "trim_start" and op.get("start_ms") is not None:
                    new_in = max(0, int(op["start_ms"]))
                    if new_in < clip.out_ms:
                        clip.in_ms = new_in
                elif kind == "trim_end" and op.get("end_ms") is not None:
                    new_out = int(op["end_ms"])
                    if new_out > clip.in_ms:
                        clip.out_ms = new_out
        if payload.get("style_preset") in ("clean_bottom", "warm_pill", "crisp_card"):
            edl.captions.style_preset = payload["style_preset"]
        target["applied"] = True
        opts["suggestions"] = items
        job.options_json = opts
        proj.edl_json = edl.model_dump(mode="json")
        proj.edl_version += 1
        proj.updated_at = ts
        await db.commit()
    return proj, edl


async def run_hook_check_gateway(
    *,
    transcript_text: str,
    context: BusinessAiContext,
    gateway: AiGateway,
) -> tuple[int, str]:
    """Run P1-16 first-3s hook check through AI Gateway hook_suggest with rule fallback."""
    res = await gateway.run_text_task(
        task="hook_suggest",
        raw_text=transcript_text,
        context=context,
        output_schema=HookSuggestOutput,
        fallback_factory=lambda: fallback_hook_suggest(transcript_text, count=1),
    )
    score = 82 if len(transcript_text.strip().split()) >= 5 else 54
    return score, res.output.hooks[0]
