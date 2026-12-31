"""Separate arq queues (media, asr, render), concurrency caps, and graceful shutdown."""
from __future__ import annotations

import logging
import os
from collections.abc import Awaitable, Callable
from dataclasses import dataclass

from worker.job import JobState

log = logging.getLogger("reelvani.worker.queues")

QUEUE_MEDIA = "media"
QUEUE_ASR = "asr"
QUEUE_RENDER = "render"
ALL_QUEUES: tuple[str, ...] = (QUEUE_MEDIA, QUEUE_ASR, QUEUE_RENDER)

# Route every transactional outbox topic to the matching queue.
TOPIC_TO_QUEUE: dict[str, str] = {
    # Fast media / notifications / housekeeping queue
    "otp.sms.send": QUEUE_MEDIA,
    "auth.email.verify": QUEUE_MEDIA,
    "asset.verify_and_process": QUEUE_MEDIA,
    "usage.record": QUEUE_MEDIA,
    "receipt.send": QUEUE_MEDIA,
    "storage.cleanup": QUEUE_MEDIA,
    "export.zip_build": QUEUE_MEDIA,
    "business.export": QUEUE_MEDIA,
    "billing.webhook.process": QUEUE_MEDIA,
    "account.purge": QUEUE_MEDIA,
    "queue.media.job": QUEUE_MEDIA,
    # Transcription queue
    "asr.transcribe": QUEUE_ASR,
    "queue.asr.job": QUEUE_ASR,
    # Heavy video render queue
    "render.job": QUEUE_RENDER,
    "queue.render.job": QUEUE_RENDER,
}


@dataclass(frozen=True)
class WorkerConfig:
    redis_url: str
    worker_database_url: str
    max_jobs_per_business: int = 2
    global_max_running_jobs: int = 20
    max_attempts: int = 3


def load_worker_config() -> WorkerConfig:
    from worker.env import load_worker_env

    load_worker_env()
    return WorkerConfig(
        redis_url=os.environ.get("REDIS_URL", "redis://127.0.0.1:6379/0"),
        worker_database_url=os.environ.get("WORKER_DATABASE_URL", ""),
        max_jobs_per_business=int(os.environ.get("WORKER_MAX_JOBS_PER_BUSINESS", "2")),
        global_max_running_jobs=int(os.environ.get("WORKER_GLOBAL_MAX_RUNNING_JOBS", "20")),
        max_attempts=int(os.environ.get("JOB_MAX_ATTEMPTS", "3")),
    )


def route_topic_to_queue(topic: str) -> str:
    return TOPIC_TO_QUEUE.get(topic, QUEUE_MEDIA)


def cancel_flag_key(job_id: str) -> str:
    return f"job:{job_id}:cancel"


def progress_channel(job_id: str) -> str:
    return f"job:{job_id}:progress"


async def requeue_running_jobs_on_shutdown(
    running_job_ids: list[str],
    requeue_fn: Callable[[str], Awaitable[None]],
) -> int:
    """Graceful shutdown hook: requeue every in-flight job so nothing is orphaned."""
    count = 0
    for job_id in running_job_ids:
        await requeue_fn(job_id)
        count += 1
        log.warning(
            "graceful shutdown requeued running job",
            extra={"job_id": job_id, "state": JobState.QUEUED},
        )
    return count
