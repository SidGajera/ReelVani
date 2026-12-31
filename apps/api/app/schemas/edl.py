"""Versioned non-destructive EDL JSON schema and Step 7 editor/analysis API schemas.

Exported to packages/shared-contracts/edl.schema.json and OpenAPI.
"""
from __future__ import annotations

import uuid
from typing import Any, Literal

from pydantic import BaseModel, ConfigDict, Field, model_validator

LanguageCode = Literal["gu", "hi", "mr", "en"]
CaptionStylePreset = Literal["clean_bottom", "warm_pill", "crisp_card", "kesar"]
EqPreset = Literal["natural", "voice_clarity", "warm"]
LogoPosition = Literal["top_left", "top_right", "bottom_left", "bottom_right", "none"]
AspectRatio = Literal["9:16", "1:1"]
SuggestionKind = Literal["dead_air", "jump_cut", "punch_in", "hook_fix", "typed_instruction"]


class CropKeyframe(BaseModel):
    model_config = ConfigDict(extra="forbid")

    at_ms: int = Field(..., ge=0, le=180_000)
    scale: float = Field(default=1.0, ge=1.0, le=2.0)
    x: float = Field(default=0.5, ge=0.0, le=1.0)
    y: float = Field(default=0.5, ge=0.0, le=1.0)


class VideoClipItem(BaseModel):
    model_config = ConfigDict(extra="forbid")

    id: str = Field(..., min_length=1, max_length=64)
    source_asset_id: uuid.UUID
    in_ms: int = Field(..., ge=0, le=180_000)
    out_ms: int = Field(..., ge=1, le=180_000)
    speed: float = Field(default=1.0, ge=0.25, le=4.0)
    crop_keyframes: list[CropKeyframe] = Field(default_factory=list, max_length=40)
    source_origin: Literal["recorded", "imported", "ai_generated"] = "recorded"
    ai_generated: bool = False

    @model_validator(mode="after")
    def _check_range(self) -> VideoClipItem:
        if self.out_ms <= self.in_ms:
            raise ValueError("out_ms must be greater than in_ms")
        return self


class CaptionWord(BaseModel):
    model_config = ConfigDict(extra="forbid")

    text: str = Field(..., min_length=1, max_length=80)
    start_ms: int = Field(..., ge=0, le=180_000)
    end_ms: int = Field(..., ge=1, le=180_000)


class CaptionTrack(BaseModel):
    model_config = ConfigDict(extra="forbid")

    language: LanguageCode = "gu"
    style_preset: CaptionStylePreset = "clean_bottom"
    highlight_hex: str = Field(default="#059669", pattern=r"^#[0-9a-fA-F]{6}$")
    words: list[CaptionWord] = Field(default_factory=list, max_length=2000)


class AudioTrack(BaseModel):
    model_config = ConfigDict(extra="forbid")

    voiceover_asset_id: uuid.UUID | None = None
    voiceover_source: Literal["none", "recorded", "tts"] = "none"
    tts_user_confirmed: bool = False
    voice_clone_detected: bool = False
    music_asset_id: uuid.UUID | None = None
    ducking_enabled: bool = True
    ducking_db: float = Field(default=-12.0, ge=-30.0, le=0.0)
    eq_preset: EqPreset = "voice_clarity"


class TailoredForMark(BaseModel):
    model_config = ConfigDict(extra="forbid")

    enabled: bool = True
    text: str = Field(default="Tailored for Your Studio", max_length=120)
    # Hard schema guarantee: NEVER rendered into exported MP4s.
    preview_only: Literal[True] = True


class OverlayTrack(BaseModel):
    model_config = ConfigDict(extra="forbid")

    logo_asset_id: uuid.UUID | None = None
    logo_position: LogoPosition = "top_right"
    tailored_for_mark: TailoredForMark = Field(default_factory=TailoredForMark)


class OutputSettings(BaseModel):
    model_config = ConfigDict(extra="forbid")

    aspect_ratio: AspectRatio = "9:16"
    width: int = Field(default=1080, ge=360, le=1080)
    height: int = Field(default=1920, ge=360, le=1920)
    fps: Literal[24, 30, 60] = 30
    watermark_free: bool = False


class EdlDocument(BaseModel):
    model_config = ConfigDict(extra="forbid")

    schema_version: Literal["1.0"] = "1.0"
    video_clips: list[VideoClipItem] = Field(default_factory=list, max_length=50)
    captions: CaptionTrack = Field(default_factory=CaptionTrack)
    audio: AudioTrack = Field(default_factory=AudioTrack)
    overlays: OverlayTrack = Field(default_factory=OverlayTrack)
    output: OutputSettings = Field(default_factory=OutputSettings)


class EdlStateResponse(BaseModel):
    project_id: uuid.UUID
    edl_version: int
    edl: EdlDocument


class ProjectCreateBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    title: str = Field(..., min_length=1, max_length=120)
    edl: EdlDocument = Field(default_factory=EdlDocument)


class ProjectResponse(BaseModel):
    project_id: uuid.UUID
    business_id: uuid.UUID
    title: str
    status: str
    edl_version: int
    edl: EdlDocument


class ProjectListItem(BaseModel):
    project_id: uuid.UUID
    title: str
    status: str
    edl_version: int
    updated_at: str


class ProjectListResponse(BaseModel):
    items: list[ProjectListItem] = Field(default_factory=list)


class EdlUpdateBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    expected_edl_version: int = Field(..., ge=1)
    edl: EdlDocument


class AnalyzeRequestBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    language: LanguageCode = "gu"
    include_hook_check: bool = True


class AnalyzeResponse(BaseModel):
    project_id: uuid.UUID
    job_id: uuid.UUID
    status: Literal["queued"] = "queued"


class SuggestionItem(BaseModel):
    id: str
    kind: SuggestionKind
    title: str
    description: str
    score: int | None = Field(default=None, ge=0, le=100)
    payload: dict[str, Any] = Field(default_factory=dict)
    applied: bool = False


class SuggestionsResponse(BaseModel):
    project_id: uuid.UUID
    hook_score: int | None = None
    hook_fix: str | None = None
    items: list[SuggestionItem] = Field(default_factory=list)


class TypedInstructionBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    instruction: str = Field(..., min_length=2, max_length=500)


class InstructionPreviewResponse(BaseModel):
    suggestion: SuggestionItem
    degraded: bool = False
    degraded_reason: str | None = None
    requires_approval: Literal[True] = True
