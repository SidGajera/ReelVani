"""Rule-based degraded fallbacks when AI is disabled, over budget, or providers fail."""
from __future__ import annotations

import re

from app.ai.schemas import (
    CaptionStyleSuggestOutput,
    ClaimCheckOutput,
    ClaimFinding,
    CleanCaptionsOutput,
    EditInstructionOutput,
    HookSuggestOutput,
    LanguageCode,
    TranslateOutput,
)

_RISKY_CLAIMS: tuple[tuple[str, str, str], ...] = (
    ("100% cure", "block", "Remove absolute medical cure claims."),
    ("cures cancer", "block", "Remove absolute medical cure claims."),
    ("cure cancer", "block", "Remove absolute medical cure claims."),
    ("guaranteed cure", "block", "Avoid guaranteed health outcome claims."),
    ("100% guaranteed", "warn", "Soften absolute guarantee wording."),
    ("zero side effects", "warn", "Clarify individual results can vary."),
    ("last chance", "warn", "Avoid fake urgency phrasing."),
    ("hurry now", "warn", "Avoid fake urgency phrasing."),
    ("miracle", "warn", "Use grounded product descriptions instead."),
    ("best in india", "warn", "Use verifiable local proof instead."),
    ("you forgot", "warn", "Avoid customer-blame wording."),
    ("your fault", "block", "Never blame customers."),
)

_FILLERS_RE = re.compile(r"\b(um+|uh+|er+|ah+|matlab|toh matlab)\b", re.IGNORECASE)


def fallback_clean_captions(text: str) -> CleanCaptionsOutput:
    cleaned = _FILLERS_RE.sub("", text)
    cleaned = re.sub(r"\s{2,}", " ", cleaned).strip()
    removed = max(0, len(text.split()) - len(cleaned.split()))
    return CleanCaptionsOutput(cleaned_text=cleaned or text.strip(), removed_fillers=removed)


def fallback_translate(text: str, target_language: LanguageCode) -> TranslateOutput:
    return TranslateOutput(translated_text=text.strip(), target_language=target_language)


def fallback_hook_suggest(text: str, count: int = 3) -> HookSuggestOutput:
    first_line = text.strip().split(".")[0][:80].strip() or "See what is fresh today"
    options = [
        f"Here is why customers love this: {first_line}",
        f"Quick look inside our shop: {first_line}",
        f"Before you buy, check this: {first_line}",
    ]
    return HookSuggestOutput(hooks=options[: max(1, min(count, 5))])


def fallback_claim_check(text: str) -> ClaimCheckOutput:
    lowered = text.lower()
    findings: list[ClaimFinding] = []
    worst: str = "clear"
    for phrase, severity, suggestion in _RISKY_CLAIMS:
        if phrase in lowered:
            findings.append(
                ClaimFinding(
                    phrase=phrase,
                    severity="block" if severity == "block" else "warn",
                    reason=f"Detected potentially risky phrase: {phrase}",
                    suggestion=suggestion,
                )
            )
            if severity == "block":
                worst = "block"
            elif worst == "clear":
                worst = "warn"
    return ClaimCheckOutput(result=worst, findings=findings)  # type: ignore[arg-type]


def fallback_edit_ops() -> EditInstructionOutput:
    return EditInstructionOutput(
        operations=[],
        summary="No automatic edits applied. You can trim or adjust clips manually.",
    )


def fallback_caption_style() -> CaptionStyleSuggestOutput:
    return CaptionStyleSuggestOutput(
        preset="clean_bottom",
        highlight_hex="#059669",
        max_words_per_line=4,
    )
