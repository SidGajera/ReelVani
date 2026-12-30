"""Step 8 tests: caption timing, SRT export, Kesar style, Noto fonts, TTS Face Lock, music policy."""
from __future__ import annotations

import pytest

from app.ai.schemas import TtsOutput
from app.ai.tts_provider import generate_narration_tts
from app.core.errors import AppError
from app.schemas.edl import CaptionWord, EdlDocument
from app.services.audio import (
    CAPTION_STYLE_SPECS,
    check_music_upload_policy,
    export_captions_to_srt,
    font_family_for_burn_in,
    validate_caption_words,
)


def test_caption_styles_fonts_and_srt_export_unicode() -> None:
    assert "kesar" in CAPTION_STYLE_SPECS
    assert CAPTION_STYLE_SPECS["kesar"].accent_hex == "#F59E0B"
    assert font_family_for_burn_in("gu") == "Noto Sans Gujarati"
    assert font_family_for_burn_in("hi") == "Noto Sans Devanagari"
    assert font_family_for_burn_in("mr") == "Noto Sans Devanagari"

    edl = EdlDocument()
    edl.captions.style_preset = "kesar"
    assert edl.captions.style_preset == "kesar"

    words = [
        CaptionWord(text="તાજું", start_ms=0, end_ms=500),
        CaptionWord(text="પીસેલું", start_ms=550, end_ms=1100),
        CaptionWord(text="લોટ", start_ms=1150, end_ms=1600),
    ]
    srt = export_captions_to_srt(words, max_words_per_cue=2)
    assert "00:00:00,000 --> 00:00:01,100" in srt
    assert "તાજું પીસેલું" in srt
    assert "00:00:01,150 --> 00:00:01,600" in srt
    assert "લોટ" in srt


def test_caption_timing_rejects_inverted_and_overlapping_words() -> None:
    with pytest.raises(AppError) as inv:
        validate_caption_words([CaptionWord(text="bad", start_ms=900, end_ms=500)])
    assert inv.value.code == "invalid_caption_timing"

    with pytest.raises(AppError) as ov:
        validate_caption_words([
            CaptionWord(text="one", start_ms=0, end_ms=700),
            CaptionWord(text="two", start_ms=600, end_ms=1200),
        ])
    assert ov.value.code == "overlapping_caption_timing"


def test_music_policy_warns_without_licence_id() -> None:
    warn = check_music_upload_policy(None)
    assert warn["result"] == "warn" and warn["allowed"] is False
    ok = check_music_upload_policy("LIC-2026-0042")
    assert ok["result"] == "clear" and ok["allowed"] is True


@pytest.mark.asyncio
async def test_tts_enforces_zero_ai_face_lock_and_opt_in() -> None:
    class _FakeTts:
        name = "fake_tts"

        async def synthesize(self, *, text: str, language: str) -> TtsOutput:
            _ = (text, language)
            return TtsOutput(audio_storage_key="tts/out.mp3", duration_ms=2500)

    # Voice cloning unconditionally rejected
    with pytest.raises(ValueError, match="Zero-AI Face Lock"):
        await generate_narration_tts(
            text="Hello",
            language="en",
            user_confirmed_narration=True,
            voice_clone_requested=True,
            provider=_FakeTts(),  # type: ignore[arg-type]
        )

    # Implicit TTS without explicit opt-in rejected
    with pytest.raises(AppError) as opt_err:
        await generate_narration_tts(
            text="Hello",
            language="en",
            user_confirmed_narration=False,
            voice_clone_requested=False,
            provider=_FakeTts(),  # type: ignore[arg-type]
        )
    assert opt_err.value.code == "tts_opt_in_required"

    # Explicit narration opt-in succeeds with clear disclosure label
    ok = await generate_narration_tts(
        text="Fresh flour packed every morning.",
        language="en",
        user_confirmed_narration=True,
        voice_clone_requested=False,
        provider=_FakeTts(),  # type: ignore[arg-type]
    )
    assert "never clones" in ok.label.lower()
    assert ok.duration_ms == 2500
