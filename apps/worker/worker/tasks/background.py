"""Background tasks routed to the fast `media` queue (never run inline in requests).

Unwired tasks return FAILED with error_code="not_implemented" (never fake DONE).
"""
from __future__ import annotations

from worker.job import JobEnvelope, JobOutcome, JobState


def _not_implemented(topic: str) -> JobOutcome:
    return JobOutcome(
        state=JobState.FAILED,
        error_code="not_implemented",
        error_message=f"{topic} handler is not implemented yet",
    )


async def handle_email_verify(envelope: JobEnvelope) -> JobOutcome:
    _ = envelope
    return _not_implemented("auth.email.verify")


async def handle_usage_record(envelope: JobEnvelope) -> JobOutcome:
    _ = envelope
    return _not_implemented("usage.record")


async def handle_receipt_send(envelope: JobEnvelope) -> JobOutcome:
    _ = envelope
    return _not_implemented("receipt.send")


async def handle_storage_cleanup(envelope: JobEnvelope) -> JobOutcome:
    _ = envelope
    return _not_implemented("storage.cleanup")


async def handle_export_zip_build(envelope: JobEnvelope) -> JobOutcome:
    _ = envelope
    return _not_implemented("export.zip_build")
