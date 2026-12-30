"""arq WorkerSettings for separate media, asr, and render queues."""
from __future__ import annotations

from typing import Any

from arq.connections import RedisSettings

from worker.queues import QUEUE_ASR, QUEUE_MEDIA, QUEUE_RENDER, load_worker_config


async def run_media_job(ctx: dict[str, Any], payload: dict[str, Any]) -> dict[str, Any]:
    _ = ctx
    return {"queue": QUEUE_MEDIA, "topic": payload.get("topic", "media"), "status": "done"}


async def run_asr_job(ctx: dict[str, Any], payload: dict[str, Any]) -> dict[str, Any]:
    _ = ctx
    return {"queue": QUEUE_ASR, "topic": payload.get("topic", "asr"), "status": "done"}


async def run_render_job(ctx: dict[str, Any], payload: dict[str, Any]) -> dict[str, Any]:
    _ = ctx
    return {"queue": QUEUE_RENDER, "topic": payload.get("topic", "render"), "status": "done"}


def _redis_settings() -> RedisSettings:
    cfg = load_worker_config()
    return RedisSettings.from_dsn(cfg.redis_url)


class MediaWorkerSettings:
    queue_name = QUEUE_MEDIA
    functions = [run_media_job]
    max_tries = 3
    keep_result = 3600
    redis_settings = _redis_settings()


class AsrWorkerSettings:
    queue_name = QUEUE_ASR
    functions = [run_asr_job]
    max_tries = 3
    keep_result = 3600
    redis_settings = _redis_settings()


class RenderWorkerSettings:
    queue_name = QUEUE_RENDER
    functions = [run_render_job]
    max_tries = 3
    keep_result = 3600
    redis_settings = _redis_settings()
