"""Thumbnail task: real FFmpeg JPEG frame extraction and optional object storage upload.

All FFmpeg/ffprobe calls use argument lists ONLY (never shell=True).
"""
from __future__ import annotations

import asyncio
import hashlib
import shutil
import tempfile
from pathlib import Path
from typing import Any, Protocol

from worker.job import JobEnvelope, JobOutcome, JobState
from worker.tasks.verify_and_process import build_thumbnail_args

TASK_NAME = "thumbnail"


class ThumbnailStorage(Protocol):
    async def download_to_path(self, storage_key: str, dest: Path) -> None: ...
    async def upload_from_path(self, src: Path, storage_key: str, content_type: str) -> int: ...


def _compute_sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        while chunk := fh.read(1024 * 1024):
            h.update(chunk)
    return h.hexdigest()


async def _run_ffmpeg_frame(ffmpeg_bin: str, input_path: Path, output_path: Path, timestamp_s: float, width: int) -> bool:
    args = build_thumbnail_args(str(input_path), str(output_path))
    args[0] = ffmpeg_bin
    ss_idx = args.index("-ss")
    args[ss_idx + 1] = f"{max(0.0, timestamp_s):.3f}"
    vf_idx = args.index("-vf")
    args[vf_idx + 1] = f"scale={max(64, width)}:-2"
    args.extend(["-q:v", "3"])
    proc = await asyncio.create_subprocess_exec(
        *args,
        stdout=asyncio.subprocess.PIPE,
        stderr=asyncio.subprocess.PIPE,
    )
    try:
        await asyncio.wait_for(proc.communicate(), timeout=30.0)
    except TimeoutError:
        proc.kill()
        await proc.wait()
        return False
    return proc.returncode == 0 and output_path.exists() and output_path.stat().st_size > 0


async def extract_thumbnail(
    input_path: Path,
    output_path: Path,
    *,
    timestamp_s: float = 0.5,
    width: int = 320,
) -> dict[str, Any]:
    """Extract a real JPEG thumbnail frame using FFmpeg (falls back to 0.0s for short clips)."""
    ffmpeg_bin = shutil.which("ffmpeg")
    if ffmpeg_bin is None:
        raise RuntimeError("ffmpeg_missing")
    if not input_path.exists():
        raise FileNotFoundError(f"Input file missing: {input_path}")
    output_path.parent.mkdir(parents=True, exist_ok=True)
    ok = await _run_ffmpeg_frame(ffmpeg_bin, input_path, output_path, timestamp_s, width)
    if not ok and timestamp_s > 0.0:
        ok = await _run_ffmpeg_frame(ffmpeg_bin, input_path, output_path, 0.0, width)
    if not ok:
        raise RuntimeError("thumbnail_ffmpeg_failed")
    digest = await asyncio.to_thread(_compute_sha256, output_path)
    return {
        "output_path": str(output_path),
        "bytes": output_path.stat().st_size,
        "width": width,
        "sha256": digest,
    }


async def handle(
    envelope: JobEnvelope,
    *,
    storage: ThumbnailStorage | None = None,
    scratch_root: Path | None = None,
) -> JobOutcome:
    """Generate a real JPEG thumbnail from local input_path or object storage_key."""
    params = envelope.params
    raw_input = str(params.get("input_path") or "").strip()
    storage_key = str(params.get("storage_key") or "").strip()
    asset_id = str(params.get("asset_id") or envelope.job_id).strip()
    width = int(params.get("width") or 320)
    timestamp_s = float(params.get("timestamp_s") or 0.5)
    raw_output_path = str(params.get("output_path") or "").strip()

    if not raw_input and not storage_key:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="missing_thumbnail_input",
            error_message="Provide storage_key or input_path for thumbnail generation.",
        )

    base_dir = scratch_root or Path(tempfile.gettempdir())
    scratch_dir = base_dir / f"reelvani-thumb-{envelope.job_id}"
    scratch_dir.mkdir(parents=True, exist_ok=True)
    try:
        if raw_input:
            src_path = Path(raw_input)
        else:
            if storage is None:
                return JobOutcome(
                    state=JobState.FAILED,
                    error_code="storage_not_configured",
                    error_message="Storage adapter is required when using storage_key.",
                )
            src_path = scratch_dir / f"source{Path(storage_key).suffix or '.mp4'}"
            await storage.download_to_path(storage_key, src_path)

        out_path = Path(raw_output_path) if raw_output_path else (scratch_dir / "thumb.jpg")
        meta = await extract_thumbnail(src_path, out_path, timestamp_s=timestamp_s, width=width)
        thumb_key = str(params.get("output_storage_key") or f"{envelope.tenant_id}/{asset_id}/thumb.jpg")
        if storage is not None and envelope.tenant_id and envelope.tenant_id != "-":
            uploaded_bytes = await storage.upload_from_path(out_path, thumb_key, "image/jpeg")
            meta["storage_key"] = thumb_key
            meta["bytes"] = uploaded_bytes
        return JobOutcome(state=JobState.DONE, outputs=meta)
    except FileNotFoundError:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="source_not_found",
            error_message="Source media file could not be found for thumbnail generation.",
        )
    except Exception as exc:  # noqa: BLE001
        return JobOutcome(
            state=JobState.FAILED,
            error_code="thumbnail_failed",
            error_message=str(exc) or "Thumbnail generation failed.",
        )
    finally:
        if not raw_output_path:
            shutil.rmtree(scratch_dir, ignore_errors=True)
