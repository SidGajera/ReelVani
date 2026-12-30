"""Worker analysis engine (queue asr/media): silence, jump-cuts, punch-ins, hook check.

All FFmpeg calls use arg lists ONLY (never shell=True).
"""
from __future__ import annotations

import re
from dataclasses import dataclass

_SILENCE_START_RE = re.compile(r"silence_start:\s*([0-9.]+)")
_SILENCE_END_RE = re.compile(r"silence_end:\s*([0-9.]+)")


@dataclass(frozen=True)
class TimeRange:
    start_ms: int
    end_ms: int


@dataclass(frozen=True)
class EditSuggestion:
    id: str
    kind: str
    title: str
    description: str
    score: int | None = None
    start_ms: int | None = None
    end_ms: int | None = None


def build_silencedetect_args(input_path: str, *, noise_db: int = -32, min_duration_s: float = 0.45) -> list[str]:
    return [
        "ffmpeg",
        "-i", input_path,
        "-af", f"silencedetect=noise={noise_db}dB:d={min_duration_s}",
        "-f", "null",
        "-",
    ]


def parse_silencedetect_stderr(stderr_text: str) -> list[TimeRange]:
    """Parse ffmpeg silencedetect stderr lines into millisecond dead-air ranges."""
    ranges: list[TimeRange] = []
    pending_start: int | None = None
    for line in stderr_text.splitlines():
        s_match = _SILENCE_START_RE.search(line)
        if s_match:
            pending_start = int(float(s_match.group(1)) * 1000)
            continue
        e_match = _SILENCE_END_RE.search(line)
        if e_match and pending_start is not None:
            end_ms = int(float(e_match.group(1)) * 1000)
            if end_ms > pending_start:
                ranges.append(TimeRange(start_ms=pending_start, end_ms=end_ms))
            pending_start = None
    return ranges


def suggest_dead_air_cuts(silence_ranges: list[TimeRange], *, pad_ms: int = 80) -> list[EditSuggestion]:
    """Suggest cuts inside silence ranges while keeping gentle breathing padding."""
    out: list[EditSuggestion] = []
    for idx, rng in enumerate(silence_ranges):
        cut_start = rng.start_ms + pad_ms
        cut_end = rng.end_ms - pad_ms
        if cut_end - cut_start >= 250:
            out.append(
                EditSuggestion(
                    id=f"dead-air-{idx + 1}",
                    kind="dead_air",
                    title="Remove pause",
                    description=f"Trim quiet gap from {cut_start / 1000:.1f}s to {cut_end / 1000:.1f}s.",
                    start_ms=cut_start,
                    end_ms=cut_end,
                )
            )
    return out


def suggest_jump_cuts_from_words(words: list[dict[str, object]]) -> list[EditSuggestion]:
    """Suggest clean jump cuts at sentence boundaries ('.', '?', '!', '।')."""
    out: list[EditSuggestion] = []
    for idx, w in enumerate(words):
        text = str(w.get("text", "")).strip()
        if text.endswith((".", "?", "!", "।")):
            end_ms = int(str(w.get("end_ms", 0)))
            out.append(
                EditSuggestion(
                    id=f"jump-{idx + 1}",
                    kind="jump_cut",
                    title="Jump cut at sentence end",
                    description=f"Tighten pace after '{text}' at {end_ms / 1000:.1f}s.",
                    start_ms=end_ms,
                    end_ms=end_ms,
                )
            )
    return out


def suggest_punch_ins_from_peaks(peak_times_ms: list[int], clip_duration_ms: int) -> list[EditSuggestion]:
    """Suggest subtle 1.12x punch-in zooms on emphasis word loudness peaks."""
    out: list[EditSuggestion] = []
    for idx, at_ms in enumerate(peak_times_ms):
        if 0 < at_ms < clip_duration_ms:
            out.append(
                EditSuggestion(
                    id=f"punch-{idx + 1}",
                    kind="punch_in",
                    title="Punch-in on emphasis",
                    description=f"Subtle 1.12x zoom at {at_ms / 1000:.1f}s.",
                    start_ms=at_ms,
                    end_ms=min(clip_duration_ms, at_ms + 1800),
                )
            )
    return out


def score_first_3s_hook(opening_text: str) -> EditSuggestion:
    """Rule-based P1-16 hook score + plain-language fix for the first 3 seconds."""
    words = [w for w in opening_text.strip().split() if w]
    if len(words) >= 6:
        return EditSuggestion(
            id="hook-check",
            kind="hook_fix",
            title="Strong opening hook",
            description="Your first 3 seconds jump straight into value. Ready to keep.",
            score=84,
        )
    return EditSuggestion(
        id="hook-check",
        kind="hook_fix",
        title="Sharpen your first 3 seconds",
        description="Start immediately with what the customer gets or sees instead of a slow greeting.",
        score=52,
    )
