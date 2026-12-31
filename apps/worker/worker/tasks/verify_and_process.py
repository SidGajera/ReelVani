"""Worker verification, 720p 9:16 proxy transcode, waveform, and image variant specs.

All FFmpeg / ffprobe calls use arg lists ONLY (never shell=True).
"""
from __future__ import annotations

import asyncio
import hashlib
import json
import shutil
import tempfile
from dataclasses import dataclass
from pathlib import Path
from typing import Protocol

MAX_VIDEO_BYTES = 500 * 1024 * 1024
MAX_VIDEO_DURATION_MS = 180_000
IMAGE_VARIANT_WIDTHS: tuple[int, ...] = (64, 128, 256, 320, 640, 1080)
IMAGE_VARIANT_FORMATS: tuple[str, ...] = ("webp", "avif", "jpg")
IMMUTABLE_CACHE_CONTROL = "public, max-age=31536000, immutable"
LIST_IMAGE_MAX_BYTES = 150 * 1024

_FORBIDDEN_PREFIXES: tuple[bytes, ...] = (
    b"MZ",
    b"\x7fELF",
    b"\xca\xfe\xba\xbe",
    b"\xcf\xfa\xed\xfe",
    b"#!",
    b"PK\x03\x04",
)


@dataclass(frozen=True)
class AssetVerificationResult:
    status: str  # "ready" or "rejected"
    reason: str | None = None
    detected_mime: str | None = None
    enqueue_proxy: bool = False
    enqueue_thumbnail: bool = False
    enqueue_waveform: bool = False
    enqueue_variants: bool = False


@dataclass(frozen=True)
class VariantSpec:
    width: int
    ext: str
    key: str
    cache_control: str = IMMUTABLE_CACHE_CONTROL


def sniff_magic(header: bytes) -> str | None:
    if len(header) < 4:
        return None
    if any(header.startswith(prefix) for prefix in _FORBIDDEN_PREFIXES):
        return None
    if header.startswith(b"\xff\xd8\xff"):
        return "image/jpeg"
    if header.startswith(b"\x89PNG\r\n\x1a\n"):
        return "image/png"
    if len(header) >= 12 and header[:4] == b"RIFF" and header[8:12] == b"WEBP":
        return "image/webp"
    if len(header) >= 12 and header[:4] == b"RIFF" and header[8:12] == b"WAVE":
        return "audio/wav"
    if header.startswith(b"ID3") or (header[0] == 0xFF and (header[1] & 0xE0) == 0xE0):
        return "audio/mpeg"
    if header.startswith(b"\x1a\x45\xdf\xa3"):
        return "video/webm"
    if len(header) >= 12 and header[4:8] == b"ftyp":
        if header[8:12] == b"qt  ":
            return "video/quicktime"
        if header[8:12] in (b"M4A ", b"M4B "):
            return "audio/mp4"
        return "video/mp4"
    return None


def verify_uploaded_bytes(
    *,
    kind: str,
    declared_mime: str,
    actual_bytes: int,
    header: bytes,
    duration_ms: int | None = None,
) -> AssetVerificationResult:
    """Validate uploaded bytes in worker before marking asset ready or rejected."""
    detected = sniff_magic(header)
    if detected is None:
        return AssetVerificationResult(status="rejected", reason="invalid_magic_bytes")
    if actual_bytes <= 0:
        return AssetVerificationResult(status="rejected", reason="empty_file")

    if kind == "source_video":
        if actual_bytes > MAX_VIDEO_BYTES:
            return AssetVerificationResult(status="rejected", reason="file_too_large")
        if duration_ms is not None and duration_ms > MAX_VIDEO_DURATION_MS:
            return AssetVerificationResult(status="rejected", reason="video_too_long")
        if detected not in ("video/mp4", "video/quicktime", "video/webm"):
            return AssetVerificationResult(status="rejected", reason="mime_mismatch", detected_mime=detected)
        return AssetVerificationResult(
            status="ready",
            detected_mime=detected,
            enqueue_proxy=True,
            enqueue_thumbnail=True,
            enqueue_waveform=True,
            enqueue_variants=True,
        )

    if kind in ("source_image", "logo", "thumbnail"):
        if detected != declared_mime.strip().lower():
            return AssetVerificationResult(status="rejected", reason="mime_mismatch", detected_mime=detected)
        return AssetVerificationResult(
            status="ready",
            detected_mime=detected,
            enqueue_variants=True,
        )

    if detected != declared_mime.strip().lower():
        return AssetVerificationResult(status="rejected", reason="mime_mismatch", detected_mime=detected)
    return AssetVerificationResult(status="ready", detected_mime=detected, enqueue_waveform=True)


def build_ffprobe_args(input_path: str) -> list[str]:
    return [
        "ffprobe",
        "-v", "error",
        "-print_format", "json",
        "-show_format",
        "-show_streams",
        input_path,
    ]


def build_proxy_transcode_args(input_path: str, output_path: str) -> list[str]:
    """720p, 9:16 friendly, low-bitrate proxy so editing stays smooth on low-end phones."""
    return [
        "ffmpeg",
        "-y",
        "-i", input_path,
        "-map_metadata", "-1",
        "-vf", "scale=720:1280:force_original_aspect_ratio=decrease",
        "-c:v", "libx264",
        "-preset", "veryfast",
        "-b:v", "1200k",
        "-maxrate", "1500k",
        "-bufsize", "2400k",
        "-pix_fmt", "yuv420p",
        "-c:a", "aac",
        "-b:a", "96k",
        "-movflags", "+faststart",
        output_path,
    ]


def build_thumbnail_args(input_path: str, output_path: str) -> list[str]:
    return [
        "ffmpeg",
        "-y",
        "-i", input_path,
        "-ss", "00:00:00.500",
        "-frames:v", "1",
        "-vf", "scale=320:-2",
        output_path,
    ]


def build_waveform_args(input_path: str, output_path: str) -> list[str]:
    return [
        "ffmpeg",
        "-y",
        "-i", input_path,
        "-ac", "1",
        "-ar", "8000",
        "-f", "f32le",
        output_path,
    ]


@dataclass(frozen=True)
class AssetInspectionResult:
    status: str  # "ready", "rejected", or "retry" (transient error, do not reject)
    reason: str | None = None
    retryable: bool = False
    actual_bytes: int = 0
    width: int | None = None
    height: int | None = None
    duration_ms: int | None = None
    sha256: str | None = None


class TransientVerificationError(RuntimeError):
    """Temporary ffprobe/storage error that should retry rather than reject the asset."""


class AssetStorage(Protocol):
    async def download_to_path(self, storage_key: str, dest: Path) -> None: ...


def _compute_sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        while chunk := fh.read(1024 * 1024):
            h.update(chunk)
    return h.hexdigest()


async def _run_ffprobe(path: Path, timeout_seconds: float = 20.0) -> dict[str, object]:
    ffprobe_bin = shutil.which("ffprobe")
    if ffprobe_bin is None:
        raise TransientVerificationError("ffprobe_missing")
    args = build_ffprobe_args(str(path))
    args[0] = ffprobe_bin
    try:
        proc = await asyncio.create_subprocess_exec(
            *args,
            stdout=asyncio.subprocess.PIPE,
            stderr=asyncio.subprocess.PIPE,
        )
    except OSError as exc:
        raise TransientVerificationError("ffprobe_transient_error") from exc
    try:
        stdout_b, _stderr_b = await asyncio.wait_for(proc.communicate(), timeout=timeout_seconds)
    except TimeoutError:
        proc.kill()
        await proc.wait()
        raise TransientVerificationError("ffprobe_timeout") from None
    if proc.returncode != 0:
        raise RuntimeError("ffprobe_failed")
    data = json.loads(stdout_b.decode("utf-8", errors="ignore"))
    if not isinstance(data, dict):
        raise RuntimeError("ffprobe_invalid_json")
    return data


async def verify_asset_file(
    path: Path,
    *,
    kind: str,
    declared_mime: str,
    declared_bytes: int | None = None,
) -> AssetInspectionResult:
    """Minimal real verification: size, magic bytes, and ffprobe (no thumbnails/analysis).

    Never returns status='ready' unless every applicable check passes.
    """
    if not path.exists():
        return AssetInspectionResult(status="rejected", reason="missing_file")

    actual_bytes = path.stat().st_size
    if actual_bytes <= 0:
        return AssetInspectionResult(status="rejected", reason="empty_file", actual_bytes=0)
    if declared_bytes is not None and declared_bytes > 0 and actual_bytes != declared_bytes:
        return AssetInspectionResult(
            status="rejected",
            reason="size_mismatch",
            actual_bytes=actual_bytes,
        )

    with path.open("rb") as fh:
        header = fh.read(64)

    basic = verify_uploaded_bytes(
        kind=kind,
        declared_mime=declared_mime,
        actual_bytes=actual_bytes,
        header=header,
    )
    if basic.status != "ready":
        return AssetInspectionResult(status="rejected", reason=basic.reason, actual_bytes=actual_bytes)

    # Optional ClamAV antivirus scan hook (runs only when CLAMAV_HOST env var is set).
    from worker.tasks.antivirus import scan_file_clamav

    try:
        av = await scan_file_clamav(path)
    except Exception:  # noqa: BLE001
        return AssetInspectionResult(
            status="retry",
            reason="antivirus_transient_error",
            retryable=True,
            actual_bytes=actual_bytes,
        )
    if av.status == "infected":
        return AssetInspectionResult(
            status="rejected",
            reason="malware_detected",
            retryable=False,
            actual_bytes=actual_bytes,
        )

    width: int | None = None
    height: int | None = None
    duration_ms: int | None = None

    if kind in ("source_video", "audio"):
        try:
            probe = await _run_ffprobe(path)
        except TransientVerificationError as exc:
            return AssetInspectionResult(
                status="retry",
                reason=str(exc) or "ffprobe_transient_error",
                retryable=True,
                actual_bytes=actual_bytes,
            )
        except Exception as exc:  # noqa: BLE001
            return AssetInspectionResult(
                status="rejected",
                reason=str(exc) or "ffprobe_failed",
                retryable=False,
                actual_bytes=actual_bytes,
            )

        streams = probe.get("streams")
        fmt = probe.get("format")
        if not isinstance(streams, list) or not streams:
            return AssetInspectionResult(
                status="rejected",
                reason="no_streams",
                actual_bytes=actual_bytes,
            )

        if kind == "source_video":
            v_stream = next(
                (s for s in streams if isinstance(s, dict) and s.get("codec_type") == "video"),
                None,
            )
            if v_stream is None:
                return AssetInspectionResult(
                    status="rejected",
                    reason="no_video_stream",
                    actual_bytes=actual_bytes,
                )
            raw_w = v_stream.get("width")
            raw_h = v_stream.get("height")
            width = int(raw_w) if isinstance(raw_w, (int, float)) else 0
            height = int(raw_h) if isinstance(raw_h, (int, float)) else 0
            if width <= 0 or height <= 0:
                return AssetInspectionResult(
                    status="rejected",
                    reason="invalid_dimensions",
                    actual_bytes=actual_bytes,
                )

        if isinstance(fmt, dict) and fmt.get("duration") is not None:
            try:
                dur_s = float(str(fmt["duration"]))
            except ValueError:
                return AssetInspectionResult(
                    status="rejected",
                    reason="invalid_duration",
                    actual_bytes=actual_bytes,
                )
            if dur_s <= 0:
                return AssetInspectionResult(
                    status="rejected",
                    reason="invalid_duration",
                    actual_bytes=actual_bytes,
                )
            duration_ms = int(round(dur_s * 1000))
            if kind == "source_video" and duration_ms > MAX_VIDEO_DURATION_MS:
                return AssetInspectionResult(
                    status="rejected",
                    reason="video_too_long",
                    actual_bytes=actual_bytes,
                    duration_ms=duration_ms,
                )
        elif kind == "source_video":
            return AssetInspectionResult(
                status="rejected",
                reason="missing_duration",
                actual_bytes=actual_bytes,
            )

    digest = await asyncio.to_thread(_compute_sha256, path)
    return AssetInspectionResult(
        status="ready",
        actual_bytes=actual_bytes,
        width=width,
        height=height,
        duration_ms=duration_ms,
        sha256=digest,
    )


async def handle_verify_asset_upload(
    *,
    asset_id: str,
    storage_key: str,
    kind: str,
    declared_mime: str,
    declared_bytes: int | None,
    storage: AssetStorage,
    scratch_root: Path | None = None,
) -> AssetInspectionResult:
    """Download object to scratch, run size/magic/ffprobe checks, always clean scratch."""
    base_dir = scratch_root or Path(tempfile.gettempdir())
    scratch_dir = base_dir / f"reelvani-verify-{asset_id}"
    scratch_dir.mkdir(parents=True, exist_ok=True)
    dest = scratch_dir / f"upload{Path(storage_key).suffix or '.bin'}"
    try:
        await storage.download_to_path(storage_key, dest)
    except Exception:  # noqa: BLE001
        shutil.rmtree(scratch_dir, ignore_errors=True)
        return AssetInspectionResult(
            status="retry",
            reason="storage_transient_error",
            retryable=True,
        )
    try:
        return await verify_asset_file(
            dest,
            kind=kind,
            declared_mime=declared_mime,
            declared_bytes=declared_bytes,
        )
    except Exception:  # noqa: BLE001
        return AssetInspectionResult(
            status="retry",
            reason="inspect_transient_error",
            retryable=True,
        )
    finally:
        shutil.rmtree(scratch_dir, ignore_errors=True)


def build_image_variant_specs(business_id: str, asset_id: str, digest12: str) -> list[VariantSpec]:
    """Create immutable variant keys for 64/128/256/320/640/1080 in WebP, AVIF, and JPEG."""
    safe_digest = digest12.lower()[:12]
    specs: list[VariantSpec] = []
    for width in IMAGE_VARIANT_WIDTHS:
        for ext in IMAGE_VARIANT_FORMATS:
            specs.append(
                VariantSpec(
                    width=width,
                    ext=ext,
                    key=f"{business_id}/{asset_id}/variants/{safe_digest}_{width}.{ext}",
                )
            )
    return specs
