"""Step 6 job creation, polling, SSE progress stream, and cancellation endpoints."""
from __future__ import annotations

import uuid

from fastapi import APIRouter, Depends, Request, Response
from fastapi.responses import StreamingResponse
from redis.asyncio import Redis

from app.core.redis import get_redis
from app.db.models.jobs import RenderJob
from app.deps.auth import BusinessContext, get_current_business
from app.schemas.jobs import JobCancelResponse, JobCreateBody, JobResponse
from app.services.jobs import (
    cancel_job,
    create_job_idempotent,
    friendly_job_message,
    get_job_for_business,
    stream_job_events_sse,
)

router = APIRouter(prefix="/jobs", tags=["jobs"])


def _to_job_response(job: RenderJob, queue_position: int | None = None) -> JobResponse:
    return JobResponse(
        id=job.id,
        business_id=job.business_id,
        project_id=job.project_id,
        state=job.state,  # type: ignore[arg-type]
        progress_pct=job.progress_pct,
        stage=job.stage,
        attempt=job.attempt,
        error_code=job.error_code,
        friendly_message=friendly_job_message(job.error_code),
        queue_position=queue_position,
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
    "/{job_id}",
    response_model=JobResponse,
    summary="Poll job progress and friendly status (SSE fallback)",
)
async def get_job(
    job_id: uuid.UUID,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> JobResponse:
    job = await get_job_for_business(ctx.db, business_id=ctx.business_id, job_id=job_id)
    return _to_job_response(job)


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
