"""Job state machine, idempotent creation, friendly error mapping, cancel, and SSE stream."""
from __future__ import annotations

import asyncio
import json
import uuid
from collections.abc import AsyncIterator
from datetime import UTC, datetime
from typing import Any

from redis.asyncio import Redis
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_settings
from app.core.errors import AppError
from app.db.compat import new_uuid7
from app.db.models.jobs import OutboxEvent, RenderJob
from app.schemas.jobs import JobCreateBody

ALLOWED_JOB_TRANSITIONS: dict[str, frozenset[str]] = {
    "queued": frozenset({"running", "cancelled"}),
    "running": frozenset({"partial", "done", "failed", "queued", "cancelled"}),
    "partial": frozenset({"queued", "running", "done", "failed", "cancelled"}),
    "done": frozenset(),
    "failed": frozenset({"queued"}),
    "cancelled": frozenset(),
}

TERMINAL_JOB_STATES = frozenset({"done", "failed", "cancelled"})

# Friendly, blame-free error messages (zero em dashes).
FRIENDLY_JOB_ERRORS: dict[str, str] = {
    "low_storage": "Storage is running low right now. Please try again shortly.",
    "bad_file": "This clip could not be read. Try exporting or recording it again.",
    "timeout": "This step took too long. Your existing files are safe. Please retry.",
    "cancelled": "Stopped at your request. Any files already finished were kept.",
    "sms_delivery_failed": "We could not deliver your code right now. Please try again.",
    "internal_error": "Something unexpected happened. Your work is safe. Please retry.",
}


def friendly_job_message(error_code: str | None) -> str | None:
    if not error_code:
        return None
    return FRIENDLY_JOB_ERRORS.get(error_code, FRIENDLY_JOB_ERRORS["internal_error"])


def validate_job_transition(current: str, target: str) -> None:
    allowed = ALLOWED_JOB_TRANSITIONS.get(current, frozenset())
    if target not in allowed:
        raise AppError(409, "invalid_job_transition", f"Cannot move job from {current} to {target}.")


def cancel_flag_key(job_id: uuid.UUID | str) -> str:
    return f"job:{job_id}:cancel"


def progress_channel(job_id: uuid.UUID | str) -> str:
    return f"job:{job_id}:progress"


def _utcnow() -> datetime:
    return datetime.now(UTC)


async def create_job_idempotent(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    body: JobCreateBody,
    request_id: str,
    settings: Settings | None = None,
    now: datetime | None = None,
) -> tuple[RenderJob, int | None, bool]:
    """Create a render job once per idempotency_key (double tap returns existing job).

    Also checks per-business concurrency cap (default 2) and global cap via env.
    """
    s = settings or get_settings()
    ts = now or _utcnow()

    existing = (
        await db.scalars(
            select(RenderJob).where(
                RenderJob.idempotency_key == body.idempotency_key,
                RenderJob.business_id == business_id,
            )
        )
    ).first()
    if existing is not None:
        return existing, None, False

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
    queue_position: int | None = None
    if running_biz >= s.worker_max_jobs_per_business or queued_global > 0:
        queue_position = queued_global + 1

    job_id = new_uuid7()
    job = RenderJob(
        id=job_id,
        business_id=business_id,
        project_id=body.project_id,
        state="queued",
        progress_pct=0,
        stage="queued",
        options_json=body.options_json,
        idempotency_key=body.idempotency_key,
        attempt=0,
        created_at=ts,
        updated_at=ts,
    )
    db.add(job)
    db.add(
        OutboxEvent(
            id=new_uuid7(),
            business_id=business_id,
            topic=f"queue.{body.queue}.job",
            payload_json={
                "job_id": str(job_id),
                "business_id": str(business_id),
                "project_id": str(body.project_id),
                "queue": body.queue,
                "request_id": request_id,
                "idempotency_key": body.idempotency_key,
            },
            status="pending",
            created_at=ts,
            updated_at=ts,
        )
    )
    await db.commit()
    return job, queue_position, True


async def get_job_for_business(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    job_id: uuid.UUID,
) -> RenderJob:
    job = (
        await db.scalars(
            select(RenderJob).where(RenderJob.id == job_id, RenderJob.business_id == business_id)
        )
    ).first()
    if job is None:
        raise AppError(404, "job_not_found", "Job not found.")
    return job


async def cancel_job(
    db: AsyncSession,
    *,
    redis_client: Redis,
    business_id: uuid.UUID,
    job_id: uuid.UUID,
    now: datetime | None = None,
) -> RenderJob:
    """Set cancel flag for worker to stop between stages while keeping completed outputs."""
    ts = now or _utcnow()
    job = await get_job_for_business(db, business_id=business_id, job_id=job_id)
    if job.state in TERMINAL_JOB_STATES:
        return job

    await redis_client.set(cancel_flag_key(job_id), "1", ex=86400)
    if job.state == "queued":
        validate_job_transition(job.state, "cancelled")
        job.state = "cancelled"
        job.stage = "cancelled"
        job.error_code = "cancelled"
        job.finished_at = ts
        job.updated_at = ts
        await db.commit()
    await redis_client.publish(
        progress_channel(job_id),
        json.dumps(
            {
                "job_id": str(job_id),
                "state": job.state,
                "progress_pct": job.progress_pct,
                "stage": job.stage or "cancel_requested",
                "cancel_requested": True,
            }
        ),
    )
    return job


async def stream_job_events_sse(
    *,
    redis_client: Redis,
    job_id: uuid.UUID,
    initial_snapshot: dict[str, Any],
    max_events: int = 120,
    idle_timeout_seconds: float = 15.0,
) -> AsyncIterator[str]:
    """Stream SSE progress events from Redis pub/sub, stopping on terminal state."""
    yield f"data: {json.dumps(initial_snapshot)}\n\n"
    if initial_snapshot.get("state") in TERMINAL_JOB_STATES:
        return

    pubsub = redis_client.pubsub()
    channel = progress_channel(job_id)
    await pubsub.subscribe(channel)
    try:
        sent = 0
        while sent < max_events:
            msg = await asyncio.wait_for(
                pubsub.get_message(ignore_subscribe_messages=True, timeout=1.0),
                timeout=idle_timeout_seconds,
            )
            if msg is None:
                await asyncio.sleep(0.05)
                continue
            raw = msg.get("data")
            text = raw.decode("utf-8") if isinstance(raw, bytes) else str(raw)
            yield f"data: {text}\n\n"
            sent += 1
            try:
                parsed = json.loads(text)
                if parsed.get("state") in TERMINAL_JOB_STATES:
                    return
            except json.JSONDecodeError:
                continue
    except TimeoutError:
        yield "event: keepalive\ndata: {}\n\n"
    finally:
        await pubsub.unsubscribe(channel)
        await pubsub.aclose()
