"""PII redaction and Zero-AI Face Lock guardrails for the AI Gateway."""
from __future__ import annotations

import re

_EMAIL_RE = re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}")
_PHONE_RE = re.compile(r"(?<!\w)(?:\+?\d[\d\s\-().]{7,18}\d)(?!\w)")


def redact_pii_text(text: str) -> str:
    """Strip phone numbers and email addresses before sending transcript text to any LLM."""
    cleaned = _EMAIL_RE.sub("[EMAIL]", text)
    return _PHONE_RE.sub("[PHONE]", cleaned)


def assert_no_media_bytes_to_llm(payload: object) -> None:
    """Guarantee video or audio binary payloads are never sent to LLM providers."""
    if isinstance(payload, (bytes, bytearray, memoryview)):
        raise ValueError("Sending video or audio bytes to LLM providers is forbidden")


def assert_zero_ai_face_lock(*, voice_clone_requested: bool = False, face_gen_requested: bool = False) -> None:
    """Enforce Zero-AI Face Lock: never generate faces or clone voices."""
    if voice_clone_requested or face_gen_requested:
        raise ValueError("Zero-AI Face Lock forbids face generation and voice cloning")
