"""Tests for worker send_sms outbox task."""
import pytest

from worker.job import JobEnvelope, JobState
from worker.tasks.send_sms import handle_send_sms


@pytest.mark.asyncio
async def test_handle_send_sms_success() -> None:
    calls: list[tuple[str, str, str]] = []

    async def _send(phone: str, code: str, rid: str) -> bool:
        calls.append((phone, code, rid))
        return True

    env = JobEnvelope(
        job_id="job-1",
        tenant_id="-",
        task="otp.sms.send",
        idempotency_key="otp-1",
        request_id="rid-1",
        params={"phone_e164": "+919876543210", "code": "123456"},
    )
    out = await handle_send_sms(env, send_fn=_send)
    assert out.state == JobState.DONE
    assert out.outputs == {"delivered": True}
    assert calls == [("+919876543210", "123456", "rid-1")]


@pytest.mark.asyncio
async def test_handle_send_sms_missing_payload_and_failure() -> None:
    bad = JobEnvelope(
        job_id="job-2",
        tenant_id="-",
        task="otp.sms.send",
        idempotency_key="otp-2",
        params={},
    )
    out_bad = await handle_send_sms(bad, send_fn=None)
    assert out_bad.state == JobState.FAILED
    assert out_bad.error_code == "invalid_sms_payload"

    async def _fail(_p: str, _c: str, _r: str) -> bool:
        return False

    env = JobEnvelope(
        job_id="job-3",
        tenant_id="-",
        task="otp.sms.send",
        idempotency_key="otp-3",
        params={"phone_e164": "+919876543210", "code": "123456"},
    )
    out_fail = await handle_send_sms(env, send_fn=_fail)
    assert out_fail.state == JobState.FAILED
    assert out_fail.error_code == "sms_delivery_failed"
