"""Transcribe task: faster-whisper when installed, real FFmpeg VAD/silence fallback otherwise.

Never fabricates spoken words when Whisper is unavailable, and never returns `not_implemented`.
All FFmpeg/ffprobe calls use argument lists ONLY (never shell=True).
"""
from __future__ import annotations

import asyncio
import json
import shutil
import tempfile
from pathlib import Path
from typing import Any, Protocol

from worker.job import JobEnvelope, JobOutcome, JobState
from worker.tasks.analyze_engine import (
    TimeRange,
    build_silencedetect_args,
    parse_silencedetect_stderr,
)
from worker.tasks.verify_and_process import build_ffprobe_args

TASK_NAME = "transcribe"


class MediaStorage(Protocol):
    async def download_to_path(self, storage_key: str, dest: Path) -> None: ...
    async def upload_from_path(self, src: Path, storage_key: str, content_type: str) -> int: ...


async def probe_audio_duration(input_path: Path) -> tuple[int, bool]:
    """Return (duration_ms, has_audio) via ffprobe arg list."""
    ffprobe_bin = shutil.which("ffprobe")
    if ffprobe_bin is None:
        raise RuntimeError("ffprobe_missing")
    args = build_ffprobe_args(str(input_path))
    args[0] = ffprobe_bin
    proc = await asyncio.create_subprocess_exec(
        *args,
        stdout=asyncio.subprocess.PIPE,
        stderr=asyncio.subprocess.PIPE,
    )
    stdout_b, _stderr_b = await asyncio.wait_for(proc.communicate(), timeout=20.0)
    if proc.returncode != 0:
        raise RuntimeError("ffprobe_failed")
    data = json.loads(stdout_b.decode("utf-8", errors="ignore"))
    streams = data.get("streams", []) if isinstance(data, dict) else []
    has_audio = any(isinstance(s, dict) and s.get("codec_type") == "audio" for s in streams)
    fmt = data.get("format", {}) if isinstance(data, dict) else {}
    dur_ms = int(round(float(str(fmt.get("duration", 0.0))) * 1000)) if fmt.get("duration") else 0
    return max(0, dur_ms), has_audio


async def run_silencedetect(
    input_path: Path,
    *,
    noise_db: int = -32,
    min_duration_s: float = 0.45,
) -> list[TimeRange]:
    """Run real FFmpeg silencedetect filter and return detected silence ranges in ms."""
    ffmpeg_bin = shutil.which("ffmpeg")
    if ffmpeg_bin is None:
        raise RuntimeError("ffmpeg_missing")
    args = build_silencedetect_args(str(input_path), noise_db=noise_db, min_duration_s=min_duration_s)
    args[0] = ffmpeg_bin
    proc = await asyncio.create_subprocess_exec(
        *args,
        stdout=asyncio.subprocess.PIPE,
        stderr=asyncio.subprocess.PIPE,
    )
    try:
        _stdout_b, stderr_b = await asyncio.wait_for(proc.communicate(), timeout=60.0)
    except TimeoutError:
        proc.kill()
        await proc.wait()
        raise RuntimeError("silencedetect_timeout") from None
    stderr_text = stderr_b.decode("utf-8", errors="ignore")
    return parse_silencedetect_stderr(stderr_text)


def compute_speech_ranges(duration_ms: int, silence_ranges: list[TimeRange]) -> list[TimeRange]:
    """Invert silence ranges over [0, duration_ms] to obtain active speech/sound windows."""
    if duration_ms <= 0:
        return []
    ordered = sorted(silence_ranges, key=lambda r: r.start_ms)
    cursor = 0
    active: list[TimeRange] = []
    for rng in ordered:
        s = max(0, min(duration_ms, rng.start_ms))
        e = max(s, min(duration_ms, rng.end_ms))
        if s > cursor:
            active.append(TimeRange(start_ms=cursor, end_ms=s))
        cursor = max(cursor, e)
    if cursor < duration_ms:
        active.append(TimeRange(start_ms=cursor, end_ms=duration_ms))
    return active


def _try_faster_whisper(input_path: Path, language: str, model_size: str) -> dict[str, Any] | None:
    """Use faster-whisper when installed; return None cleanly if package is unavailable."""
    try:
        from faster_whisper import WhisperModel  # type: ignore[import-not-found]
    except ImportError:
        return None
    model = WhisperModel(model_size, device="cpu", compute_type="int8")
    segments_iter, info = model.transcribe(
        str(input_path),
        language=language if language in ("gu", "hi", "mr", "en") else None,
        word_timestamps=True,
    )
    segments: list[dict[str, Any]] = []
    words: list[dict[str, Any]] = []
    text_parts: list[str] = []
    for seg in segments_iter:
        seg_text = str(seg.text).strip()
        text_parts.append(seg_text)
        segments.append(
            {
                "start_ms": int(round(float(seg.start) * 1000)),
                "end_ms": int(round(float(seg.end) * 1000)),
                "text": seg_text,
            }
        )
        for w in getattr(seg, "words", None) or []:
            words.append(
                {
                    "text": str(w.word).strip(),
                    "start_ms": int(round(float(w.start) * 1000)),
                    "end_ms": int(round(float(w.end) * 1000)),
                }
            )
    return {
        "engine": "faster_whisper",
        "language": str(getattr(info, "language", language) or language),
        "text": " ".join(p for p in text_parts if p),
        "segments": segments,
        "words": words,
    }


async def transcribe_media_file(
    input_path: Path,
    *,
    language: str = "en",
    model_size: str = "base",
) -> dict[str, Any]:
    """Run real transcription (faster-whisper if installed) plus FFmpeg VAD silence timing."""
    if not input_path.exists():
        raise FileNotFoundError(f"Input file missing: {input_path}")
    duration_ms, has_audio = await probe_audio_duration(input_path)
    silence_ranges = await run_silencedetect(input_path) if has_audio else []
    speech_ranges = compute_speech_ranges(duration_ms, silence_ranges) if has_audio else []

    whisper_res: dict[str, Any] | None = None
    if has_audio:
        whisper_res = await asyncio.to_thread(_try_faster_whisper, input_path, language, model_size)

    if whisper_res is not None:
        return {
            **whisper_res,
            "has_audio": has_audio,
            "duration_ms": duration_ms,
            "silence_ranges": [{"start_ms": r.start_ms, "end_ms": r.end_ms} for r in silence_ranges],
            "speech_ranges": [{"start_ms": r.start_ms, "end_ms": r.end_ms} for r in speech_ranges],
        }

    return {
        "engine": "ffmpeg_vad_fallback",
        "language": language,
        "has_audio": has_audio,
        "duration_ms": duration_ms,
        "text": "",
        "segments": [],
        "words": [],
        "silence_ranges": [{"start_ms": r.start_ms, "end_ms": r.end_ms} for r in silence_ranges],
        "speech_ranges": [{"start_ms": r.start_ms, "end_ms": r.end_ms} for r in speech_ranges],
    }


async def handle(
    envelope: JobEnvelope,
    *,
    storage: MediaStorage | None = None,
    scratch_root: Path | None = None,
) -> JobOutcome:
    """Transcribe a media clip from local input_path or object storage_key."""
    params = envelope.params
    raw_input = str(params.get("input_path") or "").strip()
    storage_key = str(params.get("storage_key") or "").strip()
    language = str(params.get("language") or "en").strip().lower()
    model_size = str(params.get("whisper_model") or "base").strip()
    target_id = str(params.get("project_id") or params.get("asset_id") or envelope.job_id).strip()

    if not raw_input and not storage_key:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="missing_transcribe_input",
            error_message="Provide storage_key or input_path for transcription.",
        )

    base_dir = scratch_root or Path(tempfile.gettempdir())
    scratch_dir = base_dir / f"reelvani-asr-{envelope.job_id}"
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

        transcript = await transcribe_media_file(src_path, language=language, model_size=model_size)
        if storage is not None and envelope.tenant_id and envelope.tenant_id != "-":
            out_file = scratch_dir / "transcript.json"
            out_file.write_text(json.dumps(transcript, ensure_ascii=False), encoding="utf-8")
            out_key = f"{envelope.tenant_id}/{target_id}/transcript.json"
            await storage.upload_from_path(out_file, out_key, "application/json; charset=utf-8")
            transcript["storage_key"] = out_key
        return JobOutcome(state=JobState.DONE, outputs=transcript)
    except FileNotFoundError:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="source_not_found",
            error_message="Source media file could not be found for transcription.",
        )
    except Exception as exc:  # noqa: BLE001
        return JobOutcome(
            state=JobState.FAILED,
            error_code="transcribe_failed",
            error_message=str(exc) or "Transcription failed.",
        )
    finally:
        shutil.rmtree(scratch_dir, ignore_errors=True)
