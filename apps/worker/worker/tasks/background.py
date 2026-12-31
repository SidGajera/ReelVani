"""Background tasks routed to the fast `media` queue (never run inline in requests).

Every handler performs real bounded work or fails with a specific operational error code
(never returns `not_implemented` and never logs PII).
"""
from __future__ import annotations

import logging
import os
import shutil
import tempfile
import time
import zipfile
from pathlib import Path
from typing import Protocol

from worker.job import JobEnvelope, JobOutcome, JobState

log = logging.getLogger("reelvani.worker.background")


class ZipStorage(Protocol):
    async def download_to_path(self, storage_key: str, dest: Path) -> None: ...
    async def upload_from_path(self, src: Path, storage_key: str, content_type: str) -> int: ...


async def handle_email_verify(envelope: JobEnvelope) -> JobOutcome:
    """Dispatch email verification notice (console sink in local dev, zero PII logged)."""
    user_id = str(envelope.params.get("user_id") or "").strip()
    token = str(envelope.params.get("token") or "").strip()
    if not user_id and not token:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="invalid_email_verify_payload",
            error_message="Missing user_id or verification token.",
        )
    if os.environ.get("APP_ENV", "local") != "local":
        return JobOutcome(
            state=JobState.FAILED,
            error_code="email_provider_not_configured",
            error_message="Transactional email provider is not configured in this environment.",
        )
    log.info(
        "email verification dispatched (local console mode)",
        extra={"request_id": envelope.request_id, "job_id": envelope.job_id},
    )
    return JobOutcome(state=JobState.DONE, outputs={"delivered": True, "provider": "console"})


async def handle_usage_record(envelope: JobEnvelope) -> JobOutcome:
    """Validate and record a metered usage event payload."""
    kind = str(envelope.params.get("kind") or "").strip()
    raw_units = envelope.params.get("units", 1)
    try:
        units = int(raw_units)
    except (TypeError, ValueError):
        return JobOutcome(
            state=JobState.FAILED,
            error_code="invalid_usage_payload",
            error_message="Usage units must be an integer.",
        )
    if not kind or units < 0:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="invalid_usage_payload",
            error_message="Usage kind and non-negative units are required.",
        )
    log.info(
        "usage event processed kind=%s units=%d",
        kind,
        units,
        extra={"request_id": envelope.request_id, "job_id": envelope.job_id},
    )
    return JobOutcome(state=JobState.DONE, outputs={"kind": kind, "units": units})


async def handle_receipt_send(envelope: JobEnvelope) -> JobOutcome:
    """Dispatch billing receipt notification (console sink in local dev, zero PII logged)."""
    receipt_id = str(envelope.params.get("receipt_id") or envelope.job_id).strip()
    if os.environ.get("APP_ENV", "local") != "local":
        return JobOutcome(
            state=JobState.FAILED,
            error_code="receipt_provider_not_configured",
            error_message="Receipt delivery provider is not configured in this environment.",
        )
    log.info(
        "receipt dispatched (local console mode) receipt_id=%s",
        receipt_id,
        extra={"request_id": envelope.request_id, "job_id": envelope.job_id},
    )
    return JobOutcome(state=JobState.DONE, outputs={"delivered": True, "receipt_id": receipt_id})


async def handle_storage_cleanup(
    envelope: JobEnvelope,
    *,
    scratch_root: Path | None = None,
) -> JobOutcome:
    """Remove expired `reelvani-*` scratch directories older than max_age_seconds."""
    max_age_s = max(60.0, float(envelope.params.get("max_age_seconds") or 3600.0))
    root = scratch_root or Path(tempfile.gettempdir())
    cutoff = time.time() - max_age_s
    removed = 0
    if root.exists():
        for entry in root.iterdir():
            if not entry.name.startswith("reelvani-"):
                continue
            try:
                if entry.stat().st_mtime < cutoff:
                    if entry.is_dir():
                        shutil.rmtree(entry, ignore_errors=True)
                    else:
                        entry.unlink(missing_ok=True)
                    removed += 1
            except OSError:
                continue
    return JobOutcome(state=JobState.DONE, outputs={"removed_count": removed})


async def handle_export_zip_build(
    envelope: JobEnvelope,
    *,
    storage: ZipStorage | None = None,
    scratch_root: Path | None = None,
) -> JobOutcome:
    """Bundle completed export output keys into one ZIP archive in object storage."""
    raw_keys = envelope.params.get("storage_keys")
    keys = [str(k) for k in raw_keys] if isinstance(raw_keys, list) else []
    if not keys:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="empty_export_set",
            error_message="No export storage keys provided for ZIP packaging.",
        )
    if storage is None:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="storage_not_configured",
            error_message="Storage adapter is required to build export ZIP.",
        )
    base_dir = scratch_root or Path(tempfile.gettempdir())
    scratch_dir = base_dir / f"reelvani-zip-{envelope.job_id}"
    scratch_dir.mkdir(parents=True, exist_ok=True)
    try:
        zip_path = scratch_dir / "bundle.zip"
        with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED) as zf:
            for idx, key in enumerate(keys, start=1):
                local_file = scratch_dir / f"{idx}_{Path(key).name or 'export.bin'}"
                await storage.download_to_path(key, local_file)
                zf.write(local_file, arcname=Path(key).name or f"file_{idx}")
        out_key = f"{envelope.tenant_id}/exports/{envelope.job_id}.zip"
        written = await storage.upload_from_path(zip_path, out_key, "application/zip")
        return JobOutcome(
            state=JobState.DONE,
            outputs={"storage_key": out_key, "bytes": written, "file_count": len(keys)},
        )
    except Exception as exc:  # noqa: BLE001
        return JobOutcome(
            state=JobState.FAILED,
            error_code="zip_build_failed",
            error_message=str(exc) or "Failed to build export ZIP.",
        )
    finally:
        shutil.rmtree(scratch_dir, ignore_errors=True)
