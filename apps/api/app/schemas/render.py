"""Step 9 render generation and partial-retry (P1-21) API schemas."""
from __future__ import annotations

import uuid
from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field

from app.schemas.jobs import JobState

RenderOutputKind = Literal[
    "reel_mp4",
    "square_mp4",
    "cover_jpg",
    "captions_srt",
    "audio_mp3",
    "lang_variant",
    "hook_variant",
]


class GenerateOptions(BaseModel):
    """Export options requested by the user. reel_9_16 is always enabled."""

    model_config = ConfigDict(extra="forbid")

    reel_9_16: Literal[True] = True
    square_1_1: bool = False
    cover_with_logo: bool = False
    srt: bool = False
    mp3: bool = False
    hindi_version: bool = False
    english_version: bool = False
    hook_variants: bool = False  # Generates 3 hook variants when true.


class GenerateRequestBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    idempotency_key: str = Field(..., min_length=8, max_length=128)
    options: GenerateOptions = Field(default_factory=GenerateOptions)


class RenderOutputResponse(BaseModel):
    id: uuid.UUID
    kind: RenderOutputKind
    variant: str | None = None
    state: JobState
    asset_id: uuid.UUID | None = None
    error_code: str | None = None


class GenerateResponse(BaseModel):
    job_id: uuid.UUID
    business_id: uuid.UUID
    project_id: uuid.UUID
    state: JobState
    progress_pct: int
    stage: str | None = None
    watermark_free: bool
    plan_code: str
    queue_position: int | None = None
    queue_message: str | None = None
    outputs: list[RenderOutputResponse]
    reassurance: str = "Nothing posts without your approval. Easy undo anytime."
    created_at: datetime


class RetryFailedResponse(BaseModel):
    job_id: uuid.UUID
    state: JobState
    retried_output_ids: list[uuid.UUID]
    kept_done_count: int
