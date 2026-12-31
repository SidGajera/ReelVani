"""Step 12 billing, plans, usage, and webhook API schemas (no card fields anywhere)."""
from __future__ import annotations

import uuid
from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class PlanItemResponse(BaseModel):
    code: str
    monthly_videos: int | None
    watermark_free: bool
    max_minutes_per_video: int
    price_paise_placeholder: int
    currency: str = "INR"


class PlansListResponse(BaseModel):
    billing_enabled: bool
    items: list[PlanItemResponse]


class UsageResponse(BaseModel):
    business_id: uuid.UUID
    plan_code: str
    used: int
    limit: int | None
    resets_on: datetime
    watermark_free: bool
    max_minutes_per_video: int
    billing_enabled: bool


class CheckoutRequestBody(BaseModel):
    """Short checkout request. Zero card data ever touches our servers."""

    model_config = ConfigDict(extra="forbid")

    plan_code: Literal["studio"] = "studio"


class CheckoutResponse(BaseModel):
    provider: str
    order_id: str
    key_id: str
    plan_code: str
    amount_paise: int
    currency: str
    business_id: uuid.UUID
    hosted_checkout: bool = True


class WebhookAckResponse(BaseModel):
    status: Literal["accepted", "duplicate", "ignored"]
    event_id: str
    provider: str = Field(default="razorpay")
