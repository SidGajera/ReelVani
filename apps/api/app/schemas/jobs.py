"""Schemas for Step 6 render jobs, SSE progress events, and cancellation."""
from __future__ import annotations

import uuid
from datetime import datetime
from typing import Any, Literal

from pydantic import BaseModel, ConfigDict, Field

JobState = Literal["queued", "running", "partial", "done", "failed", "cancelled"]
QueueName = Literal["media", "asr", "render"]


class JobCreateBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    project_id: uuid.UUID
    idempotency_key: str = Field(..., min_length=8, max_length=128)
    queue: QueueName = "render"
    options_json: dict[str, Any] = Field(default_factory=dict)


class JobOutputItem(BaseModel):
    id: uuid.UUID
    kind: str
    variant: str | None = None
    state: JobState
    asset_id: uuid.UUID | None = None
    error_code: str | None = None
    progress_pct: int = 0


class JobResponse(BaseModel):
    id: uuid.UUID
    business_id: uuid.UUID
    project_id: uuid.UUID
    state: JobState
    progress_pct: int
    stage: str | None = None
    attempt: int
    error_code: str | None = None
    friendly_message: str | None = None
    queue_position: int | None = None
    outputs: list[JobOutputItem] = Field(default_factory=list)
    started_at: datetime | None = None
    finished_at: datetime | None = None
    created_at: datetime | None = None


class DownloadAllResponse(BaseModel):
    job_id: uuid.UUID
    status: Literal["queued"] = "queued"
    output_count: int
    message: str = "Preparing your ZIP download. Your files stay private."


class JobCancelResponse(BaseModel):
    id: uuid.UUID
    state: JobState
    cancel_requested: bool = True
    kept_existing_outputs: bool = True
