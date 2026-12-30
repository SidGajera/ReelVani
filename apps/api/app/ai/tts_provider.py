"""TTS narration adapter behind TtsProvider (Zero-AI Face Lock enforced)."""
from __future__ import annotations

from dataclasses import dataclass

from app.ai.redaction import assert_zero_ai_face_lock
from app.ai.schemas import LanguageCode, TtsOutput
from app.core.config import Settings, get_settings
from app.core.errors import AppError
from app.core.http_client import create_async_http_client


@dataclass(frozen=True)
class TtsNarrationResponse:
    label: str
    audio_storage_key: str
    duration_ms: int
    provider: str


class OpenAiTtsProvider:
    """Standard licensed narration voice only (no voice cloning)."""

    name = "openai"

    def __init__(self, settings: Settings | None = None) -> None:
        self._s = settings or get_settings()

    async def synthesize(self, *, text: str, language: str) -> TtsOutput:
        _ = language
        if not self._s.openai_api_key:
            raise RuntimeError("OPENAI_API_KEY is not configured for TTS")
        url = f"{self._s.openai_api_base_url.rstrip('/')}/audio/speech"
        headers = {
            "Authorization": f"Bearer {self._s.openai_api_key}",
            "Content-Type": "application/json",
        }
        payload = {"model": "gpt-4o-mini-tts", "voice": "alloy", "input": text}
        async with create_async_http_client(self._s.tts_timeout_seconds) as client:
            resp = await client.post(url, json=payload, headers=headers)
            resp.raise_for_status()
        est_ms = max(1000, len(text.split()) * 350)
        return TtsOutput(audio_storage_key="tts/narration.mp3", duration_ms=est_ms)


async def generate_narration_tts(
    *,
    text: str,
    language: LanguageCode,
    user_confirmed_narration: bool,
    voice_clone_requested: bool,
    provider: OpenAiTtsProvider | None = None,
    settings: Settings | None = None,
) -> TtsNarrationResponse:
    """Enforce Zero-AI Face Lock before invoking any TTS provider."""
    assert_zero_ai_face_lock(voice_clone_requested=voice_clone_requested)
    if not user_confirmed_narration:
        raise AppError(
            422,
            "tts_opt_in_required",
            "Select AI narration explicitly to generate a voiceover.",
        )
    s = settings or get_settings()
    if provider is None:
        if s.tts_provider != "openai":
            raise AppError(
                503,
                "tts_not_configured",
                "Text to speech is not enabled on this server. Record your own voiceover instead.",
            )
        provider = OpenAiTtsProvider(s)
    out = await provider.synthesize(text=text, language=language)
    return TtsNarrationResponse(
        label="AI narration (never clones any voice)",
        audio_storage_key=out.audio_storage_key,
        duration_ms=out.duration_ms,
        provider=provider.name,
    )
