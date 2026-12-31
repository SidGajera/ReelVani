"""Analyze task: real dead-air cuts, jump cuts, punch-in cues, and first-3s hook check.

Builds on `worker.tasks.analyze_engine` and `worker.tasks.transcribe` (arg-list FFmpeg only).
"""
from __future__ import annotations

import shutil
import tempfile
from dataclasses import asdict
from pathlib import Path
from typing import Any, Protocol

from worker.job import JobEnvelope, JobOutcome, JobState
from worker.tasks.analyze_engine import (
    TimeRange,
    score_first_3s_hook,
    suggest_dead_air_cuts,
    suggest_jump_cuts_from_words,
    suggest_punch_ins_from_peaks,
)
from worker.tasks.transcribe import transcribe_media_file

TASK_NAME = "analyze"


class AnalysisStorage(Protocol):
    async def download_to_path(self, storage_key: str, dest: Path) -> None: ...


def _emphasis_peaks_from_speech(speech_ranges: list[TimeRange], duration_ms: int) -> list[int]:
    """Derive emphasis punch-in timestamps from active audio segments (real FFmpeg timing)."""
    peaks: list[int] = []
    for rng in speech_ranges:
        seg_len = rng.end_ms - rng.start_ms
        if seg_len >= 1200:
            peak = rng.start_ms + min(seg_len // 3, 1500)
            if 200 < peak < duration_ms - 400:
                peaks.append(peak)
    return peaks[:3]


async def analyze_media_file(
    input_path: Path,
    *,
    language: str = "en",
    include_hook_check: bool = True,
    transcript: dict[str, Any] | None = None,
) -> dict[str, Any]:
    """Run real FFmpeg analysis to produce actionable non-destructive EDL suggestions."""
    tx = transcript if transcript is not None else await transcribe_media_file(input_path, language=language)
    duration_ms = int(tx.get("duration_ms") or 0)
    raw_silences = tx.get("silence_ranges") or []
    raw_speech = tx.get("speech_ranges") or []
    silence_ranges = [
        TimeRange(start_ms=int(r["start_ms"]), end_ms=int(r["end_ms"]))
        for r in raw_silences
        if isinstance(r, dict) and "start_ms" in r and "end_ms" in r
    ]
    speech_ranges = [
        TimeRange(start_ms=int(r["start_ms"]), end_ms=int(r["end_ms"]))
        for r in raw_speech
        if isinstance(r, dict) and "start_ms" in r and "end_ms" in r
    ]
    raw_words = tx.get("words")
    words: list[Any] = raw_words if isinstance(raw_words, list) else []

    suggestions = suggest_dead_air_cuts(silence_ranges)
    if words:
        suggestions.extend(suggest_jump_cuts_from_words(words))
    peaks = _emphasis_peaks_from_speech(speech_ranges, duration_ms)
    suggestions.extend(suggest_punch_ins_from_peaks(peaks, duration_ms))

    hook_score: int | None = None
    hook_fix: str | None = None
    if include_hook_check:
        opening_words = [
            str(w.get("text", "")).strip()
            for w in words
            if isinstance(w, dict) and int(str(w.get("start_ms", 0))) <= 3000
        ]
        hook_item = score_first_3s_hook(" ".join(w for w in opening_words if w))
        hook_score = hook_item.score
        hook_fix = hook_item.description
        suggestions.append(hook_item)

    return {
        "engine": tx.get("engine", "ffmpeg_vad_fallback"),
        "language": tx.get("language", language),
        "duration_ms": duration_ms,
        "has_audio": bool(tx.get("has_audio", False)),
        "hook_score": hook_score,
        "hook_fix": hook_fix,
        "suggestions": [asdict(s) for s in suggestions],
        "transcript": tx,
    }


async def handle(
    envelope: JobEnvelope,
    *,
    storage: AnalysisStorage | None = None,
    scratch_root: Path | None = None,
) -> JobOutcome:
    """Analyze a media clip from local input_path or object storage_key."""
    params = envelope.params
    raw_input = str(params.get("input_path") or "").strip()
    storage_key = str(params.get("storage_key") or "").strip()
    language = str(params.get("language") or "en").strip().lower()
    include_hook_check = bool(params.get("include_hook_check", True))
    precomputed_tx = params.get("transcript") if isinstance(params.get("transcript"), dict) else None

    if not raw_input and not storage_key and precomputed_tx is None:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="missing_analyze_input",
            error_message="Provide storage_key, input_path, or transcript for analysis.",
        )

    base_dir = scratch_root or Path(tempfile.gettempdir())
    scratch_dir = base_dir / f"reelvani-analyze-{envelope.job_id}"
    scratch_dir.mkdir(parents=True, exist_ok=True)
    try:
        if raw_input:
            src_path = Path(raw_input)
        elif precomputed_tx is not None:
            src_path = Path(".")
        else:
            if storage is None:
                return JobOutcome(
                    state=JobState.FAILED,
                    error_code="storage_not_configured",
                    error_message="Storage adapter is required when using storage_key.",
                )
            src_path = scratch_dir / f"source{Path(storage_key).suffix or '.mp4'}"
            await storage.download_to_path(storage_key, src_path)

        result = await analyze_media_file(
            src_path,
            language=language,
            include_hook_check=include_hook_check,
            transcript=precomputed_tx,
        )
        return JobOutcome(state=JobState.DONE, outputs=result)
    except FileNotFoundError:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="source_not_found",
            error_message="Source media file could not be found for analysis.",
        )
    except Exception as exc:  # noqa: BLE001
        return JobOutcome(
            state=JobState.FAILED,
            error_code="analyze_failed",
            error_message=str(exc) or "Analysis failed.",
        )
    finally:
        shutil.rmtree(scratch_dir, ignore_errors=True)
