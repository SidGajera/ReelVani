"""Thumbnail task stub (cover frame + responsive image variants)."""
from worker.job import JobEnvelope, JobOutcome

TASK_NAME = "thumbnail"


async def handle(envelope: JobEnvelope) -> JobOutcome:
    """Placeholder handler. Do not implement media processing in the scaffold step."""
    raise NotImplementedError(f"{TASK_NAME} task is scaffolded only (job_id={envelope.job_id})")
