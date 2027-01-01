"""Step 9 render generation service: Policy Shield gate, atomic quota check, output fan-out, and P1-21 retry."""
from __future__ import annotations

import uuid
from datetime import UTC, datetime
from typing import Any

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_settings
from app.core.errors import AppError
from app.db.compat import new_uuid7
from app.db.models.billing_ai_audit import AuditLog, Plan, Subscription, UsageEvent
from app.db.models.business import Business
from app.db.models.jobs import OutboxEvent, PolicyCheck, RenderJob, RenderOutput
from app.db.models.media import Project
from app.schemas.render import GenerateOptions, RenderOutputKind
from app.services.jobs import validate_job_transition

_FREE_MONTHLY_VIDEOS = 3
_FREE_PLAN_CODE = "free"


def _utcnow() -> datetime:
    return datetime.now(UTC)


def expand_render_output_specs(options: GenerateOptions) -> list[tuple[RenderOutputKind, str | None]]:
    """Expand generate options into deterministic (kind, variant) output rows."""
    specs: list[tuple[RenderOutputKind, str | None]] = [("reel_mp4", "9:16")]
    if options.square_1_1:
        specs.append(("square_mp4", "1:1"))
    if options.cover_with_logo:
        specs.append(("cover_jpg", "cover"))
    if options.srt:
        specs.append(("captions_srt", "srt"))
    if options.mp3:
        specs.append(("audio_mp3", "mp3"))
    if options.hindi_version:
        specs.append(("lang_variant", "hi"))
    if options.english_version:
        specs.append(("lang_variant", "en"))
    if options.hook_variants:
        specs.extend(
            [
                ("hook_variant", "hook_1"),
                ("hook_variant", "hook_2"),
                ("hook_variant", "hook_3"),
            ]
        )
    return specs


def _variant_map_from_job(job: RenderJob) -> dict[str, str]:
    raw_outputs = job.options_json.get("outputs", []) if isinstance(job.options_json, dict) else []
    mapping: dict[str, str] = {}
    if isinstance(raw_outputs, list):
        for item in raw_outputs:
            if isinstance(item, dict) and item.get("output_id") and item.get("variant"):
                mapping[str(item["output_id"])] = str(item["variant"])
    return mapping


async def _resolve_active_plan(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    now: datetime,
) -> tuple[str, int | None, bool, datetime]:
    """Return (plan_code, monthly_videos, watermark_free, period_start)."""
    row = (
        await db.execute(
            select(Subscription, Plan)
            .join(Plan, Plan.id == Subscription.plan_id)
            .where(
                Subscription.business_id == business_id,
                Subscription.status.in_(("active", "trialing")),
            )
            .order_by(Subscription.period_end.desc())
            .limit(1)
        )
    ).first()
    if row is not None:
        sub, plan = row
        return str(plan.code), plan.monthly_videos, bool(plan.watermark_free), sub.period_start

    month_start = now.replace(day=1, hour=0, minute=0, second=0, microsecond=0)
    return _FREE_PLAN_CODE, _FREE_MONTHLY_VIDEOS, False, month_start


async def _check_policy_shield(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    project_id: uuid.UUID,
) -> None:
    """Block generate only when latest Policy Shield check returned result='block'."""
    latest = (
        await db.scalars(
            select(PolicyCheck)
            .where(
                PolicyCheck.business_id == business_id,
                PolicyCheck.project_id == project_id,
            )
            .order_by(PolicyCheck.created_at.desc())
            .limit(1)
        )
    ).first()
    if latest is not None and latest.result == "block":
        raise AppError(
            409,
            "policy_shield_blocked",
            "Policy Shield flagged an issue to review before exporting. Nothing was changed.",
        )


async def create_generate_job(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    user_id: uuid.UUID,
    project_id: uuid.UUID,
    idempotency_key: str,
    options: GenerateOptions,
    request_id: str,
    ip: str | None = None,
    ua: str | None = None,
    settings: Settings | None = None,
    now: datetime | None = None,
) -> tuple[RenderJob, list[RenderOutput], dict[str, str], str, bool, int | None, bool]:
    """Create a render job and one render_output row per option atomically.

    Checks idempotency first, then Policy Shield (Step 10), then quota (Step 12).
    """
    s = settings or get_settings()
    ts = now or _utcnow()

    project = (
        await db.scalars(
            select(Project).where(
                Project.id == project_id,
                Project.business_id == business_id,
                Project.deleted_at.is_(None),
            )
        )
    ).first()
    if project is None:
        raise AppError(404, "project_not_found", "Project not found.")

    # Idempotency check BEFORE quota charge so double taps never bill twice.
    existing = (
        await db.scalars(
            select(RenderJob).where(
                RenderJob.business_id == business_id,
                RenderJob.idempotency_key == idempotency_key,
            )
        )
    ).first()
    if existing is not None:
        existing_outputs = list(
            (
                await db.scalars(
                    select(RenderOutput).where(
                        RenderOutput.business_id == business_id,
                        RenderOutput.render_job_id == existing.id,
                    )
                )
            ).all()
        )
        plan_code = str(existing.options_json.get("plan_code", _FREE_PLAN_CODE))
        wm_free = bool(existing.options_json.get("watermark_free", False))
        return (
            existing,
            existing_outputs,
            _variant_map_from_job(existing),
            plan_code,
            wm_free,
            None,
            False,
        )

    await _check_policy_shield(db, business_id=business_id, project_id=project_id)

    # Atomic quota lock on the tenant row (prevents concurrent double-spend on Free plan).
    await db.scalars(
        select(Business.id).where(Business.id == business_id).with_for_update()
    )
    plan_code, monthly_limit, watermark_free, period_start = await _resolve_active_plan(
        db,
        business_id=business_id,
        now=ts,
    )
    if monthly_limit is not None:
        used = int(
            (
                await db.scalar(
                    select(func.coalesce(func.sum(UsageEvent.units), 0)).where(
                        UsageEvent.business_id == business_id,
                        UsageEvent.kind == "render_video",
                        UsageEvent.created_at >= period_start,
                    )
                )
            )
            or 0
        )
        if used >= monthly_limit:
            if ts.month == 12:
                resets_on = ts.replace(year=ts.year + 1, month=1, day=1, hour=0, minute=0, second=0, microsecond=0)
            else:
                resets_on = ts.replace(month=ts.month + 1, day=1, hour=0, minute=0, second=0, microsecond=0)
            raise AppError(
                402,
                "quota_exceeded",
                f"You have used all {monthly_limit} videos on your {plan_code} plan for this period.",
                extra={
                    "plan_code": plan_code,
                    "used": used,
                    "limit": monthly_limit,
                    "resets_on": resets_on.isoformat(),
                    "upgrade_plan": "studio",
                    "upgrade_cta": "Upgrade to Studio for unlimited watermark-free 1080p videos.",
                    "billing_enabled": s.billing_enabled,
                    "watermark_free_on_upgrade": True,
                },
            )

    running_biz = int(
        (
            await db.scalar(
                select(func.count()).select_from(RenderJob).where(
                    RenderJob.business_id == business_id,
                    RenderJob.state == "running",
                )
            )
        )
        or 0
    )
    queued_biz = int(
        (
            await db.scalar(
                select(func.count()).select_from(RenderJob).where(
                    RenderJob.business_id == business_id,
                    RenderJob.state == "queued",
                )
            )
        )
        or 0
    )
    if queued_biz >= s.worker_max_queued_jobs_per_business:
        raise AppError(
            429,
            "business_queue_limit",
            f"You already have {queued_biz} videos waiting in line. Please wait for one to finish.",
        )
    queued_global = int(
        (
            await db.scalar(
                select(func.count()).select_from(RenderJob).where(RenderJob.state == "queued")
            )
        )
        or 0
    )
    if queued_global >= s.worker_global_max_queued_jobs:
        raise AppError(
            429,
            "queue_full",
            "Our render queue is temporarily full. Please try again in a few minutes.",
        )
    queue_position = (
        (queued_global + 1)
        if (running_biz >= s.worker_max_jobs_per_business or queued_global > 0)
        else None
    )

    job_id = new_uuid7()
    specs = expand_render_output_specs(options)
    output_rows: list[RenderOutput] = []
    output_manifest: list[dict[str, Any]] = []
    variant_map: dict[str, str] = {}

    for kind, variant in specs:
        out_id = new_uuid7()
        out_row = RenderOutput(
            id=out_id,
            business_id=business_id,
            render_job_id=job_id,
            kind=kind,
            state="queued",
            created_at=ts,
            updated_at=ts,
        )
        output_rows.append(out_row)
        output_manifest.append({"output_id": str(out_id), "kind": kind, "variant": variant})
        if variant is not None:
            variant_map[str(out_id)] = variant

    options_json: dict[str, Any] = {
        "edl_version": project.edl_version,
        "plan_code": plan_code,
        "watermark_free": watermark_free,
        "reel_mark_required": not watermark_free,
        "forbid_tailored_for_text": True,
        "max_threads": s.render_ffmpeg_threads,
        "timeout_seconds": s.render_job_timeout_seconds,
        "memory_limit_mb": s.render_memory_limit_mb,
        "request_id": request_id,
        "outputs": output_manifest,
    }

    job = RenderJob(
        id=job_id,
        business_id=business_id,
        project_id=project_id,
        state="queued",
        progress_pct=0,
        stage="queued",
        options_json=options_json,
        idempotency_key=idempotency_key,
        attempt=0,
        created_at=ts,
        updated_at=ts,
    )
    db.add(job)
    await db.flush()
    for out_row in output_rows:
        db.add(out_row)

    # Atomic quota reservation event in the same transaction.
    db.add(
        UsageEvent(
            id=new_uuid7(),
            business_id=business_id,
            kind="render_video",
            units=1,
            created_at=ts,
            updated_at=ts,
        )
    )
    db.add(
        OutboxEvent(
            id=new_uuid7(),
            business_id=business_id,
            topic="render.job",
            payload_json={
                "job_id": str(job_id),
                "business_id": str(business_id),
                "project_id": str(project_id),
                "queue": s.queue_render_name,
                "request_id": request_id,
                "enqueued_at": ts.isoformat(),
                "watermark_free": watermark_free,
                "output_ids": [str(r.id) for r in output_rows],
            },
            status="pending",
            created_at=ts,
            updated_at=ts,
        )
    )
    db.add(
        AuditLog(
            id=new_uuid7(),
            user_id=user_id,
            business_id=business_id,
            action="export.generate_requested",
            ip=ip,
            ua=ua,
            created_at=ts,
            updated_at=ts,
        )
    )
    await db.commit()
    return job, output_rows, variant_map, plan_code, watermark_free, queue_position, True


async def retry_failed_outputs(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    user_id: uuid.UUID,
    job_id: uuid.UUID,
    request_id: str,
    ip: str | None = None,
    ua: str | None = None,
    settings: Settings | None = None,
    now: datetime | None = None,
) -> tuple[RenderJob, list[uuid.UUID], int]:
    """P1-21 targeted retry: re-queue ONLY failed render_output rows, keeping done outputs."""
    s = settings or get_settings()
    ts = now or _utcnow()

    job = (
        await db.scalars(
            select(RenderJob).where(
                RenderJob.id == job_id,
                RenderJob.business_id == business_id,
            )
        )
    ).first()
    if job is None:
        raise AppError(404, "job_not_found", "Job not found.")
    if job.state not in ("partial", "failed"):
        raise AppError(409, "invalid_job_transition", f"Cannot retry failed outputs from state {job.state}.")

    outputs = list(
        (
            await db.scalars(
                select(RenderOutput).where(
                    RenderOutput.business_id == business_id,
                    RenderOutput.render_job_id == job.id,
                )
            )
        ).all()
    )
    failed_outputs = [o for o in outputs if o.state == "failed"]
    kept_done = sum(1 for o in outputs if o.state == "done")
    if not failed_outputs:
        raise AppError(409, "no_failed_outputs", "No failed outputs remain to retry.")

    validate_job_transition(job.state, "queued")
    job.state = "queued"
    job.stage = "retrying_failed"
    job.error_code = None
    job.finished_at = None
    job.updated_at = ts

    retried_ids: list[uuid.UUID] = []
    for out_row in failed_outputs:
        out_row.state = "queued"
        out_row.error_code = None
        out_row.updated_at = ts
        retried_ids.append(out_row.id)

    db.add(
        OutboxEvent(
            id=new_uuid7(),
            business_id=business_id,
            topic="render.job",
            payload_json={
                "job_id": str(job.id),
                "business_id": str(business_id),
                "project_id": str(job.project_id),
                "queue": s.queue_render_name,
                "request_id": request_id,
                "enqueued_at": ts.isoformat(),
                "only_output_ids": [str(oid) for oid in retried_ids],
            },
            status="pending",
            created_at=ts,
            updated_at=ts,
        )
    )
    db.add(
        AuditLog(
            id=new_uuid7(),
            user_id=user_id,
            business_id=business_id,
            action="export.retry_failed_requested",
            ip=ip,
            ua=ua,
            created_at=ts,
            updated_at=ts,
        )
    )
    await db.commit()
    return job, retried_ids, kept_done
