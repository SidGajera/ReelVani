"""Optional ClamAV antivirus scan hook on uploaded files (TCP INSTREAM protocol).

When `CLAMAV_HOST` is empty/unset, skips cleanly without failing uploads.
"""
from __future__ import annotations

import asyncio
import logging
import os
import struct
from dataclasses import dataclass
from pathlib import Path

log = logging.getLogger("reelvani.worker.antivirus")

_CHUNK_SIZE = 64 * 1024


@dataclass(frozen=True)
class AntivirusResult:
    status: str  # "clean", "infected", "skipped", "error"
    signature: str | None = None
    skipped: bool = False


async def scan_file_clamav(
    path: Path,
    *,
    host: str | None = None,
    port: int | None = None,
    timeout_seconds: float = 20.0,
) -> AntivirusResult:
    """Stream file bytes to clamd via TCP INSTREAM when `CLAMAV_HOST` is configured."""
    target_host = (host if host is not None else os.environ.get("CLAMAV_HOST", "")).strip()
    if not target_host:
        return AntivirusResult(status="skipped", skipped=True)
    target_port = int(port if port is not None else os.environ.get("CLAMAV_PORT", "3310"))
    if not path.exists():
        return AntivirusResult(status="error", signature="missing_file")

    reader, writer = await asyncio.wait_for(
        asyncio.open_connection(target_host, target_port),
        timeout=timeout_seconds,
    )
    try:
        writer.write(b"zINSTREAM\0")
        with path.open("rb") as fh:
            while chunk := fh.read(_CHUNK_SIZE):
                writer.write(struct.pack("!I", len(chunk)))
                writer.write(chunk)
        writer.write(struct.pack("!I", 0))
        await asyncio.wait_for(writer.drain(), timeout=timeout_seconds)
        raw = await asyncio.wait_for(reader.read(1024), timeout=timeout_seconds)
    finally:
        writer.close()
        await writer.wait_closed()

    text = raw.decode("utf-8", errors="ignore").strip().rstrip("\0")
    if "FOUND" in text:
        sig = text.split(":", 1)[-1].replace("FOUND", "").strip() or "malware_detected"
        log.warning("clamav detected infected upload signature=%s", sig)
        return AntivirusResult(status="infected", signature=sig)
    if text.endswith("OK"):
        return AntivirusResult(status="clean")
    return AntivirusResult(status="error", signature=text or "unknown_clamav_response")
