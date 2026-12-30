"""Schemas for Step 4 onboarding: personal profile, businesses, logo contract, brand memory."""
from __future__ import annotations

import uuid
from datetime import datetime
from typing import Any, Literal

from pydantic import BaseModel, ConfigDict, EmailStr, Field, field_validator

LanguageCode = Literal["gu", "hi", "mr", "en"]
MemorySource = Literal["user", "last_approved_edit"]

_E164_MIN = 8
_E164_MAX = 15


def _optional_e164(raw: str | None) -> str | None:
    if raw is None:
        return None
    cleaned = raw.strip().replace(" ", "").replace("-", "")
    if not cleaned:
        return None
    if not cleaned.startswith("+"):
        raise ValueError("Mobile number must be in E.164 format (for example +919876543210)")
    digits = cleaned[1:]
    if not digits.isdigit() or not (_E164_MIN <= len(digits) <= _E164_MAX):
        raise ValueError("Mobile number must contain 8 to 15 digits after +")
    return f"+{digits}"


class ProfileResponse(BaseModel):
    id: uuid.UUID
    first_name: str | None = None
    last_name: str | None = None
    email: str | None = None
    email_verified: bool = False
    phone_e164: str
    phone_verified: bool = True
    language: LanguageCode = "gu"


class ProfileUpdateBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    first_name: str = Field(..., min_length=1, max_length=80)
    last_name: str = Field(default="", max_length=80)
    email: EmailStr | None = None
    language: LanguageCode | None = None

    @field_validator("first_name", "last_name")
    @classmethod
    def _strip_text(cls, value: str) -> str:
        return value.strip()


class BusinessCreateBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    name: str = Field(..., min_length=2, max_length=120)
    category: str | None = Field(default=None, max_length=60)
    language_default: LanguageCode = "gu"
    address_line1: str | None = Field(default=None, max_length=160)
    address_line2: str | None = Field(default=None, max_length=160)
    city: str | None = Field(default=None, max_length=80)
    state: str | None = Field(default=None, max_length=80)
    pincode: str | None = Field(default=None, max_length=12)
    country: str = Field(default="IN", min_length=2, max_length=2)
    phone_e164: str | None = Field(default=None, max_length=20)
    description: str | None = Field(default=None, max_length=500)
    brand_tint_hex: str | None = Field(default=None, pattern=r"^#[0-9a-fA-F]{6}$")
    ai_assist_enabled: bool = True

    @field_validator("name")
    @classmethod
    def _strip_name(cls, value: str) -> str:
        stripped = value.strip()
        if len(stripped) < 2:
            raise ValueError("Business name must be at least 2 characters")
        return stripped

    @field_validator("phone_e164")
    @classmethod
    def _validate_phone(cls, value: str | None) -> str | None:
        return _optional_e164(value)


class BusinessUpdateBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    name: str | None = Field(default=None, min_length=2, max_length=120)
    category: str | None = Field(default=None, max_length=60)
    language_default: LanguageCode | None = None
    address_line1: str | None = Field(default=None, max_length=160)
    address_line2: str | None = Field(default=None, max_length=160)
    city: str | None = Field(default=None, max_length=80)
    state: str | None = Field(default=None, max_length=80)
    pincode: str | None = Field(default=None, max_length=12)
    country: str | None = Field(default=None, min_length=2, max_length=2)
    phone_e164: str | None = Field(default=None, max_length=20)
    description: str | None = Field(default=None, max_length=500)
    brand_tint_hex: str | None = Field(default=None, pattern=r"^#[0-9a-fA-F]{6}$")
    ai_assist_enabled: bool | None = None

    @field_validator("phone_e164")
    @classmethod
    def _validate_phone(cls, value: str | None) -> str | None:
        return _optional_e164(value)


class BusinessResponse(BaseModel):
    id: uuid.UUID
    name: str
    role: str = "owner"
    category: str | None = None
    language_default: LanguageCode = "gu"
    address_line1: str | None = None
    address_line2: str | None = None
    city: str | None = None
    state: str | None = None
    pincode: str | None = None
    country: str = "IN"
    phone_e164: str | None = None
    description: str | None = None
    logo_asset_id: uuid.UUID | None = None
    brand_tint_hex: str | None = None
    ai_assist_enabled: bool = True
    created_at: datetime | None = None


class BusinessListResponse(BaseModel):
    items: list[BusinessResponse] = Field(default_factory=list)


class LogoUploadContractBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    mime: Literal["image/png", "image/jpeg", "image/webp"]
    bytes: int = Field(..., ge=1, le=5 * 1024 * 1024)
    sha256: str = Field(..., min_length=64, max_length=64)
    dominant_hex: str | None = Field(default=None, pattern=r"^#[0-9a-fA-F]{6}$")


class LogoUploadContractResponse(BaseModel):
    asset_id: uuid.UUID
    upload_url: str
    expires_in_seconds: int
    brand_tint_hex: str


class BrandMemoryItem(BaseModel):
    key: str = Field(..., min_length=1, max_length=80)
    value_json: dict[str, Any]
    locked: bool = False
    source: MemorySource = "user"


class BrandMemoryListResponse(BaseModel):
    business_id: uuid.UUID
    items: list[BrandMemoryItem] = Field(default_factory=list)


class BrandMemoryPutBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    items: list[BrandMemoryItem] = Field(..., min_length=1, max_length=30)
