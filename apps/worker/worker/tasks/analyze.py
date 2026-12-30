"""Analyze task stub (dead air, speech pacing, and EDL draft suggestions)."""
from worker.job import JobEnvelope, JobOutcome, JobState

TASK_NAME = "analyze"


async def handle(envelope: JobEnvelope) -> JobOutcome:
    """Stub handler: reports failed/not_implemented (never reports done)."""
    _ = envelope
    return JobOutcome(
        state=JobState.FAILED,
        error_code="not_implemented",
        error_message=f"{TASK_NAME} task is not implemented yet",
    )
