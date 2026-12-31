"""PostgreSQL asyncpg helpers for worker jobs (always sets transaction-scoped app.business_id)."""
from __future__ import annotations

import json
import uuid
from dataclasses import dataclass
from typing import Any

import asyncpg
from redis.asyncio import Redis

from worker.queues import progress_channel
from worker.tasks.render import OutputKind, RenderOutputResult, RenderOutputSpec

_MIME_BY_KIND: dict[str, str] = {
    "reel_mp4": "video/mp4",
    "square_mp4": "video/mp4",
    "lang_variant": "video/mp4",
    "hook_variant": "video/mp4",
    "cover_jpg": "image/jpeg",
    "captions_srt": "text/plain; charset=utf-8",
    "audio_mp3": "audio/mpeg",
}


@dataclass(frozen=True)
class LoadedRenderContext:
    job_id: str
    business_id: str
    project_id: str
    state: str
    edl: dict[str, Any]
    options: dict[str, Any]
    source_keys: dict[str, str]
    logo_storage_key: str | None
    music_storage_key: str | None
    outputs: list[RenderOutputSpec]
    watermark_free: bool
    max_threads: int
    timeout_seconds: float
    memory_limit_mb: int


async def set_tenant_scope(conn: asyncpg.Connection, business_id: str) -> None:
    """Enforce PostgreSQL RLS second lock inside the current transaction (AGENTS.md rule t3)."""
    await conn.execute("SELECT set_config('app.business_id', $1, true)", business_id)


def _decode_json(raw: Any) -> dict[str, Any]:
    if isinstance(raw, dict):
        return raw
    if isinstance(raw, str):
        parsed = json.loads(raw)
        return parsed if isinstance(parsed, dict) else {}
    return {}


def _output_kind(raw: str) -> OutputKind:
    allowed = {
        "reel_mp4",
        "square_mp4",
        "cover_jpg",
        "captions_srt",
        "audio_mp3",
        "lang_variant",
        "hook_variant",
    }
    return raw if raw in allowed else "reel_mp4"  # type: ignore[return-value]


async def load_render_context(
    conn: asyncpg.Connection,
    *,
    business_id: str,
    job_id: str,
) -> LoadedRenderContext:
    """Load render_job, project EDL, outputs, and source/logo/music asset keys under RLS."""
    job_row = await conn.fetchrow(
        """
        SELECT id, business_id, project_id, state, options_json
        FROM render_jobs
        WHERE id = $1::uuid AND business_id = $2::uuid
        """,
        job_id,
        business_id,
    )
    if job_row is None:
        raise LookupError(f"render_job not found for business={business_id} job={job_id}")

    project_id = str(job_row["project_id"])
    options = _decode_json(job_row["options_json"])

    proj_row = await conn.fetchrow(
        """
        SELECT edl_json
        FROM projects
        WHERE id = $1::uuid AND business_id = $2::uuid AND deleted_at IS NULL
        """,
        project_id,
        business_id,
    )
    if proj_row is None:
        raise LookupError(f"project not found for business={business_id} project={project_id}")

    edl = _decode_json(proj_row["edl_json"])

    out_rows = await conn.fetch(
        """
        SELECT id, kind, state
        FROM render_outputs
        WHERE render_job_id = $1::uuid AND business_id = $2::uuid
        ORDER BY created_at ASC
        """,
        job_id,
        business_id,
    )
    variant_map: dict[str, str] = {}
    raw_manifest = options.get("outputs", [])
    if isinstance(raw_manifest, list):
        for entry in raw_manifest:
            if isinstance(entry, dict) and entry.get("output_id") and entry.get("variant"):
                variant_map[str(entry["output_id"])] = str(entry["variant"])

    outputs = [
        RenderOutputSpec(
            output_id=str(r["id"]),
            kind=_output_kind(str(r["kind"])),
            variant=variant_map.get(str(r["id"])),
        )
        for r in out_rows
    ]

    # Collect referenced asset IDs from EDL video_clips, overlays.logo_asset_id, audio.music_asset_id.
    asset_ids: set[str] = set()
    for clip in edl.get("video_clips", []) if isinstance(edl.get("video_clips"), list) else []:
        if isinstance(clip, dict) and clip.get("source_asset_id"):
            asset_ids.add(str(clip["source_asset_id"]))

    overlays = edl.get("overlays", {}) if isinstance(edl.get("overlays"), dict) else {}
    logo_asset_id = str(overlays["logo_asset_id"]) if overlays.get("logo_asset_id") else None
    if logo_asset_id:
        asset_ids.add(logo_asset_id)

    audio_cfg = edl.get("audio", {}) if isinstance(edl.get("audio"), dict) else {}
    music_asset_id = str(audio_cfg["music_asset_id"]) if audio_cfg.get("music_asset_id") else None
    if music_asset_id:
        asset_ids.add(music_asset_id)

    asset_key_map: dict[str, str] = {}
    if asset_ids:
        rows = await conn.fetch(
            """
            SELECT id, storage_key
            FROM assets
            WHERE business_id = $1::uuid
              AND id = ANY($2::uuid[])
              AND deleted_at IS NULL
            """,
            business_id,
            list(asset_ids),
        )
        for r in rows:
            asset_key_map[str(r["id"])] = str(r["storage_key"])

    source_keys: dict[str, str] = {}
    for clip in edl.get("video_clips", []) if isinstance(edl.get("video_clips"), list) else []:
        if isinstance(clip, dict) and clip.get("source_asset_id"):
            aid = str(clip["source_asset_id"])
            if aid not in asset_key_map:
                raise LookupError(f"Source asset missing for clip asset_id={aid}")
            source_keys[aid] = asset_key_map[aid]

    logo_key = asset_key_map.get(logo_asset_id) if logo_asset_id else None
    music_key = asset_key_map.get(music_asset_id) if music_asset_id else None

    return LoadedRenderContext(
        job_id=job_id,
        business_id=business_id,
        project_id=project_id,
        state=str(job_row["state"]),
        edl=edl,
        options=options,
        source_keys=source_keys,
        logo_storage_key=logo_key,
        music_storage_key=music_key,
        outputs=outputs,
        watermark_free=bool(options.get("watermark_free", False)),
        max_threads=max(1, int(options.get("max_threads", 2))),
        timeout_seconds=max(15.0, float(options.get("timeout_seconds", 180.0))),
        memory_limit_mb=max(256, int(options.get("memory_limit_mb", 1024))),
    )


async def update_job_state_and_publish(
    conn: asyncpg.Connection,
    *,
    redis_client: Redis | None,
    business_id: str,
    job_id: str,
    state: str,
    progress_pct: int,
    stage: str,
    error_code: str | None = None,
    mark_started: bool = False,
    mark_finished: bool = False,
    increment_attempt: bool = False,
) -> None:
    """Persist render_jobs state/progress under RLS and broadcast to Redis pub/sub."""
    clamped = max(0, min(100, int(progress_pct)))
    sets = [
        "state = $3",
        "progress_pct = $4",
        "stage = $5",
        "error_code = $6",
        "updated_at = now()",
    ]
    if mark_started:
        sets.append("started_at = COALESCE(started_at, now())")
    if mark_finished:
        sets.append("finished_at = now()")
    if increment_attempt:
        sets.append("attempt = attempt + 1")

    sql = (
        f"UPDATE render_jobs SET {', '.join(sets)} "  # noqa: S608
        "WHERE id = $1::uuid AND business_id = $2::uuid"
    )
    await conn.execute(sql, job_id, business_id, state, clamped, stage, error_code)

    if redis_client is not None:
        await redis_client.publish(
            progress_channel(job_id),
            json.dumps(
                {
                    "job_id": job_id,
                    "state": state,
                    "progress_pct": clamped,
                    "stage": stage,
                    "error_code": error_code,
                }
            ),
        )


async def persist_render_output_result(
    conn: asyncpg.Connection,
    *,
    business_id: str,
    job_id: str,
    res: RenderOutputResult,
) -> str | None:
    """Create export asset row on success and update render_outputs state under RLS."""
    asset_id: str | None = None
    if res.state == "done" and res.storage_key:
        asset_id = str(uuid.uuid4())
        mime = _MIME_BY_KIND.get(res.kind, "application/octet-stream")
        await conn.execute(
            """
            INSERT INTO assets (
                id, business_id, kind, storage_key, bytes, mime, status, created_at, updated_at
            )
            VALUES ($1::uuid, $2::uuid, 'export', $3, $4, $5, 'ready', now(), now())
            ON CONFLICT (storage_key) DO UPDATE
              SET bytes = EXCLUDED.bytes, status = 'ready', updated_at = now()
            """,
            asset_id,
            business_id,
            res.storage_key,
            max(0, int(res.bytes_written)),
            mime,
        )
        # Fetch actual ID in case of ON CONFLICT retry.
        fetched = await conn.fetchval(
            "SELECT id FROM assets WHERE business_id = $1::uuid AND storage_key = $2",
            business_id,
            res.storage_key,
        )
        if fetched is not None:
            asset_id = str(fetched)

    await conn.execute(
        """
        UPDATE render_outputs
        SET state = $3,
            asset_id = COALESCE($4::uuid, asset_id),
            error_code = $5,
            updated_at = now()
        WHERE id = $1::uuid AND business_id = $2::uuid
        """,
        res.output_id,
        business_id,
        res.state,
        asset_id,
        res.error_code,
    )
    return asset_id


async def update_asset_verification(
    conn: asyncpg.Connection,
    *,
    business_id: str,
    asset_id: str,
    status: str,
    actual_bytes: int | None = None,
    width: int | None = None,
    height: int | None = None,
    duration_ms: int | None = None,
    sha256: str | None = None,
) -> None:
    """Persist asset verification status (ready/rejected) and probed metadata under RLS."""
    if status not in ("ready", "rejected"):
        raise ValueError(f"Invalid asset verification status: {status}")
    await conn.execute(
        """
        UPDATE assets
        SET status = $3,
            bytes = COALESCE($4, bytes),
            width = COALESCE($5, width),
            height = COALESCE($6, height),
            duration_ms = COALESCE($7, duration_ms),
            sha256 = COALESCE($8, sha256),
            updated_at = now()
        WHERE id = $1::uuid AND business_id = $2::uuid
        """,
        asset_id,
        business_id,
        status,
        actual_bytes,
        width,
        height,
        duration_ms,
        sha256,
    )


async def load_project_primary_source_key(
    conn: asyncpg.Connection,
    *,
    business_id: str,
    project_id: str,
) -> tuple[str | None, str | None]:
    """Return (asset_id, storage_key) for the primary clip in a project under RLS."""
    proj_row = await conn.fetchrow(
        """
        SELECT edl_json
        FROM projects
        WHERE id = $1::uuid AND business_id = $2::uuid AND deleted_at IS NULL
        """,
        project_id,
        business_id,
    )
    if proj_row is not None:
        edl = _decode_json(proj_row["edl_json"])
        raw_clips = edl.get("video_clips")
        clips: list[Any] = raw_clips if isinstance(raw_clips, list) else []
        for clip in clips:
            if isinstance(clip, dict) and clip.get("source_asset_id"):
                aid = str(clip["source_asset_id"])
                row = await conn.fetchrow(
                    """
                    SELECT id, storage_key
                    FROM assets
                    WHERE id = $1::uuid AND business_id = $2::uuid AND deleted_at IS NULL
                    """,
                    aid,
                    business_id,
                )
                if row is not None:
                    return str(row["id"]), str(row["storage_key"])

    fallback = await conn.fetchrow(
        """
        SELECT id, storage_key
        FROM assets
        WHERE business_id = $1::uuid
          AND kind = 'source_video'
          AND status = 'ready'
          AND deleted_at IS NULL
        ORDER BY created_at DESC
        LIMIT 1
        """,
        business_id,
    )
    if fallback is not None:
        return str(fallback["id"]), str(fallback["storage_key"])
    return None, None


async def persist_analysis_results(
    conn: asyncpg.Connection,
    *,
    redis_client: Redis | None,
    business_id: str,
    job_id: str,
    project_id: str,
    suggestions: list[dict[str, Any]],
    hook_score: int | None,
    hook_fix: str | None,
    transcript: dict[str, Any],
) -> None:
    """Persist real ASR/analysis suggestions and hook check into render_jobs.options_json."""
    existing_raw = await conn.fetchval(
        "SELECT options_json FROM render_jobs WHERE id = $1::uuid AND business_id = $2::uuid",
        job_id,
        business_id,
    )
    options = _decode_json(existing_raw)
    options["suggestions"] = suggestions
    options["hook_score"] = hook_score
    options["hook_fix"] = hook_fix
    options["transcript"] = {
        "engine": transcript.get("engine"),
        "language": transcript.get("language"),
        "duration_ms": transcript.get("duration_ms"),
        "has_audio": transcript.get("has_audio"),
        "text": transcript.get("text", ""),
        "storage_key": transcript.get("storage_key"),
        "silence_count": len(transcript.get("silence_ranges", []) or []),
        "speech_count": len(transcript.get("speech_ranges", []) or []),
    }
    await conn.execute(
        """
        UPDATE render_jobs
        SET options_json = $3::jsonb,
            updated_at = now()
        WHERE id = $1::uuid AND business_id = $2::uuid
        """,
        job_id,
        business_id,
        json.dumps(options),
    )
    _ = project_id
    await update_job_state_and_publish(
        conn,
        redis_client=redis_client,
        business_id=business_id,
        job_id=job_id,
        state="done",
        progress_pct=100,
        stage="done",
        error_code=None,
        mark_finished=True,
    )


async def persist_thumbnail_asset(
    conn: asyncpg.Connection,
    *,
    business_id: str,
    storage_key: str,
    bytes_written: int,
    width: int,
    sha256: str,
) -> str:
    """Upsert a generated JPEG thumbnail asset row under RLS."""
    asset_id = str(uuid.uuid4())
    await conn.execute(
        """
        INSERT INTO assets (
            id, business_id, kind, storage_key, bytes, mime, width, status, sha256, created_at, updated_at
        )
        VALUES ($1::uuid, $2::uuid, 'thumbnail', $3, $4, 'image/jpeg', $5, 'ready', $6, now(), now())
        ON CONFLICT (storage_key) DO UPDATE
          SET bytes = EXCLUDED.bytes, width = EXCLUDED.width, sha256 = EXCLUDED.sha256,
              status = 'ready', updated_at = now()
        """,
        asset_id,
        business_id,
        storage_key,
        max(0, int(bytes_written)),
        max(0, int(width)),
        sha256,
    )
    fetched = await conn.fetchval(
        "SELECT id FROM assets WHERE business_id = $1::uuid AND storage_key = $2",
        business_id,
        storage_key,
    )
    return str(fetched) if fetched is not None else asset_id


async def load_job_export_storage_keys(
    conn: asyncpg.Connection,
    *,
    business_id: str,
    job_id: str,
) -> list[str]:
    """Return storage_keys for completed render outputs of a job under RLS."""
    rows = await conn.fetch(
        """
        SELECT a.storage_key
        FROM render_outputs ro
        JOIN assets a ON a.id = ro.asset_id AND a.business_id = ro.business_id
        WHERE ro.render_job_id = $1::uuid
          AND ro.business_id = $2::uuid
          AND ro.state = 'done'
          AND a.deleted_at IS NULL
        ORDER BY ro.created_at ASC
        """,
        job_id,
        business_id,
    )
    return [str(r["storage_key"]) for r in rows]


async def apply_billing_webhook_idempotent(
    conn: asyncpg.Connection,
    *,
    redis_client: Redis | None,
    normalized: dict[str, Any],
) -> str:
    """Apply a verified billing webhook once, updating subscriptions under RLS."""
    event_id = str(normalized["event_id"])
    row = await conn.fetchrow(
        "SELECT id, status FROM billing_webhook_events WHERE event_id = $1 FOR UPDATE",
        event_id,
    )
    if row is not None and str(row["status"]) == "processed":
        return "duplicate"

    business_id = str(normalized["business_id"])
    plan_code = str(normalized["plan_code"])
    sub_status = str(normalized["subscription_status"])
    provider = str(normalized["provider"])
    provider_sub_id = normalized.get("provider_subscription_id")
    period_start = normalized["period_start"]
    period_end = normalized["period_end"]

    await set_tenant_scope(conn, business_id)
    plan_id = await conn.fetchval("SELECT id FROM plans WHERE code = $1", plan_code)
    if plan_id is None:
        plan_id = await conn.fetchval("SELECT id FROM plans WHERE code = 'studio'")
    if plan_id is None:
        raise LookupError(f"Plan not found: {plan_code}")

    existing_sub_id = None
    if provider_sub_id:
        existing_sub_id = await conn.fetchval(
            """
            SELECT id FROM subscriptions
            WHERE business_id = $1::uuid AND provider_subscription_id = $2
            """,
            business_id,
            str(provider_sub_id),
        )
    if existing_sub_id is None:
        existing_sub_id = await conn.fetchval(
            """
            SELECT id FROM subscriptions
            WHERE business_id = $1::uuid
            ORDER BY period_end DESC
            LIMIT 1
            """,
            business_id,
        )

    if existing_sub_id is not None:
        await conn.execute(
            """
            UPDATE subscriptions
            SET plan_id = $2::uuid,
                status = $3,
                period_start = $4,
                period_end = $5,
                provider = $6,
                provider_subscription_id = COALESCE($7, provider_subscription_id),
                updated_at = now()
            WHERE id = $1::uuid AND business_id = $8::uuid
            """,
            str(existing_sub_id),
            str(plan_id),
            sub_status,
            period_start,
            period_end,
            provider,
            str(provider_sub_id) if provider_sub_id else None,
            business_id,
        )
    else:
        await conn.execute(
            """
            INSERT INTO subscriptions (
                id, business_id, plan_id, status, period_start, period_end,
                provider, provider_subscription_id, created_at, updated_at
            )
            VALUES ($1::uuid, $2::uuid, $3::uuid, $4, $5, $6, $7, $8, now(), now())
            """,
            str(uuid.uuid4()),
            business_id,
            str(plan_id),
            sub_status,
            period_start,
            period_end,
            provider,
            str(provider_sub_id) if provider_sub_id else None,
        )

    if row is not None:
        await conn.execute(
            """
            UPDATE billing_webhook_events
            SET status = 'processed', processed_at = now(), updated_at = now()
            WHERE id = $1::uuid
            """,
            str(row["id"]),
        )
    if redis_client is not None:
        metric_key = "metrics:checkout:succeeded" if sub_status == "active" else "metrics:checkout:failed"
        await redis_client.incr(metric_key)
    return "processed"
