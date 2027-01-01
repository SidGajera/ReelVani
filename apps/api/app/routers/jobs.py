"""Step 6 job creation, polling, SSE progress stream, and cancellation endpoints."""
from __future__ import annotations

import uuid
from datetime import UTC, datetime

from fastapi import APIRouter, Depends, Request, Response
from fastapi.responses import StreamingResponse
from redis.asyncio import Redis
from sqlalchemy import select

from app.core.errors import AppError
from app.core.redis import get_redis
from app.db.compat import new_uuid7
from app.db.models.jobs import OutboxEvent, RenderJob, RenderOutput
from app.deps.auth import BusinessContext, get_current_business
from app.schemas.jobs import (
    DownloadAllResponse,
    JobCancelResponse,
    JobCreateBody,
    JobOutputItem,
    JobResponse,
)
from app.services.jobs import (
    cancel_job,
    create_job_idempotent,
    friendly_job_message,
    get_job_for_business,
    stream_job_events_sse,
)

router = APIRouter(prefix="/jobs", tags=["jobs"])


def _to_job_response(
    job: RenderJob,
    queue_position: int | None = None,
    outputs: list[RenderOutput] | None = None,
) -> JobResponse:
    variant_map: dict[str, str] = {}
    raw_manifest = job.options_json.get("outputs", []) if isinstance(job.options_json, dict) else []
    if isinstance(raw_manifest, list):
        for item in raw_manifest:
            if isinstance(item, dict) and item.get("output_id") and item.get("variant"):
                variant_map[str(item["output_id"])] = str(item["variant"])
    out_items = [
        JobOutputItem(
            id=o.id,
            kind=o.kind,
            variant=variant_map.get(str(o.id)),
            state=o.state,  # type: ignore[arg-type]
            asset_id=o.asset_id,
            error_code=o.error_code,
            progress_pct=100 if o.state == "done" else (job.progress_pct if o.state == "running" else 0),
        )
        for o in (outputs or [])
    ]
    return JobResponse(
        id=job.id,
        business_id=job.business_id,
        project_id=job.project_id,
        state=job.state,  # type: ignore[arg-type]
        progress_pct=job.progress_pct,
        stage=job.stage,
        attempt=job.attempt,
        error_code=job.error_code,
        friendly_message=(
            friendly_job_message(job.error_code)
            or (
                f"You are number {queue_position} in line."
                if queue_position is not None
                else None
            )
        ),
        queue_position=queue_position,
        outputs=out_items,
        started_at=job.started_at,
        finished_at=job.finished_at,
        created_at=job.created_at,
    )


@router.post(
    "",
    response_model=JobResponse,
    status_code=202,
    summary="Create an idempotent background job (double tap returns existing job)",
)
async def post_job(
    body: JobCreateBody,
    request: Request,
    response: Response,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> JobResponse:
    rid = getattr(request.state, "request_id", "-")
    job, queue_pos, created = await create_job_idempotent(
        ctx.db,
        business_id=ctx.business_id,
        body=body,
        request_id=rid,
    )
    if not created:
        response.status_code = 200
    return _to_job_response(job, queue_position=queue_pos)


@router.get(
    "/active",
    summary="List the active business's running and queued jobs for mobile resync on app open",
)
async def list_active_jobs(
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> dict[str, list[JobResponse]]:
    rows = list(
        (
            await ctx.db.scalars(
                select(RenderJob)
                .where(
                    RenderJob.business_id == ctx.business_id,
                    RenderJob.state.in_(("queued", "running")),
                )
                .order_by(RenderJob.created_at.desc())
                .limit(50)
            )
        ).all()
    )
    items: list[JobResponse] = []
    for job in rows:
        outputs = list(
            (
                await ctx.db.scalars(
                    select(RenderOutput).where(
                        RenderOutput.render_job_id == job.id,
                        RenderOutput.business_id == ctx.business_id,
                    )
                )
            ).all()
        )
        items.append(_to_job_response(job, outputs=outputs))
    return {"items": items}


@router.get(
    "/{job_id}",
    response_model=JobResponse,
    summary="Poll job progress, stage, and per-output states (SSE fallback)",
)
async def get_job(
    job_id: uuid.UUID,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> JobResponse:
    job = await get_job_for_business(ctx.db, business_id=ctx.business_id, job_id=job_id)
    outputs = list(
        (
            await ctx.db.scalars(
                select(RenderOutput).where(
                    RenderOutput.render_job_id == job.id,
                    RenderOutput.business_id == ctx.business_id,
                )
            )
        ).all()
    )
    return _to_job_response(job, outputs=outputs)


@router.post(
    "/{job_id}/download-all",
    response_model=DownloadAllResponse,
    status_code=202,
    summary="Queue a worker-built ZIP containing all completed outputs for a job",
)
async def post_job_download_all(
    job_id: uuid.UUID,
    request: Request,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> DownloadAllResponse:
    job = await get_job_for_business(ctx.db, business_id=ctx.business_id, job_id=job_id)
    outputs = list(
        (
            await ctx.db.scalars(
                select(RenderOutput).where(
                    RenderOutput.render_job_id == job.id,
                    RenderOutput.business_id == ctx.business_id,
                )
            )
        ).all()
    )
    done_asset_ids = [str(o.asset_id) for o in outputs if o.state == "done" and o.asset_id is not None]
    if not done_asset_ids:
        raise AppError(409, "no_ready_outputs", "No finished outputs are ready to bundle yet.")
    ts = datetime.now(UTC)
    rid = getattr(request.state, "request_id", "-")
    ctx.db.add(
        OutboxEvent(
            id=new_uuid7(),
            business_id=ctx.business_id,
            topic="export.zip_build",
            payload_json={
                "job_id": str(job.id),
                "business_id": str(ctx.business_id),
                "asset_ids": done_asset_ids,
                "request_id": rid,
            },
            status="pending",
            created_at=ts,
            updated_at=ts,
        )
    )
    await ctx.db.commit()
    return DownloadAllResponse(job_id=job.id, output_count=len(done_asset_ids))


@router.get(
    "/{job_id}/events",
    summary="Stream job progress via Server-Sent Events (falls back to GET /jobs/{id})",
)
async def get_job_events(
    job_id: uuid.UUID,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
    redis_client: Redis = Depends(get_redis),  # noqa: B008
) -> StreamingResponse:
    job = await get_job_for_business(ctx.db, business_id=ctx.business_id, job_id=job_id)
    initial = {
        "job_id": str(job.id),
        "state": job.state,
        "progress_pct": job.progress_pct,
        "stage": job.stage,
        "error_code": job.error_code,
        "friendly_message": friendly_job_message(job.error_code),
    }
    return StreamingResponse(
        stream_job_events_sse(
            redis_client=redis_client,
            job_id=job.id,
            initial_snapshot=initial,
        ),
        media_type="text/event-stream",
        headers={"Cache-Control": "no-store", "X-Accel-Buffering": "no"},
    )


@router.post(
    "/{job_id}/cancel",
    response_model=JobCancelResponse,
    summary="Request cancellation between stages (keeps completed files)",
)
async def post_job_cancel(
    job_id: uuid.UUID,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
    redis_client: Redis = Depends(get_redis),  # noqa: B008
) -> JobCancelResponse:
    job = await cancel_job(
        ctx.db,
        redis_client=redis_client,
        business_id=ctx.business_id,
        job_id=job_id,
    )
    return JobCancelResponse(
        id=job.id,
        state=job.state,  # type: ignore[arg-type]
        cancel_requested=True,
        kept_existing_outputs=True,
    )
