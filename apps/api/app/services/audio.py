"""Step 8 captions, SRT export, Noto burn-in font mapping, and music policy helpers."""
from __future__ import annotations

from dataclasses import dataclass
from typing import Any

from app.core.errors import AppError
from app.schemas.edl import CaptionWord


@dataclass(frozen=True)
class CaptionStyleSpec:
    id: str
    label: str
    accent_hex: str
    bg_hex: str
    text_hex: str


CAPTION_STYLE_SPECS: dict[str, CaptionStyleSpec] = {
    "clean_bottom": CaptionStyleSpec("clean_bottom", "Clean bottom", "#059669", "#0B0F19", "#FFFFFF"),
    "warm_pill": CaptionStyleSpec("warm_pill", "Warm pill", "#F97316", "#FFFFFF", "#111827"),
    "crisp_card": CaptionStyleSpec("crisp_card", "Crisp card", "#6D28D9", "#FFFFFF", "#111827"),
    "kesar": CaptionStyleSpec("kesar", "Kesar gold", "#F59E0B", "#111827", "#FEF3C7"),
}


def font_family_for_burn_in(language: str) -> str:
    """Return Noto burn-in font family for regional scripts (AGENTS.md Design rules)."""
    if language == "gu":
        return "Noto Sans Gujarati"
    if language in ("hi", "mr"):
        return "Noto Sans Devanagari"
    return "Plus Jakarta Sans"


def validate_caption_words(words: list[CaptionWord]) -> None:
    """Verify caption word timings are ordered, non-negative, and non-overlapping."""
    prev_end = 0
    for idx, word in enumerate(words):
        if word.end_ms <= word.start_ms:
            raise AppError(
                422,
                "invalid_caption_timing",
                f"Caption word {idx + 1} end time must be after start time.",
            )
        if word.start_ms < prev_end:
            raise AppError(
                422,
                "overlapping_caption_timing",
                f"Caption word {idx + 1} overlaps the previous word.",
            )
        prev_end = word.end_ms


def format_srt_timestamp(ms: int) -> str:
    safe_ms = max(0, int(ms))
    hours, rem = divmod(safe_ms, 3_600_000)
    minutes, rem = divmod(rem, 60_000)
    seconds, millis = divmod(rem, 1000)
    return f"{hours:02d}:{minutes:02d}:{seconds:02d},{millis:03d}"


def export_captions_to_srt(words: list[CaptionWord], *, max_words_per_cue: int = 5) -> str:
    """Convert timed caption words into valid UTF-8 SubRip (.srt) text."""
    if not words:
        return ""
    validate_caption_words(words)
    size = max(1, min(max_words_per_cue, 12))
    blocks: list[str] = []
    cue_index = 1
    for i in range(0, len(words), size):
        chunk = words[i : i + size]
        start_ts = format_srt_timestamp(chunk[0].start_ms)
        end_ts = format_srt_timestamp(chunk[-1].end_ms)
        line = " ".join(w.text.strip() for w in chunk if w.text.strip())
        if not line:
            continue
        blocks.append(f"{cue_index}\n{start_ts} --> {end_ts}\n{line}")
        cue_index += 1
    return "\n\n".join(blocks) + ("\n" if blocks else "")


def check_music_upload_policy(licence_id: str | None) -> dict[str, Any]:
    """Warn via Policy Shield whenever an uploaded music track has no verified licence_id."""
    clean = (licence_id or "").strip()
    if not clean:
        return {
            "result": "warn",
            "allowed": False,
            "code": "unlicensed_music_warning",
            "message": (
                "This music has no verified licence ID. "
                "Pick a track from the licensed library to avoid takedowns or muted reels."
            ),
        }
    return {
        "result": "clear",
        "allowed": True,
        "code": "licensed",
        "message": "Music track carries a licence ID.",
    }
