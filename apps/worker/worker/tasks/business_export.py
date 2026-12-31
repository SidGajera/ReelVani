"""Per-business portable ZIP export builder (worker task `business.export`).

Exports business metadata, brand memory, projects (with EDL), project_assets,
assets metadata, usage events, render jobs/outputs, policy checks, README.txt,
manifest.json (row counts + SHA-256 checksums), and streams all media files
(originals and exports) from object storage into a single ZIP archive.
"""
from __future__ import annotations

import hashlib
import json
import logging
import tempfile
import uuid
import zipfile
from datetime import UTC, datetime
from decimal import Decimal
from pathlib import Path
from typing import Any, Protocol

import asyncpg

from worker.job import JobEnvelope, JobOutcome, JobState

log = logging.getLogger("reelvani.worker.business_export")

SCHEMA_VERSION = "1.0"

README_TEXT = """ReelVani Business Data Export
=============================

This archive contains a complete portable snapshot of one business workspace.
All timestamps are ISO-8601 UTC. All primary keys are UUIDv7 strings.

Files inside this ZIP:
- manifest.json         Schema version, export timestamp, table row counts, and SHA-256 checksums for every media file.
- business.json         Business profile (name, address, category, language, brand tint, AI toggle).
- business_members.json Membership roles linked to this business.
- brand_memory.json     Tone, caption style, color grade, and locked rules.
- projects.json         Video projects including full non-destructive EDL JSON.
- project_assets.json   Ordered links between projects and assets.
- assets.json           Media asset metadata (storage_key, bytes, mime, dimensions, sha256, zip_path).
- usage.json            Usage metering events for this business.
- render_jobs.json      Render job history and state metadata.
- render_outputs.json   Per-output render rows linked to render jobs and assets.
- policy_checks.json    Policy Shield and Face Lock audit findings.
- media/<asset_id>/...  Original and exported media files streamed from object storage.

How to import into another environment:
  python scripts/import_business.py --zip <this-file.zip> --target-db-url <postgresql-url> --target-storage-dir <dir>

Privacy note:
  No API keys, passwords, OTP codes, or session tokens are ever included in this export.
"""


class ExportStorage(Protocol):
    async def download_to_path(self, storage_key: str, dest: Path) -> None: ...
    async def upload_from_path(self, src: Path, storage_key: str, content_type: str) -> int: ...


def _json_default(value: Any) -> Any:
    if isinstance(value, uuid.UUID):
        return str(value)
    if isinstance(value, datetime):
        return value.astimezone(UTC).isoformat() if value.tzinfo else value.isoformat()
    if isinstance(value, Decimal):
        return str(value)
    if isinstance(value, (bytes, bytearray)):
        return value.decode("utf-8", errors="replace")
    raise TypeError(f"Unsupported JSON value type: {type(value).__name__}")


def _sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def _rows_to_dicts(rows: list[Any]) -> list[dict[str, Any]]:
    out: list[dict[str, Any]] = []
    for r in rows:
        d = dict(r)
        for k, v in list(d.items()):
            if isinstance(v, str) and k.endswith("_json"):
                try:
                    d[k] = json.loads(v)
                except ValueError:
                    pass
        out.append(d)
    return out


async def collect_business_tables(
    conn: asyncpg.Connection,
    *,
    business_id: str,
) -> dict[str, Any]:
    """Read every tenant table row for one business (caller sets app.business_id)."""
    biz_row = await conn.fetchrow(
        """
        SELECT id, owner_user_id, name, address_line1, address_line2, city, state,
               pincode, country, phone_e164, description, category, language_default,
               logo_asset_id, brand_tint_hex, ai_assist_enabled, created_at, updated_at, deleted_at
        FROM businesses
        WHERE id = $1::uuid
        """,
        business_id,
    )
    if biz_row is None:
        raise ValueError(f"Business {business_id} not found.")

    members = _rows_to_dicts(
        await conn.fetch(
            "SELECT business_id, user_id, role, created_at, updated_at "
            "FROM business_members WHERE business_id = $1::uuid ORDER BY created_at ASC",
            business_id,
        )
    )
    brand_memory = _rows_to_dicts(
        await conn.fetch(
            "SELECT id, business_id, key, value_json, locked, source, created_at, updated_at "
            "FROM brand_memory WHERE business_id = $1::uuid ORDER BY key ASC",
            business_id,
        )
    )
    assets = _rows_to_dicts(
        await conn.fetch(
            "SELECT id, business_id, kind, storage_key, bytes, mime, duration_ms, width, height, "
            "status, sha256, created_at, updated_at, deleted_at "
            "FROM assets WHERE business_id = $1::uuid ORDER BY created_at ASC",
            business_id,
        )
    )
    projects = _rows_to_dicts(
        await conn.fetch(
            "SELECT id, business_id, title, status, edl_json, edl_version, cover_asset_id, "
            "created_at, updated_at, deleted_at "
            "FROM projects WHERE business_id = $1::uuid ORDER BY created_at ASC",
            business_id,
        )
    )
    project_assets = _rows_to_dicts(
        await conn.fetch(
            "SELECT business_id, project_id, asset_id, position, created_at, updated_at "
            "FROM project_assets WHERE business_id = $1::uuid ORDER BY project_id, position ASC",
            business_id,
        )
    )
    render_jobs = _rows_to_dicts(
        await conn.fetch(
            "SELECT id, business_id, project_id, state, progress_pct, stage, options_json, "
            "idempotency_key, attempt, error_code, started_at, finished_at, created_at, updated_at "
            "FROM render_jobs WHERE business_id = $1::uuid ORDER BY created_at ASC",
            business_id,
        )
    )
    render_outputs = _rows_to_dicts(
        await conn.fetch(
            "SELECT id, business_id, render_job_id, kind, asset_id, state, error_code, "
            "created_at, updated_at "
            "FROM render_outputs WHERE business_id = $1::uuid ORDER BY created_at ASC",
            business_id,
        )
    )
    policy_checks = _rows_to_dicts(
        await conn.fetch(
            "SELECT id, business_id, project_id, result, findings_json, created_at, updated_at "
            "FROM policy_checks WHERE business_id = $1::uuid ORDER BY created_at ASC",
            business_id,
        )
    )
    usage = _rows_to_dicts(
        await conn.fetch(
            "SELECT id, business_id, kind, units, created_at, updated_at "
            "FROM usage_events WHERE business_id = $1::uuid ORDER BY created_at ASC",
            business_id,
        )
    )

    return {
        "business": _rows_to_dicts([biz_row])[0],
        "business_members": members,
        "brand_memory": brand_memory,
        "assets": assets,
        "projects": projects,
        "project_assets": project_assets,
        "render_jobs": render_jobs,
        "render_outputs": render_outputs,
        "policy_checks": policy_checks,
        "usage": usage,
    }


async def export_business_to_zip(
    conn: asyncpg.Connection,
    *,
    business_id: str,
    storage: ExportStorage,
    dest_zip: Path,
    include_deleted_assets: bool = False,
) -> dict[str, Any]:
    """Build a complete portable ZIP archive for one business and return its manifest."""
    data = await collect_business_tables(conn, business_id=business_id)
    files_manifest: dict[str, dict[str, Any]] = {}
    exported_at = datetime.now(UTC).isoformat()

    dest_zip.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="reelvani-export-") as tmp_dir:
        tmp_path = Path(tmp_dir)
        with zipfile.ZipFile(dest_zip, mode="w", compression=zipfile.ZIP_DEFLATED) as zf:
            # Stream media files (originals and exports) from storage into media/
            for asset in data["assets"]:
                if not include_deleted_assets and asset.get("deleted_at") is not None:
                    continue
                storage_key = str(asset.get("storage_key") or "")
                asset_id = str(asset["id"])
                if not storage_key:
                    continue
                filename = Path(storage_key).name or "original"
                arc_name = f"media/{asset_id}/{filename}"
                local_file = tmp_path / f"{asset_id}_{filename}"
                try:
                    await storage.download_to_path(storage_key, local_file)
                except FileNotFoundError:
                    log.warning("export skipped missing storage object key=%s", storage_key)
                    asset["export_missing"] = True
                    continue
                digest = _sha256_file(local_file)
                size_bytes = local_file.stat().st_size
                zf.write(local_file, arcname=arc_name)
                asset["zip_path"] = arc_name
                asset["export_sha256"] = digest
                files_manifest[arc_name] = {
                    "asset_id": asset_id,
                    "storage_key": storage_key,
                    "sha256": digest,
                    "bytes": size_bytes,
                }
                local_file.unlink(missing_ok=True)

            # Write JSON table files
            json_files = {
                "business.json": data["business"],
                "business_members.json": data["business_members"],
                "brand_memory.json": data["brand_memory"],
                "projects.json": data["projects"],
                "project_assets.json": data["project_assets"],
                "assets.json": data["assets"],
                "render_jobs.json": data["render_jobs"],
                "render_outputs.json": data["render_outputs"],
                "policy_checks.json": data["policy_checks"],
                "usage.json": data["usage"],
            }
            for fname, payload in json_files.items():
                encoded = json.dumps(payload, default=_json_default, indent=2, ensure_ascii=False)
                zf.writestr(fname, encoded.encode("utf-8"))

            row_counts = {
                "businesses": 1,
                "business_members": len(data["business_members"]),
                "brand_memory": len(data["brand_memory"]),
                "assets": len(data["assets"]),
                "projects": len(data["projects"]),
                "project_assets": len(data["project_assets"]),
                "render_jobs": len(data["render_jobs"]),
                "render_outputs": len(data["render_outputs"]),
                "policy_checks": len(data["policy_checks"]),
                "usage_events": len(data["usage"]),
            }
            manifest: dict[str, Any] = {
                "schema_version": SCHEMA_VERSION,
                "business_id": business_id,
                "exported_at": exported_at,
                "row_counts": row_counts,
                "files": files_manifest,
            }
            zf.writestr("manifest.json", json.dumps(manifest, indent=2).encode("utf-8"))
            zf.writestr("README.txt", README_TEXT.encode("utf-8"))

    return manifest


async def handle_business_export(
    envelope: JobEnvelope,
    *,
    conn: asyncpg.Connection,
    storage: ExportStorage,
) -> JobOutcome:
    """Worker entrypoint for outbox topic `business.export`."""
    business_id = str(envelope.params.get("business_id") or envelope.tenant_id or "").strip()
    export_id = str(envelope.params.get("export_id") or envelope.job_id or uuid.uuid4()).strip()
    storage_key = str(envelope.params.get("storage_key") or f"{business_id}/exports/{export_id}.zip")
    if not business_id:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="invalid_business_export_payload",
            error_message="Missing business_id for business export.",
        )

    with tempfile.TemporaryDirectory(prefix="reelvani-biz-zip-") as tmp_dir:
        zip_path = Path(tmp_dir) / f"{export_id}.zip"
        manifest = await export_business_to_zip(
            conn,
            business_id=business_id,
            storage=storage,
            dest_zip=zip_path,
        )
        size_bytes = await storage.upload_from_path(zip_path, storage_key, "application/zip")
        zip_sha = _sha256_file(zip_path)

    log.info(
        "business export built bytes=%d files=%d",
        size_bytes,
        len(manifest["files"]),
        extra={"request_id": envelope.request_id, "job_id": export_id},
    )
    return JobOutcome(
        state=JobState.DONE,
        outputs={
            "export_id": export_id,
            "storage_key": storage_key,
            "bytes": size_bytes,
            "sha256": zip_sha,
            "file_count": len(manifest["files"]),
        },
    )
