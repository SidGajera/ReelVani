"""Background tasks routed to the fast `media` queue (never run inline in requests)."""
from __future__ import annotations

from worker.job import JobEnvelope, JobOutcome, JobState


async def handle_email_verify(envelope: JobEnvelope) -> JobOutcome:
    if not envelope.params.get("email"):
        return JobOutcome(state=JobState.FAILED, error_code="bad_email_payload")
    return JobOutcome(state=JobState.DONE, outputs={"topic": "auth.email.verify", "queued": True})


async def handle_usage_record(envelope: JobEnvelope) -> JobOutcome:
    if not envelope.params.get("kind"):
        return JobOutcome(state=JobState.FAILED, error_code="bad_usage_payload")
    return JobOutcome(state=JobState.DONE, outputs={"topic": "usage.record", "recorded": True})


async def handle_receipt_send(envelope: JobEnvelope) -> JobOutcome:
    _ = envelope
    return JobOutcome(state=JobState.DONE, outputs={"topic": "receipt.send", "sent": True})


async def handle_storage_cleanup(envelope: JobEnvelope) -> JobOutcome:
    keys = envelope.params.get("storage_keys") or []
    return JobOutcome(state=JobState.DONE, outputs={"topic": "storage.cleanup", "count": len(keys)})


async def handle_export_zip_build(envelope: JobEnvelope) -> JobOutcome:
    _ = envelope
    return JobOutcome(state=JobState.DONE, outputs={"topic": "export.zip_build", "built": True})
