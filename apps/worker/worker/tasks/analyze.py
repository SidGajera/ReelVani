"""Analyze task stub (dead air, speech pacing, and EDL draft suggestions)."""
from worker.job import JobEnvelope, JobOutcome

TASK_NAME = "analyze"


async def handle(envelope: JobEnvelope) -> JobOutcome:
    """Placeholder handler. Do not implement media processing in the scaffold step."""
    raise NotImplementedError(f"{TASK_NAME} task is scaffolded only (job_id={envelope.job_id})")
