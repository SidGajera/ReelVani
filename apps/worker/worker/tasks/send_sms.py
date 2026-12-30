"""Worker task for dispatching OTP SMS messages from outbox_events."""
from __future__ import annotations

import logging
from collections.abc import Awaitable, Callable
from typing import Protocol

from worker.job import JobEnvelope, JobOutcome, JobState

log = logging.getLogger("reelvani.worker.send_sms")


class SmsDispatcher(Protocol):
    async def send(self, phone_e164: str, code: str, *, request_id: str) -> bool:
        """Return True on successful delivery, False otherwise."""


SmsSendFn = Callable[[str, str, str], Awaitable[bool]]


async def handle_send_sms(
    envelope: JobEnvelope,
    *,
    send_fn: SmsSendFn | None = None,
) -> JobOutcome:
    """Handle `otp.sms.send` outbox jobs without logging raw phone numbers or codes."""
    phone_e164 = str(envelope.params.get("phone_e164", ""))
    code = str(envelope.params.get("code", ""))
    if not phone_e164 or not code:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="invalid_sms_payload",
            error_message="Missing required SMS payload fields",
        )
    if send_fn is None:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="sms_sender_not_configured",
            error_message="No SMS sender bound to worker task",
        )
    delivered = await send_fn(phone_e164, code, envelope.request_id)
    if not delivered:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="sms_delivery_failed",
            error_message="SMS provider and fallback failed to deliver code",
        )
    log.info(
        "otp sms delivered via worker",
        extra={"request_id": envelope.request_id, "job_id": envelope.job_id},
    )
    return JobOutcome(state=JobState.DONE, outputs={"delivered": True})
