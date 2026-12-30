"""Dead-letter queue (DLQ), retry counters, alerting, and admin requeue helpers."""
from __future__ import annotations

import json
import logging
from collections.abc import Awaitable, Callable
from typing import Any

from redis.asyncio import Redis

log = logging.getLogger("reelvani.worker.dlq")

AlertCallback = Callable[[str, int], Awaitable[None]]


def dlq_key(queue: str) -> str:
    return f"dlq:{queue}"


def retry_counter_key(queue: str, job_id: str) -> str:
    return f"retries:{queue}:{job_id}"


async def increment_retry_counter(redis_client: Redis, queue: str, job_id: str) -> int:
    key = retry_counter_key(queue, job_id)
    count = int(await redis_client.incr(key))
    await redis_client.expire(key, 7 * 86400)
    return count


async def push_dead_letter(
    redis_client: Redis,
    *,
    queue: str,
    entry: dict[str, Any],
    alert_cb: AlertCallback | None = None,
) -> int:
    """Push a failed job payload to dlq:{queue} and emit an alert when count > 0."""
    await redis_client.rpush(dlq_key(queue), json.dumps(entry, default=str))  # type: ignore[misc]
    size = int(await redis_client.llen(dlq_key(queue)))  # type: ignore[misc]
    if size > 0:
        log.error(
            "ALERT dead-letter queue non-empty queue=%s count=%d",
            queue,
            size,
            extra={"event": "dlq.alert", "queue": queue, "count": size},
        )
        if alert_cb is not None:
            await alert_cb(queue, size)
    return size


async def list_dead_letters(redis_client: Redis, *, queue: str, limit: int = 50) -> list[dict[str, Any]]:
    raw_items = await redis_client.lrange(dlq_key(queue), 0, max(0, limit - 1))  # type: ignore[misc]
    results: list[dict[str, Any]] = []
    for raw in raw_items:
        text = raw.decode("utf-8") if isinstance(raw, bytes) else str(raw)
        results.append(json.loads(text))
    return results


async def requeue_dead_letter(
    redis_client: Redis,
    *,
    queue: str,
    job_id: str,
    enqueue_cb: Callable[[str, dict[str, Any]], Awaitable[None]],
) -> bool:
    """Remove matching job_id from DLQ and re-enqueue it on the target queue."""
    key = dlq_key(queue)
    raw_items = await redis_client.lrange(key, 0, -1)  # type: ignore[misc]
    for raw in raw_items:
        text = raw.decode("utf-8") if isinstance(raw, bytes) else str(raw)
        payload = json.loads(text)
        if str(payload.get("job_id")) == job_id:
            await redis_client.lrem(key, 1, raw)  # type: ignore[misc]
            await redis_client.delete(retry_counter_key(queue, job_id))
            await enqueue_cb(queue, payload)
            return True
    return False
