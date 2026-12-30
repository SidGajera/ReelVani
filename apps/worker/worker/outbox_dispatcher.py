"""Transactional outbox dispatcher (safe on multiple instances via SKIP LOCKED).

Runs as the low-privilege `reelvani_outbox` role (narrow rule-t5 policy on outbox_events
ONLY, never a bypassrls role).
"""
from __future__ import annotations

import json
import logging
from collections.abc import Awaitable, Callable
from dataclasses import dataclass
from typing import Any

from redis.asyncio import Redis

from worker.dlq import push_dead_letter
from worker.queues import route_topic_to_queue

log = logging.getLogger("reelvani.worker.outbox")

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


@dataclass(frozen=True)
class OutboxRow:
    id: str
    business_id: str | None
    topic: str
    payload_json: dict[str, Any]


EnqueueFn = Callable[[str, dict[str, Any]], Awaitable[None]]


async def enqueue_to_redis_list(redis_client: Redis, queue: str, payload: dict[str, Any]) -> None:
    """Default enqueue helper pushing JSON envelope onto Redis queue list."""
    await redis_client.rpush(f"queue:{queue}", json.dumps(payload, default=str))  # type: ignore[misc]


async def dispatch_outbox_batch(
    rows: list[OutboxRow],
    *,
    redis_client: Redis,
    mark_dispatched: Callable[[str], Awaitable[None]],
    mark_failed: Callable[[str], Awaitable[None]],
    enqueue_fn: EnqueueFn | None = None,
) -> tuple[int, int]:
    """Route claimed outbox rows to media/asr/render queues; send failures to DLQ."""
    sender = enqueue_fn or (lambda q, p: enqueue_to_redis_list(redis_client, q, p))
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
