"""Mobile API readiness schemas: app config, sessions, push tokens, account deletion."""
from __future__ import annotations

import uuid
from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class AppConfigResponse(BaseModel):
    min_app_version: str
    latest_app_version: str
    update_url: str
    maintenance: bool
    message: str


class SessionItem(BaseModel):
    id: uuid.UUID
    family_id: uuid.UUID
    device: str | None = None
    device_id: uuid.UUID | None = None
    platform: str | None = None
    app_version: str | None = None
    last_seen_at: datetime | None = None
    expires_at: datetime
    created_at: datetime


class SessionsListResponse(BaseModel):
    items: list[SessionItem]
    next_cursor: str | None = None


class LogoutAllResponse(BaseModel):
    status: Literal["logged_out_all"] = "logged_out_all"
    revoked_sessions: int


class PushTokenBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    platform: Literal["ios", "android", "web"]
    token: str = Field(..., min_length=16, max_length=2048)


class PushTokenResponse(BaseModel):
    id: uuid.UUID
    platform: Literal["ios", "android", "web"]
    session_id: uuid.UUID | None = None
    last_seen_at: datetime


class DeletePushTokenBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    token: str = Field(..., min_length=16, max_length=2048)


class DeleteAccountBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    otp_code: str = Field(..., min_length=6, max_length=6, pattern=r"^\d{6}$")


class DeleteAccountResponse(BaseModel):
    status: Literal["scheduled"] = "scheduled"
    deletion_scheduled_for: datetime
    revoked_sessions: int
