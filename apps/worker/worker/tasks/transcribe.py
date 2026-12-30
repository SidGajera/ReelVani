"""Transcribe task stub (Whisper worker, Phase 1 pipeline)."""
from worker.job import JobEnvelope, JobOutcome

TASK_NAME = "transcribe"


async def handle(envelope: JobEnvelope) -> JobOutcome:
    """Placeholder handler. Do not implement media processing in the scaffold step."""
    raise NotImplementedError(f"{TASK_NAME} task is scaffolded only (job_id={envelope.job_id})")
