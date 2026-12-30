"""Thumbnail task stub (cover frame + responsive image variants)."""
from worker.job import JobEnvelope, JobOutcome, JobState

TASK_NAME = "thumbnail"


async def handle(envelope: JobEnvelope) -> JobOutcome:
    """Stub handler: reports failed/not_implemented (never reports done)."""
    _ = envelope
    return JobOutcome(
        state=JobState.FAILED,
        error_code="not_implemented",
        error_message=f"{TASK_NAME} task is not implemented yet",
    )
