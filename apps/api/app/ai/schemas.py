"""Pydantic input/output schemas for all 8 AI Gateway tasks (capabilities, not providers)."""
from __future__ import annotations

from typing import Generic, Literal, TypeVar

from pydantic import BaseModel, ConfigDict, Field

AiTaskName = Literal[
    "transcribe",
    "clean_captions",
    "translate",
    "hook_suggest",
    "claim_check",
    "edit_instruction_to_ops",
    "caption_style_suggest",
    "tts",
]
LanguageCode = Literal["gu", "hi", "mr", "en"]

OutputT = TypeVar("OutputT", bound=BaseModel)


class BusinessAiContext(BaseModel):
    business_id: str
    description: str = Field(default="", max_length=500)
    category: str = Field(default="", max_length=60)
    language: LanguageCode = "gu"
    tone: str = Field(default="warm", max_length=40)
    locked_rules: list[str] = Field(default_factory=list)
    ai_assist_enabled: bool = True

    def prompt_header(self) -> str:
        rules = "; ".join(self.locked_rules) if self.locked_rules else "Never blame customers"
        return (
            f"Shop context: category={self.category or 'local shop'}, "
            f"language={self.language}, tone={self.tone}, "
            f"description={self.description[:300]}, "
            f"locked_rules=[{rules}]."
        )


# 1. transcribe (self-hosted faster-whisper ONLY; never sent to external LLMs)
class TranscribeInput(BaseModel):
    audio_local_path: str
    language: LanguageCode = "gu"


class TranscriptSegment(BaseModel):
    start_ms: int = Field(..., ge=0)
    end_ms: int = Field(..., ge=0)
    text: str


class TranscribeOutput(BaseModel):
    language: LanguageCode
    text: str
    segments: list[TranscriptSegment] = Field(default_factory=list)


# 2. clean_captions
class CleanCaptionsInput(BaseModel):
    transcript_text: str = Field(..., min_length=1, max_length=12000)
    language: LanguageCode = "gu"


class CleanCaptionsOutput(BaseModel):
    cleaned_text: str = Field(..., min_length=1, max_length=12000)
    removed_fillers: int = Field(default=0, ge=0)


# 3. translate
class TranslateInput(BaseModel):
    text: str = Field(..., min_length=1, max_length=12000)
    source_language: LanguageCode
    target_language: LanguageCode


class TranslateOutput(BaseModel):
    translated_text: str = Field(..., min_length=1, max_length=12000)
    target_language: LanguageCode


# 4. hook_suggest
class HookSuggestInput(BaseModel):
    transcript_text: str = Field(..., min_length=1, max_length=8000)
    language: LanguageCode = "gu"
    count: int = Field(default=3, ge=1, le=5)


class HookSuggestOutput(BaseModel):
    hooks: list[str] = Field(..., min_length=1, max_length=5)


# 5. claim_check
class ClaimFinding(BaseModel):
    phrase: str
    severity: Literal["warn", "block"]
    reason: str
    suggestion: str


class ClaimCheckInput(BaseModel):
    transcript_text: str = Field(..., min_length=1, max_length=12000)
    language: LanguageCode = "gu"


class ClaimCheckOutput(BaseModel):
    result: Literal["clear", "warn", "block"]
    findings: list[ClaimFinding] = Field(default_factory=list)


# 6. edit_instruction_to_ops (strictly validated; never trust model output as raw EDL)
class EdlOperation(BaseModel):
    model_config = ConfigDict(extra="forbid")

    op: Literal["trim_start", "trim_end", "cut_range", "speed", "add_caption_style", "mute_range"]
    start_ms: int | None = Field(default=None, ge=0, le=180_000)
    end_ms: int | None = Field(default=None, ge=0, le=180_000)
    value: float | str | None = None


class EditInstructionInput(BaseModel):
    instruction: str = Field(..., min_length=1, max_length=500)
    clip_duration_ms: int = Field(..., ge=1000, le=180_000)


class EditInstructionOutput(BaseModel):
    operations: list[EdlOperation] = Field(default_factory=list, max_length=20)
    summary: str = Field(..., max_length=240)


# 7. caption_style_suggest
class CaptionStyleSuggestInput(BaseModel):
    transcript_text: str = Field(..., min_length=1, max_length=4000)
    language: LanguageCode = "gu"


class CaptionStyleSuggestOutput(BaseModel):
    preset: Literal["clean_bottom", "warm_pill", "crisp_card"]
    highlight_hex: str = Field(..., pattern=r"^#[0-9a-fA-F]{6}$")
    max_words_per_line: int = Field(default=4, ge=2, le=8)


# 8. tts (Zero-AI Face Lock: NO voice cloning or face generation allowed)
class TtsInput(BaseModel):
    text: str = Field(..., min_length=1, max_length=2000)
    language: LanguageCode = "gu"
    voice_clone_requested: bool = False


class TtsOutput(BaseModel):
    audio_storage_key: str
    duration_ms: int = Field(..., ge=0)


class GatewayResult(BaseModel, Generic[OutputT]):
    task: AiTaskName
    output: OutputT
    provider: str
    prompt_version: int
    cache_hit: bool = False
    degraded: bool = False
    degraded_reason: str | None = None
    tokens_in: int = 0
    tokens_out: int = 0
    cost_micro: int = 0
    latency_ms: int = 0
