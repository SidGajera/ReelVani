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
from worker.outbox_dispatcher import (
    CLAIM_PENDING_OUTBOX_SQL,
    OutboxRow,
    dispatch_outbox_batch,
    enqueue_to_arq,
)
from worker.queues import (
    QUEUE_ASR,
    QUEUE_MEDIA,
    QUEUE_RENDER,
    requeue_running_jobs_on_shutdown,
    route_topic_to_queue,
)
from worker.tasks import analyze, thumbnail, transcribe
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
async def test_enqueue_to_arq_targets_exact_queue_and_function() -> None:
    calls: list[tuple[str, dict[str, object], str | None, str | None]] = []

    class _FakeArqPool:
        async def enqueue_job(
            self,
            function: str,
            *args: object,
            _job_id: str | None = None,
            _queue_name: str | None = None,
            **_kwargs: object,
        ) -> None:
            payload = args[0]
            assert isinstance(payload, dict)
            calls.append((function, payload, _queue_name, _job_id))

    pool = _FakeArqPool()
    await enqueue_to_arq(pool, QUEUE_RENDER, {"event_id": "ev-1", "topic": "render.job", "job_id": "j-1"})
    await enqueue_to_arq(pool, QUEUE_ASR, {"event_id": "ev-2", "topic": "asr.transcribe", "job_id": "j-2"})
    await enqueue_to_arq(pool, QUEUE_MEDIA, {"event_id": "ev-3", "topic": "otp.sms.send", "job_id": "j-3"})

    assert [(c[0], c[2], c[3]) for c in calls] == [
        ("run_render_job", "render", "render.job:ev-1"),
        ("run_asr_job", "asr", "asr.transcribe:ev-2"),
        ("run_media_job", "media", "otp.sms.send:ev-3"),
    ]


@pytest.mark.asyncio
async def test_stub_tasks_return_failed_not_implemented() -> None:
    for fn, topic in (
        (handle_email_verify, "auth.email.verify"),
        (handle_usage_record, "usage.record"),
        (handle_receipt_send, "receipt.send"),
        (handle_storage_cleanup, "storage.cleanup"),
        (handle_export_zip_build, "export.zip_build"),
        (transcribe.handle, "transcribe"),
        (analyze.handle, "analyze"),
        (thumbnail.handle, "thumbnail"),
    ):
        outcome = await fn(JobEnvelope("j-stub", "b1", topic, f"k-{topic}"))
        assert outcome.state == JobState.FAILED, f"{topic} must fail, not fake done"
        assert outcome.error_code == "not_implemented", f"{topic} must return not_implemented"
