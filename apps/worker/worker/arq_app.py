"""arq WorkerSettings wiring media, asr, and render queues to real handlers and PostgreSQL.

Every job sets transaction-scoped `app.business_id` (AGENTS.md rule t3) before reading/writing
tenant rows, persists progress/state to PostgreSQL, and publishes live updates to Redis pub/sub.
All tasks perform real bounded work (no stub `not_implemented` handlers remain).
"""
from __future__ import annotations

import logging
import os
from typing import Any

import asyncpg
from arq import Retry
from arq.connections import RedisSettings
from redis.asyncio import Redis

from worker.db_ops import (
    apply_billing_webhook_idempotent,
    load_job_export_storage_keys,
    load_project_primary_source_key,
    load_render_context,
    persist_analysis_results,
    persist_render_output_result,
    persist_thumbnail_asset,
    set_tenant_scope,
    update_asset_verification,
    update_job_state_and_publish,
)
from worker.env import load_worker_env, to_asyncpg_dsn
from worker.job import JobEnvelope, JobOutcome, JobState
from worker.queues import (
    QUEUE_ASR,
    QUEUE_MEDIA,
    QUEUE_RENDER,
    cancel_flag_key,
    load_worker_config,
)
from worker.storage import build_storage_from_env
from worker.tasks import (
    account_purge,
    analyze,
    background,
    billing_webhook,
    business_export,
    send_sms,
    thumbnail,
    transcribe,
    verify_and_process,
)
from worker.tasks.render import render_job_outputs

load_worker_env()
log = logging.getLogger("reelvani.worker.arq")


def _extract_ids(payload: dict[str, Any]) -> tuple[str, str, str, dict[str, Any]]:
    raw_inner = payload.get("payload")
    inner: dict[str, Any] = raw_inner if isinstance(raw_inner, dict) else {}
    topic = str(payload.get("topic") or inner.get("topic") or "")
    business_id = str(payload.get("business_id") or inner.get("business_id") or "")
    job_id = str(payload.get("job_id") or inner.get("job_id") or payload.get("event_id") or "")
    return topic, business_id, job_id, inner


async def _ensure_pg_pool(ctx: dict[str, Any]) -> asyncpg.Pool:
    existing = ctx.get("pg_pool")
    if isinstance(existing, asyncpg.Pool):
        return existing
    load_worker_env()
    raw = os.environ.get("WORKER_DATABASE_URL", "")
    if not raw:
        raise RuntimeError("WORKER_DATABASE_URL is not set.")
    pool = await asyncpg.create_pool(dsn=to_asyncpg_dsn(raw), min_size=1, max_size=4)
    ctx["pg_pool"] = pool
    return pool


async def _ensure_redis(ctx: dict[str, Any]) -> Redis:
    existing = ctx.get("redis_client")
    if isinstance(existing, Redis):
        return existing
    cfg = load_worker_config()
    client: Redis = Redis.from_url(cfg.redis_url)
    ctx["redis_client"] = client
    return client


async def _dev_console_sms(phone_e164: str, code: str, request_id: str) -> bool:
    """Local-only console SMS sink (refuses staging/production; prints OTP without phone PII)."""
    _ = phone_e164
    if os.environ.get("APP_ENV", "local") != "local":
        raise RuntimeError("Console SMS sink is strictly local-only")
    print(f"[DEV_CONSOLE_SMS] request_id={request_id} code={code}", flush=True)
    return True


async def _startup(ctx: dict[str, Any]) -> None:
    load_worker_env()
    ctx["pg_pool"] = await _ensure_pg_pool(ctx)
    ctx["redis_client"] = await _ensure_redis(ctx)
    ctx["storage"] = build_storage_from_env()
    if (
        os.environ.get("APP_ENV", "development") == "local"
        and os.environ.get("SMS_PROVIDER", "console") == "console"
    ):
        ctx["sms_send_fn"] = _dev_console_sms


async def _shutdown(ctx: dict[str, Any]) -> None:
    rc = ctx.get("redis_client")
    if isinstance(rc, Redis):
        await rc.aclose()
    pool = ctx.get("pg_pool")
    if isinstance(pool, asyncpg.Pool):
        await pool.close()


async def _record_outcome_if_job_exists(
    pool: asyncpg.Pool,
    redis_client: Redis | None,
    *,
    business_id: str,
    job_id: str,
    outcome: JobOutcome,
    stage: str,
) -> None:
    if not business_id or not job_id:
        return
    try:
        async with pool.acquire() as conn, conn.transaction():
            await set_tenant_scope(conn, business_id)
            exists = await conn.fetchval(
                "SELECT 1 FROM render_jobs WHERE id = $1::uuid AND business_id = $2::uuid",
                job_id,
                business_id,
            )
            if not exists:
                return
            await update_job_state_and_publish(
                conn,
                redis_client=redis_client,
                business_id=business_id,
                job_id=job_id,
                state=outcome.state.value,
                progress_pct=100 if outcome.state == JobState.DONE else 0,
                stage=stage,
                error_code=outcome.error_code,
                mark_finished=outcome.state in (JobState.DONE, JobState.FAILED, JobState.CANCELLED),
            )
    except Exception as exc:  # noqa: BLE001
        log.warning("failed updating job outcome job_id=%s err=%s", job_id, type(exc).__name__)


async def run_media_job(ctx: dict[str, Any], payload: dict[str, Any]) -> dict[str, Any]:
    """Dispatch media-queue jobs to real handlers."""
    topic, business_id, job_id, inner = _extract_ids(payload)
    envelope = JobEnvelope(
        job_id=job_id or "unknown",
        tenant_id=business_id or "-",
        task=topic or "media",
        idempotency_key=str(inner.get("idempotency_key") or job_id or "none"),
        request_id=str(inner.get("request_id") or "-"),
        params=inner,
    )

    if topic == "otp.sms.send":
        outcome = await send_sms.handle_send_sms(envelope, send_fn=ctx.get("sms_send_fn"))
    elif topic == "auth.email.verify":
        outcome = await background.handle_email_verify(envelope)
    elif topic == "usage.record":
        outcome = await background.handle_usage_record(envelope)
    elif topic == "receipt.send":
        outcome = await background.handle_receipt_send(envelope)
    elif topic == "storage.cleanup":
        outcome = await background.handle_storage_cleanup(envelope)
    elif topic == "export.zip_build":
        storage = ctx.get("storage") or build_storage_from_env()
        zip_params = dict(inner)
        if not zip_params.get("storage_keys") and business_id and job_id:
            pool = await _ensure_pg_pool(ctx)
            async with pool.acquire() as conn, conn.transaction():
                await set_tenant_scope(conn, business_id)
                zip_params["storage_keys"] = await load_job_export_storage_keys(
                    conn, business_id=business_id, job_id=job_id
                )
        zip_env = JobEnvelope(
            job_id=envelope.job_id,
            tenant_id=envelope.tenant_id,
            task=envelope.task,
            idempotency_key=envelope.idempotency_key,
            request_id=envelope.request_id,
            params=zip_params,
        )
        outcome = await background.handle_export_zip_build(zip_env, storage=storage)
    elif topic == "business.export":
        storage = ctx.get("storage") or build_storage_from_env()
        pool = await _ensure_pg_pool(ctx)
        async with pool.acquire() as conn, conn.transaction():
            if business_id:
                await set_tenant_scope(conn, business_id)
            outcome = await business_export.handle_business_export(
                envelope,
                conn=conn,
                storage=storage,
            )
    elif topic == "asset.verify_and_process":
        asset_id = str(inner.get("asset_id") or "")
        storage_key = str(inner.get("storage_key") or "")
        kind = str(inner.get("kind") or "source_video")
        declared_mime = str(inner.get("declared_mime") or "")
        raw_declared_bytes = inner.get("declared_bytes")
        declared_bytes = int(raw_declared_bytes) if isinstance(raw_declared_bytes, (int, float)) else None
        if not business_id or not asset_id or not storage_key or not declared_mime:
            return {
                "queue": QUEUE_MEDIA,
                "topic": topic,
                "job_id": job_id,
                "status": JobState.FAILED.value,
                "error_code": "invalid_asset_verify_payload",
            }
        pool = await _ensure_pg_pool(ctx)
        storage = ctx.get("storage") or build_storage_from_env()
        inspection = await verify_and_process.handle_verify_asset_upload(
            asset_id=asset_id,
            storage_key=storage_key,
            kind=kind,
            declared_mime=declared_mime,
            declared_bytes=declared_bytes,
            storage=storage,
        )
        if inspection.retryable:
            job_try = int(ctx.get("job_try", 1))
            max_tries = MediaWorkerSettings.max_tries
            if job_try < max_tries:
                log.warning(
                    "asset verification transient error; scheduling retry asset_id=%s try=%d/%d reason=%s",
                    asset_id,
                    job_try,
                    max_tries,
                    inspection.reason,
                )
                raise Retry(defer=min(30, 2**job_try))
            log.error(
                "asset verification exhausted retries asset_id=%s reason=%s",
                asset_id,
                inspection.reason,
            )
            return {
                "queue": QUEUE_MEDIA,
                "topic": topic,
                "job_id": job_id,
                "asset_id": asset_id,
                "status": JobState.FAILED.value,
                "error_code": inspection.reason,
                "attempts": job_try,
            }
        async with pool.acquire() as conn, conn.transaction():
            await set_tenant_scope(conn, business_id)
            await update_asset_verification(
                conn,
                business_id=business_id,
                asset_id=asset_id,
                status=inspection.status,
                actual_bytes=inspection.actual_bytes if inspection.actual_bytes > 0 else None,
                width=inspection.width,
                height=inspection.height,
                duration_ms=inspection.duration_ms,
                sha256=inspection.sha256,
            )
        return {
            "queue": QUEUE_MEDIA,
            "topic": topic,
            "job_id": job_id,
            "asset_id": asset_id,
            "status": inspection.status,
            "reason": inspection.reason,
        }
    elif topic == "account.purge":
        pool = await _ensure_pg_pool(ctx)
        storage = ctx.get("storage") or build_storage_from_env()

        async def _list_user_keys(uid: str) -> list[str]:
            keys: list[str] = []
            async with pool.acquire() as conn:
                biz_rows = await conn.fetch(
                    "SELECT id FROM businesses WHERE owner_user_id = $1::uuid",
                    uid,
                )
                for br in biz_rows:
                    bid = str(br["id"])
                    async with conn.transaction():
                        await set_tenant_scope(conn, bid)
                        arows = await conn.fetch(
                            "SELECT storage_key FROM assets WHERE business_id = $1::uuid",
                            bid,
                        )
                        keys.extend(str(r["storage_key"]) for r in arows if r["storage_key"])
            return keys

        async def _delete_object(key: str) -> None:
            await storage.delete_object(key)

        async def _delete_user_rows(uid: str) -> int:
            removed = 0
            async with pool.acquire() as conn:
                biz_rows = await conn.fetch(
                    "SELECT id FROM businesses WHERE owner_user_id = $1::uuid",
                    uid,
                )
                for br in biz_rows:
                    bid = str(br["id"])
                    async with conn.transaction():
                        await set_tenant_scope(conn, bid)
                        # Preserve legally required audit_log and invoices rows.
                        for tbl in ("assets", "projects"):
                            status = await conn.execute(
                                f"UPDATE {tbl} SET deleted_at = COALESCE(deleted_at, now()), updated_at = now() "  # noqa: S608
                                "WHERE business_id = $1::uuid",
                                bid,
                            )
                            parts = str(status).split()
                            if parts and parts[-1].isdigit():
                                removed += int(parts[-1])
                        bm_status = await conn.execute(
                            "DELETE FROM brand_memory WHERE business_id = $1::uuid",
                            bid,
                        )
                        bm_parts = str(bm_status).split()
                        if bm_parts and bm_parts[-1].isdigit():
                            removed += int(bm_parts[-1])
                        await conn.execute(
                            "UPDATE businesses SET deleted_at = COALESCE(deleted_at, now()), updated_at = now() "
                            "WHERE id = $1::uuid",
                            bid,
                        )
                async with conn.transaction():
                    await conn.execute(
                        "DELETE FROM device_push_tokens WHERE user_id = $1::uuid",
                        uid,
                    )
                    await conn.execute(
                        "UPDATE refresh_tokens SET revoked_at = COALESCE(revoked_at, now()), updated_at = now() "
                        "WHERE user_id = $1::uuid",
                        uid,
                    )
            return removed

        outcome = await account_purge.handle_account_purge(
            envelope,
            list_user_keys=_list_user_keys,
            delete_object=_delete_object,
            delete_user_rows=_delete_user_rows,
        )
    elif topic == "billing.webhook.process":
        pool = await _ensure_pg_pool(ctx)
        redis_client = await _ensure_redis(ctx)

        async def _apply(normalized: dict[str, Any]) -> str:
            async with pool.acquire() as conn, conn.transaction():
                return await apply_billing_webhook_idempotent(
                    conn,
                    redis_client=redis_client,
                    normalized=normalized,
                )

        outcome = await billing_webhook.handle_billing_webhook(envelope, apply_fn=_apply)
    elif topic == "thumbnail":
        storage = ctx.get("storage") or build_storage_from_env()
        outcome = await thumbnail.handle(envelope, storage=storage)
        if (
            outcome.state == JobState.DONE
            and business_id
            and outcome.outputs.get("storage_key")
            and os.environ.get("WORKER_DATABASE_URL")
        ):
            pool = await _ensure_pg_pool(ctx)
            async with pool.acquire() as conn, conn.transaction():
                await set_tenant_scope(conn, business_id)
                await persist_thumbnail_asset(
                    conn,
                    business_id=business_id,
                    storage_key=str(outcome.outputs["storage_key"]),
                    bytes_written=int(outcome.outputs.get("bytes", 0)),
                    width=int(outcome.outputs.get("width", 320)),
                    sha256=str(outcome.outputs.get("sha256", "")),
                )
    else:
        outcome = JobOutcome(
            state=JobState.FAILED,
            error_code="unknown_topic",
            error_message=f"No handler registered for media topic '{topic}'",
        )

    if outcome.state == JobState.FAILED and os.environ.get("WORKER_DATABASE_URL"):
        try:
            pool = await _ensure_pg_pool(ctx)
            redis_client = await _ensure_redis(ctx)
            await _record_outcome_if_job_exists(
                pool,
                redis_client,
                business_id=business_id,
                job_id=job_id,
                outcome=outcome,
                stage=topic or "media",
            )
        except Exception as exc:  # noqa: BLE001
            log.warning("media failure db write skipped err=%s", type(exc).__name__)

    return {
        "queue": QUEUE_MEDIA,
        "topic": topic,
        "job_id": job_id,
        "status": outcome.state.value,
        "error_code": outcome.error_code,
    }


async def run_asr_job(ctx: dict[str, Any], payload: dict[str, Any]) -> dict[str, Any]:
    """Dispatch real ASR transcription and FFmpeg analysis jobs under RLS."""
    topic, business_id, job_id, inner = _extract_ids(payload)
    pool = await _ensure_pg_pool(ctx)
    redis_client = await _ensure_redis(ctx)
    storage = ctx.get("storage") or build_storage_from_env()

    project_id = str(inner.get("project_id") or "")
    storage_key = str(inner.get("storage_key") or "")
    language = str(inner.get("language") or "en")
    include_hook_check = bool(inner.get("include_hook_check", True))

    if business_id and job_id:
        async with pool.acquire() as conn, conn.transaction():
            await set_tenant_scope(conn, business_id)
            exists = await conn.fetchval(
                "SELECT 1 FROM render_jobs WHERE id = $1::uuid AND business_id = $2::uuid",
                job_id,
                business_id,
            )
            if exists:
                await update_job_state_and_publish(
                    conn,
                    redis_client=redis_client,
                    business_id=business_id,
                    job_id=job_id,
                    state=JobState.RUNNING.value,
                    progress_pct=15,
                    stage="transcribing",
                    mark_started=True,
                    increment_attempt=True,
                )
            if not storage_key and project_id:
                _aid, resolved_key = await load_project_primary_source_key(
                    conn, business_id=business_id, project_id=project_id
                )
                storage_key = resolved_key or ""

    params = dict(inner)
    if storage_key:
        params["storage_key"] = storage_key
    params["language"] = language
    params["include_hook_check"] = include_hook_check

    envelope = JobEnvelope(
        job_id=job_id or "unknown",
        tenant_id=business_id or "-",
        task=topic or "asr",
        idempotency_key=str(inner.get("idempotency_key") or job_id or "none"),
        request_id=str(inner.get("request_id") or "-"),
        params=params,
    )

    if topic == "analyze":
        outcome = await analyze.handle(envelope, storage=storage)
    else:
        tx_outcome = await transcribe.handle(envelope, storage=storage)
        if tx_outcome.state != JobState.DONE:
            outcome = tx_outcome
        else:
            analyze_env = JobEnvelope(
                job_id=envelope.job_id,
                tenant_id=envelope.tenant_id,
                task="analyze",
                idempotency_key=f"{envelope.idempotency_key}:analyze",
                request_id=envelope.request_id,
                params={**params, "transcript": tx_outcome.outputs},
            )
            outcome = await analyze.handle(analyze_env, storage=storage)

    if outcome.state == JobState.DONE and business_id and job_id:
        raw_suggestions = outcome.outputs.get("suggestions")
        suggestions = raw_suggestions if isinstance(raw_suggestions, list) else []
        hook_score = outcome.outputs.get("hook_score")
        hook_fix = outcome.outputs.get("hook_fix")
        tx_meta = outcome.outputs.get("transcript")
        async with pool.acquire() as conn, conn.transaction():
            await set_tenant_scope(conn, business_id)
            exists = await conn.fetchval(
                "SELECT 1 FROM render_jobs WHERE id = $1::uuid AND business_id = $2::uuid",
                job_id,
                business_id,
            )
            if exists:
                await persist_analysis_results(
                    conn,
                    redis_client=redis_client,
                    business_id=business_id,
                    job_id=job_id,
                    project_id=project_id,
                    suggestions=suggestions,
                    hook_score=int(hook_score) if isinstance(hook_score, (int, float)) else None,
                    hook_fix=str(hook_fix) if hook_fix is not None else None,
                    transcript=tx_meta if isinstance(tx_meta, dict) else outcome.outputs,
                )
    else:
        await _record_outcome_if_job_exists(
            pool,
            redis_client,
            business_id=business_id,
            job_id=job_id,
            outcome=outcome,
            stage=topic or "asr",
        )
    return {
        "queue": QUEUE_ASR,
        "topic": topic,
        "job_id": job_id,
        "status": outcome.state.value,
        "error_code": outcome.error_code,
    }


async def run_render_job(ctx: dict[str, Any], payload: dict[str, Any]) -> dict[str, Any]:
    """Execute real FFmpeg render job under RLS, persisting progress, outputs, and export assets."""
    topic, business_id, job_id, inner = _extract_ids(payload)
    if not business_id or not job_id:
        return {
            "queue": QUEUE_RENDER,
            "topic": topic,
            "job_id": job_id,
            "status": JobState.FAILED.value,
            "error_code": "invalid_render_payload",
        }

    pool = await _ensure_pg_pool(ctx)
    redis_client = await _ensure_redis(ctx)
    storage = ctx.get("storage") or build_storage_from_env()

    raw_only = inner.get("only_output_ids")
    only_output_ids = {str(x) for x in raw_only} if isinstance(raw_only, list) and raw_only else None

    async with pool.acquire() as conn, conn.transaction():
        await set_tenant_scope(conn, business_id)
        render_ctx = await load_render_context(conn, business_id=business_id, job_id=job_id)
        await update_job_state_and_publish(
            conn,
            redis_client=redis_client,
            business_id=business_id,
            job_id=job_id,
            state=JobState.RUNNING.value,
            progress_pct=5,
            stage="downloading_sources",
            mark_started=True,
            increment_attempt=True,
        )

    async def _is_cancelled() -> bool:
        val = await redis_client.get(cancel_flag_key(job_id))
        return val is not None

    last_saved_pct = 5

    async def _on_progress(pct: int, stage: str) -> None:
        nonlocal last_saved_pct
        bounded = max(last_saved_pct, min(99, pct))
        if bounded == last_saved_pct and stage.startswith("rendering_"):
            return
        last_saved_pct = bounded
        async with pool.acquire() as conn, conn.transaction():
            await set_tenant_scope(conn, business_id)
            await update_job_state_and_publish(
                conn,
                redis_client=redis_client,
                business_id=business_id,
                job_id=job_id,
                state=JobState.RUNNING.value,
                progress_pct=bounded,
                stage=stage,
            )

    try:
        result = await render_job_outputs(
            job_id=job_id,
            business_id=business_id,
            edl=render_ctx.edl,
            source_keys=render_ctx.source_keys,
            outputs=render_ctx.outputs,
            storage=storage,
            watermark_free=render_ctx.watermark_free,
            logo_storage_key=render_ctx.logo_storage_key,
            music_storage_key=render_ctx.music_storage_key,
            only_output_ids=only_output_ids,
            max_threads=render_ctx.max_threads,
            timeout_seconds=render_ctx.timeout_seconds,
            memory_limit_mb=render_ctx.memory_limit_mb,
            is_cancelled=_is_cancelled,
            on_progress=_on_progress,
        )
    except Exception as exc:  # noqa: BLE001
        log.error(
            "render job crashed job_id=%s err=%s",
            job_id,
            type(exc).__name__,
            extra={"job_id": job_id, "event": "render.failed"},
        )
        async with pool.acquire() as conn, conn.transaction():
            await set_tenant_scope(conn, business_id)
            await update_job_state_and_publish(
                conn,
                redis_client=redis_client,
                business_id=business_id,
                job_id=job_id,
                state=JobState.FAILED.value,
                progress_pct=last_saved_pct,
                stage="failed",
                error_code="render_failed",
                mark_finished=True,
            )
        return {
            "queue": QUEUE_RENDER,
            "topic": topic,
            "job_id": job_id,
            "status": JobState.FAILED.value,
            "error_code": "render_failed",
        }

    async with pool.acquire() as conn, conn.transaction():
        await set_tenant_scope(conn, business_id)
        for out_res in result.outputs:
            await persist_render_output_result(
                conn,
                business_id=business_id,
                job_id=job_id,
                res=out_res,
            )
        err_code: str | None = None
        if result.state == JobState.CANCELLED:
            err_code = "cancelled"
        elif result.state == JobState.FAILED:
            err_code = "render_output_failed"
        await update_job_state_and_publish(
            conn,
            redis_client=redis_client,
            business_id=business_id,
            job_id=job_id,
            state=result.state,
            progress_pct=result.progress_pct,
            stage=result.state,
            error_code=err_code,
            mark_finished=result.state in (JobState.DONE, JobState.FAILED, JobState.CANCELLED),
        )

    return {
        "queue": QUEUE_RENDER,
        "topic": topic,
        "job_id": job_id,
        "status": result.state,
        "progress_pct": result.progress_pct,
        "failed_output_ids": result.failed_output_ids,
        "outputs": [
            {
                "output_id": r.output_id,
                "kind": r.kind,
                "state": r.state,
                "storage_key": r.storage_key,
                "error_code": r.error_code,
            }
            for r in result.outputs
        ],
    }


def _redis_settings() -> RedisSettings:
    cfg = load_worker_config()
    return RedisSettings.from_dsn(cfg.redis_url)


class MediaWorkerSettings:
    queue_name = QUEUE_MEDIA
    functions = [run_media_job]
    on_startup = _startup
    on_shutdown = _shutdown
    max_tries = 3
    keep_result = 3600
    redis_settings = _redis_settings()


class AsrWorkerSettings:
    queue_name = QUEUE_ASR
    functions = [run_asr_job]
    on_startup = _startup
    on_shutdown = _shutdown
    max_tries = 3
    keep_result = 3600
    redis_settings = _redis_settings()


class RenderWorkerSettings:
    queue_name = QUEUE_RENDER
    functions = [run_render_job]
    on_startup = _startup
    on_shutdown = _shutdown
    max_tries = 3
    keep_result = 3600
    redis_settings = _redis_settings()
