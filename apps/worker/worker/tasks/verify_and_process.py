"""Worker verification, 720p 9:16 proxy transcode, waveform, and image variant specs.

All FFmpeg / ffprobe calls use arg lists ONLY (never shell=True).
"""
from __future__ import annotations

from dataclasses import dataclass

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
