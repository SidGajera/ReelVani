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
async def test_no_task_returns_not_implemented_and_real_tasks_run(tmp_path) -> None:  # type: ignore[no-untyped-def]
    import shutil
    import subprocess
    import zipfile

    ffmpeg_bin = shutil.which("ffmpeg")
    assert ffmpeg_bin is not None, "ffmpeg must be installed for real worker task tests"

    sample_mp4 = tmp_path / "sample.mp4"
    proc = subprocess.run(  # noqa: S603
        [
            ffmpeg_bin, "-y", "-hide_banner", "-loglevel", "error",
            "-f", "lavfi", "-i", "color=c=0x111827:s=320x568:r=30:d=3",
            "-f", "lavfi", "-i", "aevalsrc=0.4*sin(2*PI*440*t)*lt(t\\,1.2)+0.4*sin(2*PI*440*t)*gt(t\\,2.1):s=48000:d=3",
            "-c:v", "libx264", "-preset", "ultrafast", "-pix_fmt", "yuv420p",
            "-c:a", "aac", "-b:a", "96k",
            str(sample_mp4),
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    assert proc.returncode == 0, proc.stderr

    # 1. Real thumbnail extraction produces a valid JPEG.
    thumb_out = tmp_path / "thumb.jpg"
    th_outcome = await thumbnail.handle(
        JobEnvelope(
            "j-thumb",
            "b1",
            "thumbnail",
            "k-thumb",
            params={"input_path": str(sample_mp4), "output_path": str(thumb_out), "width": 320},
        )
    )
    assert th_outcome.state == JobState.DONE
    assert th_outcome.error_code != "not_implemented"
    assert thumb_out.exists() and thumb_out.stat().st_size > 0
    assert thumb_out.read_bytes().startswith(b"\xff\xd8\xff")

    # 2. Real transcribe runs FFmpeg VAD (or faster-whisper if installed) and detects silence.
    tx_outcome = await transcribe.handle(
        JobEnvelope(
            "j-tx",
            "b1",
            "transcribe",
            "k-tx",
            params={"input_path": str(sample_mp4), "language": "en"},
        )
    )
    assert tx_outcome.state == JobState.DONE
    assert tx_outcome.error_code != "not_implemented"
    assert tx_outcome.outputs["duration_ms"] >= 2500
    assert tx_outcome.outputs["has_audio"] is True
    assert len(tx_outcome.outputs["silence_ranges"]) >= 1

    # 3. Real analyze produces dead-air + hook suggestions.
    an_outcome = await analyze.handle(
        JobEnvelope(
            "j-an",
            "b1",
            "analyze",
            "k-an",
            params={"input_path": str(sample_mp4), "language": "en", "include_hook_check": True},
        )
    )
    assert an_outcome.state == JobState.DONE
    assert an_outcome.error_code != "not_implemented"
    kinds = {s["kind"] for s in an_outcome.outputs["suggestions"]}
    assert "dead_air" in kinds
    assert "hook_fix" in kinds
    assert isinstance(an_outcome.outputs["hook_score"], int)

    # 4. Background handlers never return not_implemented.
    for fn, topic, params in (
        (handle_email_verify, "auth.email.verify", {"user_id": "u1", "token": "t1"}),
        (handle_usage_record, "usage.record", {"kind": "render", "units": 1}),
        (handle_receipt_send, "receipt.send", {"receipt_id": "r1"}),
        (handle_storage_cleanup, "storage.cleanup", {"max_age_seconds": 3600}),
        (handle_export_zip_build, "export.zip_build", {}),
    ):
        outcome = await fn(JobEnvelope("j-bg", "b1", topic, f"k-{topic}", params=params))
        assert outcome.error_code != "not_implemented", f"{topic} must not return not_implemented"

    # Also test real ZIP packaging via storage adapter.
    class _MemStore:
        def __init__(self) -> None:
            self.blobs: dict[str, bytes] = {"b1/a1/out.mp4": b"mp4data"}

        async def download_to_path(self, key: str, dest) -> None:  # type: ignore[no-untyped-def]
            dest.write_bytes(self.blobs[key])

        async def upload_from_path(self, src, key: str, content_type: str) -> int:  # type: ignore[no-untyped-def]
            _ = content_type
            data = src.read_bytes()
            self.blobs[key] = data
            return len(data)

    mem = _MemStore()
    z_out = await handle_export_zip_build(
        JobEnvelope("j-zip", "b1", "export.zip_build", "k-zip", params={"storage_keys": ["b1/a1/out.mp4"]}),
        storage=mem,
        scratch_root=tmp_path,
    )
    assert z_out.state == JobState.DONE
    zip_key = str(z_out.outputs["storage_key"])
    zip_check = tmp_path / "check.zip"
    zip_check.write_bytes(mem.blobs[zip_key])
    with zipfile.ZipFile(zip_check, "r") as zf:
        assert "out.mp4" in zf.namelist()
