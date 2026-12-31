"""Request and response schemas for phone OTP authentication (P1-00, P1-00b)."""
from __future__ import annotations

import uuid
from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, field_validator

_E164_MIN_DIGITS = 8
_E164_MAX_DIGITS = 15


def _normalize_e164(raw: str) -> str:
    cleaned = raw.strip().replace(" ", "").replace("-", "")
    if not cleaned.startswith("+"):
        raise ValueError("Phone number must be in E.164 format (for example +919876543210)")
    digits = cleaned[1:]
    if not digits.isdigit() or not (_E164_MIN_DIGITS <= len(digits) <= _E164_MAX_DIGITS):
        raise ValueError("Phone number must contain 8 to 15 digits after +")
    return f"+{digits}"


class OtpRequestBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    phone_e164: str = Field(..., max_length=20, examples=["+919876543210"])

    @field_validator("phone_e164")
    @classmethod
    def validate_phone(cls, value: str) -> str:
        return _normalize_e164(value)


class OtpRequestResponse(BaseModel):
    status: Literal["queued"] = "queued"
    expires_in_seconds: int
    resend_after_seconds: int


class OtpVerifyBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    phone_e164: str = Field(..., max_length=20, examples=["+919876543210"])
    code: str = Field(..., min_length=6, max_length=6, pattern=r"^\d{6}$")
    device: str | None = Field(default=None, max_length=200)
    device_id: uuid.UUID | None = None
    platform: Literal["ios", "android", "web"] | None = None
    app_version: str | None = Field(default=None, max_length=32)

    @field_validator("phone_e164")
    @classmethod
    def validate_phone(cls, value: str) -> str:
        return _normalize_e164(value)


class RefreshBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    refresh_token: str = Field(..., min_length=16, max_length=512)
    device: str | None = Field(default=None, max_length=200)
    device_id: uuid.UUID | None = None
    platform: Literal["ios", "android", "web"] | None = None
    app_version: str | None = Field(default=None, max_length=32)


class LogoutBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    refresh_token: str = Field(..., min_length=16, max_length=512)


class LogoutResponse(BaseModel):
    status: Literal["logged_out"] = "logged_out"


class TokenPairResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: Literal["bearer"] = "bearer"  # noqa: S105
    expires_in_seconds: int
    is_new_user: bool = False


class BusinessSummary(BaseModel):
    id: uuid.UUID
    name: str
    role: str


class MeResponse(BaseModel):
    id: uuid.UUID
    phone_e164: str
    first_name: str | None = None
    last_name: str | None = None
    email: str | None = None
    language: str
    status: str
    last_login_at: datetime | None = None
    businesses: list[BusinessSummary] = Field(default_factory=list)
