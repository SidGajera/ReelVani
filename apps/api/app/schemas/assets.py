"""Schemas for Step 5 presigned multipart uploads, gallery list, and signed URLs."""
from __future__ import annotations

import uuid
from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field

AssetKind = Literal["source_video", "source_image", "logo", "audio", "thumbnail", "export"]
AssetStatus = Literal["uploading", "ready", "rejected"]


class UploadCreateBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    kind: AssetKind
    mime: str = Field(..., max_length=80)
    bytes: int = Field(..., ge=1, le=500 * 1024 * 1024)
    duration_ms: int | None = Field(default=None, ge=0)
    sha256: str | None = Field(default=None, min_length=64, max_length=64)
    part_size_bytes: int | None = Field(default=None, ge=5 * 1024 * 1024, le=100 * 1024 * 1024)


class PresignedPartSchema(BaseModel):
    part_number: int
    url: str


class UploadCreateResponse(BaseModel):
    asset_id: uuid.UUID
    storage_key: str
    upload_id: str
    part_size_bytes: int
    parts: list[PresignedPartSchema]
    expires_in_seconds: int


class CompletedPartInput(BaseModel):
    model_config = ConfigDict(extra="forbid")

    part_number: int = Field(..., ge=1, le=10000)
    etag: str = Field(..., min_length=1, max_length=128)


class UploadCompleteBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    upload_id: str = Field(..., min_length=1, max_length=512)
    parts: list[CompletedPartInput] = Field(..., min_length=1, max_length=1000)
    width: int | None = Field(default=None, ge=1, le=8192)
    height: int | None = Field(default=None, ge=1, le=8192)
    duration_ms: int | None = Field(default=None, ge=0)


class UploadCompleteResponse(BaseModel):
    asset_id: uuid.UUID
    status: AssetStatus
    verification_queued: bool = True


class AssetListItem(BaseModel):
    id: uuid.UUID
    kind: AssetKind
    status: AssetStatus
    mime: str
    bytes: int
    duration_ms: int | None = None
    width: int | None = None
    height: int | None = None
    thumbnail_320_url: str | None = None
    thumbnail_320_bytes: int | None = None
    blur_placeholder: str | None = None
    created_at: datetime | None = None


class AssetListResponse(BaseModel):
    items: list[AssetListItem] = Field(default_factory=list)
    next_cursor: str | None = None


class SignedAssetUrlResponse(BaseModel):
    asset_id: uuid.UUID
    url: str
    expires_in_seconds: int
    cache_control: str
