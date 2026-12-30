"""Transactional outbox dispatcher (safe on multiple instances via SKIP LOCKED).

Enqueues directly through arq (`enqueue_job`) to the matching queue and function name.
Runs as the low-privilege `reelvani_outbox` role (narrow rule-t5 policy on outbox_events
ONLY, never a bypassrls role).
"""
from __future__ import annotations

import logging
from collections.abc import Awaitable, Callable
from dataclasses import dataclass
from typing import Any, Protocol

from redis.asyncio import Redis

from worker.dlq import push_dead_letter
from worker.queues import QUEUE_ASR, QUEUE_MEDIA, QUEUE_RENDER, route_topic_to_queue

log = logging.getLogger("reelvani.worker.outbox")

QUEUE_TO_FUNCTION: dict[str, str] = {
    QUEUE_MEDIA: "run_media_job",
    QUEUE_ASR: "run_asr_job",
    QUEUE_RENDER: "run_render_job",
}

# Safe for multiple concurrent dispatcher instances (never double-dispatches).
CLAIM_PENDING_OUTBOX_SQL = (
    "SELECT id, business_id, topic, payload_json "
    "FROM outbox_events "
    "WHERE status = 'pending' "
    "ORDER BY created_at ASC "
    "LIMIT :batch_size "
    "FOR UPDATE SKIP LOCKED"
)

MARK_DISPATCHED_SQL = (
    "UPDATE outbox_events "
    "SET status = 'dispatched', dispatched_at = now(), updated_at = now() "
    "WHERE id = :event_id"
)

MARK_FAILED_SQL = (
    "UPDATE outbox_events "
    "SET status = 'failed', updated_at = now() "
    "WHERE id = :event_id"
)

# Positional parameter variants for direct asyncpg execution.
CLAIM_PENDING_OUTBOX_ASYNCPG_SQL = (
    "SELECT id, business_id, topic, payload_json "
    "FROM outbox_events "
    "WHERE status = 'pending' "
    "ORDER BY created_at ASC "
    "LIMIT $1 "
    "FOR UPDATE SKIP LOCKED"
)

MARK_DISPATCHED_ASYNCPG_SQL = (
    "UPDATE outbox_events "
    "SET status = 'dispatched', dispatched_at = now(), updated_at = now() "
    "WHERE id = $1::uuid"
)

MARK_FAILED_ASYNCPG_SQL = (
    "UPDATE outbox_events "
    "SET status = 'failed', updated_at = now() "
    "WHERE id = $1::uuid"
)


class ArqEnqueuer(Protocol):
    async def enqueue_job(
        self,
        function: str,
        *args: Any,
        _job_id: str | None = None,
        _queue_name: str | None = None,
        **kwargs: Any,
    ) -> Any: ...


@dataclass(frozen=True)
class OutboxRow:
    id: str
    business_id: str | None
    topic: str
    payload_json: dict[str, Any]


EnqueueFn = Callable[[str, dict[str, Any]], Awaitable[None]]


async def enqueue_to_arq(arq_pool: ArqEnqueuer, queue: str, envelope: dict[str, Any]) -> None:
    """Enqueue JSON envelope onto the exact arq queue and worker function."""
    fn_name = QUEUE_TO_FUNCTION.get(queue)
    if fn_name is None:
        raise ValueError(f"Unknown arq queue: {queue}")
    arq_job_id = f"{envelope.get('topic', 'job')}:{envelope.get('event_id', envelope.get('job_id', ''))}"
    await arq_pool.enqueue_job(
        fn_name,
        envelope,
        _queue_name=queue,
        _job_id=arq_job_id,
    )


async def dispatch_outbox_batch(
    rows: list[OutboxRow],
    *,
    redis_client: Redis,
    mark_dispatched: Callable[[str], Awaitable[None]],
    mark_failed: Callable[[str], Awaitable[None]],
    enqueue_fn: EnqueueFn | None = None,
    arq_pool: ArqEnqueuer | None = None,
) -> tuple[int, int]:
    """Route claimed outbox rows to media/asr/render arq queues; send failures to DLQ."""
    if enqueue_fn is not None:
        sender = enqueue_fn
    elif arq_pool is not None:
        pool_ref = arq_pool

        async def _arq_send(queue: str, payload: dict[str, Any]) -> None:
            await enqueue_to_arq(pool_ref, queue, payload)

        sender = _arq_send
    else:
        raise ValueError("dispatch_outbox_batch requires either arq_pool or enqueue_fn")

    dispatched = 0
    failed = 0
    for row in rows:
        queue = route_topic_to_queue(row.topic)
        envelope = {
            "event_id": row.id,
            "business_id": row.business_id,
            "topic": row.topic,
            "payload": row.payload_json,
            "job_id": str(row.payload_json.get("job_id") or row.id),
        }
        try:
            await sender(queue, envelope)
            await mark_dispatched(row.id)
            dispatched += 1
        except Exception as exc:  # noqa: BLE001
            failed += 1
            log.error(
                "outbox dispatch failed topic=%s error_class=%s",
                row.topic,
                type(exc).__name__,
                extra={"event": "outbox.failed"},
            )
            await mark_failed(row.id)
            await push_dead_letter(
                redis_client,
                queue=queue,
                entry={**envelope, "error_code": type(exc).__name__},
            )
    return dispatched, failed
