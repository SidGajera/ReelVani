"""Provider adapters behind LLMProvider, AsrProvider, and TtsProvider interfaces.

API keys are read strictly from env (never DB, browser, or logs).
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import Protocol

from app.ai.redaction import assert_no_media_bytes_to_llm
from app.ai.schemas import TranscribeOutput, TtsOutput
from app.core.config import Settings, get_settings
from app.core.http_client import create_async_http_client


@dataclass(frozen=True)
class RawLlmResponse:
    text: str
    tokens_in: int = 0
    tokens_out: int = 0
    cost_micro: int = 0


class LLMProvider(Protocol):
    name: str

    async def complete_json(
        self,
        *,
        system_prompt: str,
        user_prompt: str,
        timeout_seconds: float,
    ) -> RawLlmResponse:
        """Return a JSON string response for the requested schema."""


class AsrProvider(Protocol):
    name: str

    async def transcribe(self, *, audio_local_path: str, language: str) -> TranscribeOutput:
        """Self-hosted transcription (faster-whisper)."""


class TtsProvider(Protocol):
    name: str

    async def synthesize(self, *, text: str, language: str) -> TtsOutput:
        """Standard licensed TTS only (Zero-AI Face Lock forbids voice cloning)."""


def mask_api_key(raw: str) -> tuple[bool, str | None]:
    """Return ONLY (key_set, last4) so admin UI never exposes full API keys."""
    cleaned = raw.strip()
    if not cleaned:
        return False, None
    return True, cleaned[-4:] if len(cleaned) >= 4 else "****"


class OpenAIAdapter:
    name = "openai"

    def __init__(self, settings: Settings | None = None) -> None:
        self._s = settings or get_settings()

    async def complete_json(
        self,
        *,
        system_prompt: str,
        user_prompt: str,
        timeout_seconds: float,
    ) -> RawLlmResponse:
        assert_no_media_bytes_to_llm(user_prompt)
        if not self._s.openai_api_key:
            raise RuntimeError("OPENAI_API_KEY is not configured")
        url = f"{self._s.openai_api_base_url.rstrip('/')}/chat/completions"
        headers = {"Authorization": f"Bearer {self._s.openai_api_key}", "Content-Type": "application/json"}
        body = {
            "model": "gpt-4o-mini",
            "response_format": {"type": "json_object"},
            "messages": [
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": user_prompt},
            ],
        }
        async with create_async_http_client(timeout_seconds) as client:
            resp = await client.post(url, json=body, headers=headers)
            resp.raise_for_status()
            data = resp.json()
        usage = data.get("usage", {})
        tokens_in = int(usage.get("prompt_tokens", 0))
        tokens_out = int(usage.get("completion_tokens", 0))
        cost_micro = int(tokens_in * 0.15 + tokens_out * 0.60)
        return RawLlmResponse(
            text=str(data["choices"][0]["message"]["content"]),
            tokens_in=tokens_in,
            tokens_out=tokens_out,
            cost_micro=cost_micro,
        )


class GeminiAdapter:
    name = "gemini"

    def __init__(self, settings: Settings | None = None) -> None:
        self._s = settings or get_settings()

    async def complete_json(
        self,
        *,
        system_prompt: str,
        user_prompt: str,
        timeout_seconds: float,
    ) -> RawLlmResponse:
        assert_no_media_bytes_to_llm(user_prompt)
        if not self._s.gemini_api_key:
            raise RuntimeError("GEMINI_API_KEY is not configured")
        url = f"{self._s.gemini_api_base_url.rstrip('/')}/models/gemini-2.0-flash:generateContent"
        headers = {"x-goog-api-key": self._s.gemini_api_key, "Content-Type": "application/json"}
        body = {
            "system_instruction": {"parts": [{"text": system_prompt}]},
            "contents": [{"parts": [{"text": user_prompt}]}],
            "generationConfig": {"responseMimeType": "application/json"},
        }
        async with create_async_http_client(timeout_seconds) as client:
            resp = await client.post(url, json=body, headers=headers)
            resp.raise_for_status()
            data = resp.json()
        meta = data.get("usageMetadata", {})
        tokens_in = int(meta.get("promptTokenCount", 0))
        tokens_out = int(meta.get("candidatesTokenCount", 0))
        cost_micro = int(tokens_in * 0.10 + tokens_out * 0.40)
        text = str(data["candidates"][0]["content"]["parts"][0]["text"])
        return RawLlmResponse(text=text, tokens_in=tokens_in, tokens_out=tokens_out, cost_micro=cost_micro)


class ClaudeAdapter:
    name = "claude"

    def __init__(self, settings: Settings | None = None) -> None:
        self._s = settings or get_settings()

    async def complete_json(
        self,
        *,
        system_prompt: str,
        user_prompt: str,
        timeout_seconds: float,
    ) -> RawLlmResponse:
        assert_no_media_bytes_to_llm(user_prompt)
        if not self._s.anthropic_api_key:
            raise RuntimeError("ANTHROPIC_API_KEY is not configured")
        url = f"{self._s.anthropic_api_base_url.rstrip('/')}/messages"
        headers = {
            "x-api-key": self._s.anthropic_api_key,
            "anthropic-version": "2023-06-01",
            "Content-Type": "application/json",
        }
        body = {
            "model": "claude-3-5-haiku-latest",
            "max_tokens": 1024,
            "system": system_prompt,
            "messages": [{"role": "user", "content": user_prompt}],
        }
        async with create_async_http_client(timeout_seconds) as client:
            resp = await client.post(url, json=body, headers=headers)
            resp.raise_for_status()
            data = resp.json()
        usage = data.get("usage", {})
        tokens_in = int(usage.get("input_tokens", 0))
        tokens_out = int(usage.get("output_tokens", 0))
        cost_micro = int(tokens_in * 0.80 + tokens_out * 4.00)
        text = str(data["content"][0]["text"])
        return RawLlmResponse(text=text, tokens_in=tokens_in, tokens_out=tokens_out, cost_micro=cost_micro)


class WhisperAsrAdapter:
    """Self-hosted faster-whisper adapter boundary (audio never goes to external LLMs)."""

    name = "whisper"

    async def transcribe(self, *, audio_local_path: str, language: str) -> TranscribeOutput:
        _ = (audio_local_path, language)
        raise RuntimeError("faster-whisper runtime runs inside apps/worker asr queue")


def build_default_llm_adapters(settings: Settings | None = None) -> dict[str, LLMProvider]:
    s = settings or get_settings()
    return {
        "openai": OpenAIAdapter(s),
        "gemini": GeminiAdapter(s),
        "claude": ClaudeAdapter(s),
    }
