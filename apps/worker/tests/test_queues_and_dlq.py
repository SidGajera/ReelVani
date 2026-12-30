"""Step 6 worker tests with fakeredis: outbox SKIP LOCKED, retries, DLQ + alert, requeue, shutdown."""
from __future__ import annotations

import json

import fakeredis.aioredis
import pytest

from worker.dlq import (
    increment_retry_counter,
    list_dead_letters,
    push_dead_letter,
    requeue_dead_letter,
)
from worker.job import JobEnvelope, JobState
from worker.outbox_dispatcher import CLAIM_PENDING_OUTBOX_SQL, OutboxRow, dispatch_outbox_batch
from worker.queues import (
    QUEUE_ASR,
    QUEUE_MEDIA,
    QUEUE_RENDER,
    requeue_running_jobs_on_shutdown,
    route_topic_to_queue,
)
from worker.tasks.background import (
    handle_email_verify,
    handle_export_zip_build,
    handle_receipt_send,
    handle_storage_cleanup,
    handle_usage_record,
)


def test_topic_routing_and_skip_locked_sql() -> None:
    assert "SKIP LOCKED" in CLAIM_PENDING_OUTBOX_SQL
    assert route_topic_to_queue("otp.sms.send") == QUEUE_MEDIA
    assert route_topic_to_queue("auth.email.verify") == QUEUE_MEDIA
    assert route_topic_to_queue("asset.verify_and_process") == QUEUE_MEDIA
    assert route_topic_to_queue("usage.record") == QUEUE_MEDIA
    assert route_topic_to_queue("receipt.send") == QUEUE_MEDIA
    assert route_topic_to_queue("storage.cleanup") == QUEUE_MEDIA
    assert route_topic_to_queue("export.zip_build") == QUEUE_MEDIA
    assert route_topic_to_queue("asr.transcribe") == QUEUE_ASR
    assert route_topic_to_queue("render.job") == QUEUE_RENDER


@pytest.mark.asyncio
async def test_outbox_dispatch_dlq_alert_and_admin_requeue() -> None:
    fake_redis = fakeredis.aioredis.FakeRedis(decode_responses=True)
    dispatched: list[str] = []
    failed: list[str] = []
    alerts: list[tuple[str, int]] = []

    async def _mark_dispatched(eid: str) -> None:
        dispatched.append(eid)

    async def _mark_failed(eid: str) -> None:
        failed.append(eid)

    rows = [
        OutboxRow(id="ev-1", business_id="b-1", topic="otp.sms.send", payload_json={"job_id": "j-1"}),
        OutboxRow(id="ev-2", business_id="b-1", topic="render.job", payload_json={"job_id": "j-2"}),
    ]

    async def _fail_render(queue: str, payload: dict[str, object]) -> None:
        if queue == QUEUE_RENDER:
            raise RuntimeError("redis_blip")
        await fake_redis.rpush(f"queue:{queue}", json.dumps(payload))  # type: ignore[misc]

    ok_count, fail_count = await dispatch_outbox_batch(
        rows,
        redis_client=fake_redis,
        mark_dispatched=_mark_dispatched,
        mark_failed=_mark_failed,
        enqueue_fn=_fail_render,
    )
    assert ok_count == 1 and fail_count == 1
    assert dispatched == ["ev-1"] and failed == ["ev-2"]

    items = await list_dead_letters(fake_redis, queue=QUEUE_RENDER)
    assert len(items) == 1 and items[0]["job_id"] == "j-2"

    # Retry counter + alert callback fires when DLQ > 0
    assert await increment_retry_counter(fake_redis, QUEUE_RENDER, "j-2") == 1
    assert await increment_retry_counter(fake_redis, QUEUE_RENDER, "j-2") == 2

    async def _on_alert(q: str, count: int) -> None:
        alerts.append((q, count))

    await push_dead_letter(fake_redis, queue=QUEUE_MEDIA, entry={"job_id": "j-9"}, alert_cb=_on_alert)
    assert alerts == [(QUEUE_MEDIA, 1)]

    # Admin requeue removes entry from DLQ and re-enqueues it
    requeued: list[str] = []

    async def _re_enqueue(q: str, p: dict[str, object]) -> None:
        requeued.append(f"{q}:{p['job_id']}")

    assert await requeue_dead_letter(fake_redis, queue=QUEUE_RENDER, job_id="j-2", enqueue_cb=_re_enqueue)
    assert requeued == ["render:j-2"]
    assert await list_dead_letters(fake_redis, queue=QUEUE_RENDER) == []
    await fake_redis.aclose()


@pytest.mark.asyncio
async def test_graceful_shutdown_requeues_running_jobs() -> None:
    requeued: list[str] = []

    async def _requeue(jid: str) -> None:
        requeued.append(jid)

    n = await requeue_running_jobs_on_shutdown(["j-10", "j-11"], _requeue)
    assert n == 2
    assert requeued == ["j-10", "j-11"]


@pytest.mark.asyncio
async def test_media_queue_background_tasks() -> None:
    assert (await handle_email_verify(JobEnvelope("1", "-", "auth.email.verify", "k1", params={"email": "a@b.in"}))).state == JobState.DONE
    assert (await handle_usage_record(JobEnvelope("2", "b1", "usage.record", "k2", params={"kind": "render"}))).state == JobState.DONE
    assert (await handle_receipt_send(JobEnvelope("3", "b1", "receipt.send", "k3"))).state == JobState.DONE
    assert (await handle_storage_cleanup(JobEnvelope("4", "b1", "storage.cleanup", "k4", params={"storage_keys": ["x"]}))).state == JobState.DONE
    assert (await handle_export_zip_build(JobEnvelope("5", "b1", "export.zip_build", "k5"))).state == JobState.DONE
