"""Upload validation by declared limits AND real magic bytes (never file extension)."""
from __future__ import annotations

from dataclasses import dataclass

from app.core.errors import AppError

ALLOWED_VIDEO_MIMES = frozenset({"video/mp4", "video/quicktime", "video/webm"})
ALLOWED_IMAGE_MIMES = frozenset({"image/jpeg", "image/png", "image/webp"})
ALLOWED_AUDIO_MIMES = frozenset({"audio/mpeg", "audio/wav", "audio/mp4"})

MAX_VIDEO_BYTES = 500 * 1024 * 1024  # 500 MB
MAX_VIDEO_DURATION_MS = 180_000  # 3 minutes
MAX_IMAGE_BYTES = 10 * 1024 * 1024
MAX_AUDIO_BYTES = 50 * 1024 * 1024

_FORBIDDEN_EXECUTABLE_PREFIXES: tuple[bytes, ...] = (
    b"MZ",  # Windows PE (.exe, .dll)
    b"\x7fELF",  # Linux ELF
    b"\xca\xfe\xba\xbe",  # Mach-O fat binary
    b"\xcf\xfa\xed\xfe",  # Mach-O 64-bit
    b"\xfe\xed\xfa\xcf",
    b"#!",  # shell script
    b"PK\x03\x04",  # zip/jar/apk disguised as media
)


@dataclass(frozen=True)
class MagicCheckResult:
    ok: bool
    detected_mime: str | None
    reason: str | None = None


def validate_declared_upload(
    *,
    kind: str,
    mime: str,
    byte_size: int,
    duration_ms: int | None = None,
) -> None:
    clean_mime = mime.strip().lower()
    if byte_size <= 0:
        raise AppError(422, "invalid_file_size", "File must not be empty.")

    if kind == "source_video":
        if clean_mime not in ALLOWED_VIDEO_MIMES:
            raise AppError(422, "unsupported_mime", "Upload an MP4, MOV, or WebM video.")
        if byte_size > MAX_VIDEO_BYTES:
            raise AppError(422, "file_too_large", "Source video must be 500 MB or smaller.")
        if duration_ms is not None and duration_ms > MAX_VIDEO_DURATION_MS:
            raise AppError(422, "video_too_long", "Source video must be 3 minutes or shorter.")
        return

    if kind in ("source_image", "logo", "thumbnail"):
        if clean_mime not in ALLOWED_IMAGE_MIMES:
            raise AppError(422, "unsupported_mime", "Upload a JPG, PNG, or WebP image.")
        if byte_size > MAX_IMAGE_BYTES:
            raise AppError(422, "file_too_large", "Image must be 10 MB or smaller.")
        return

    if kind == "audio":
        if clean_mime not in ALLOWED_AUDIO_MIMES:
            raise AppError(422, "unsupported_mime", "Upload an MP3, WAV, or M4A audio file.")
        if byte_size > MAX_AUDIO_BYTES:
            raise AppError(422, "file_too_large", "Audio file must be 50 MB or smaller.")
        return

    raise AppError(422, "unsupported_kind", "Unsupported asset kind for upload.")


def sniff_magic_mime(header: bytes) -> MagicCheckResult:
    """Detect real media type strictly from leading magic bytes; block executables."""
    if not header or len(header) < 4:
        return MagicCheckResult(ok=False, detected_mime=None, reason="file_too_short")

    for prefix in _FORBIDDEN_EXECUTABLE_PREFIXES:
        if header.startswith(prefix):
            return MagicCheckResult(ok=False, detected_mime=None, reason="executable_or_archive_rejected")

    if header.startswith(b"\xff\xd8\xff"):
        return MagicCheckResult(ok=True, detected_mime="image/jpeg")
    if header.startswith(b"\x89PNG\r\n\x1a\n"):
        return MagicCheckResult(ok=True, detected_mime="image/png")
    if len(header) >= 12 and header[:4] == b"RIFF" and header[8:12] == b"WEBP":
        return MagicCheckResult(ok=True, detected_mime="image/webp")
    if len(header) >= 12 and header[:4] == b"RIFF" and header[8:12] == b"WAVE":
        return MagicCheckResult(ok=True, detected_mime="audio/wav")
    if header.startswith(b"ID3") or (header[0] == 0xFF and (header[1] & 0xE0) == 0xE0):
        return MagicCheckResult(ok=True, detected_mime="audio/mpeg")
    if header.startswith(b"\x1a\x45\xdf\xa3"):
        return MagicCheckResult(ok=True, detected_mime="video/webm")
    if len(header) >= 12 and header[4:8] == b"ftyp":
        brand = header[8:12]
        if brand == b"qt  ":
            return MagicCheckResult(ok=True, detected_mime="video/quicktime")
        if brand in (b"M4A ", b"M4B "):
            return MagicCheckResult(ok=True, detected_mime="audio/mp4")
        return MagicCheckResult(ok=True, detected_mime="video/mp4")

    return MagicCheckResult(ok=False, detected_mime=None, reason="unrecognized_magic_bytes")


def verify_magic_bytes_match(header: bytes, declared_mime: str) -> MagicCheckResult:
    """Confirm real magic bytes match declared MIME category."""
    sniffed = sniff_magic_mime(header)
    if not sniffed.ok or sniffed.detected_mime is None:
        return sniffed
    declared = declared_mime.strip().lower()
    if declared in ALLOWED_VIDEO_MIMES and sniffed.detected_mime in ALLOWED_VIDEO_MIMES:
        return sniffed
    if declared == sniffed.detected_mime:
        return sniffed
    return MagicCheckResult(ok=False, detected_mime=sniffed.detected_mime, reason="mime_mismatch")
