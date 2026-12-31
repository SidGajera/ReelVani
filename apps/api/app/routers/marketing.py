"""Public marketing endpoints: POST /v1/waitlist and POST /v1/analytics/event (cookie-free)."""
from __future__ import annotations

import hashlib
import re
from datetime import UTC, datetime
from typing import Literal

from fastapi import APIRouter, Depends, Request, Response
from pydantic import BaseModel, ConfigDict, Field
from redis.asyncio import Redis
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.errors import AppError
from app.core.redis import get_redis
from app.db.compat import new_uuid7
from app.db.models.marketing import MarketingEvent, WaitlistEntry
from app.db.session import get_async_db

router = APIRouter(tags=["marketing"])

_EMAIL_RE = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
_PHONE_DIGITS_RE = re.compile(r"^\+?[0-9]{10,15}$")
_WAITLIST_IP_LIMIT = 5
_WAITLIST_WINDOW_SECONDS = 600


class WaitlistJoinBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    phone_or_email: str = Field(min_length=5, max_length=255)
    business_name: str | None = Field(default=None, max_length=120)
    language: Literal["en", "gu", "hi", "mr"] = "en"
    consent: bool
    consent_text_version: str = Field(default="v1", max_length=32)
    source_path: str | None = Field(default="/", max_length=120)
    # Honeypot field: must stay empty for real visitors.
    website: str = Field(default="", max_length=200)


class WaitlistJoinResponse(BaseModel):
    status: Literal["joined", "already_joined"]
    deduplicated: bool
    message: str


class MarketingEventBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    event_name: Literal["page_view", "cta_click", "waitlist_submit"]
    path: str = Field(min_length=1, max_length=200)
    label: str | None = Field(default=None, max_length=120)
    referrer_host: str | None = Field(default=None, max_length=120)


def _normalize_contact(raw: str) -> tuple[str, str]:
    val = raw.strip()
    if "@" in val:
        norm = val.lower()
        if not _EMAIL_RE.match(norm):
            raise AppError(422, "invalid_contact", "Enter a valid email address or mobile number.")
        return "email", norm
    compact = re.sub(r"[\s\-()]", "", val)
    if not _PHONE_DIGITS_RE.match(compact):
        raise AppError(422, "invalid_contact", "Enter a valid email address or mobile number.")
    if not compact.startswith("+"):
        compact = "+91" + compact if len(compact) == 10 else "+" + compact
    return "phone", compact


def _sha256(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


async def _check_waitlist_rate_limit(redis_client: Redis | None, ip: str) -> None:
    if redis_client is None or not ip:
        return
    bucket = f"rl:waitlist:ip:{_sha256(ip)}"
    try:
        count = await redis_client.incr(bucket)
        if count == 1:
            await redis_client.expire(bucket, _WAITLIST_WINDOW_SECONDS)
        if count > _WAITLIST_IP_LIMIT:
            raise AppError(
                429,
                "rate_limited",
                "Too many waitlist attempts. Please wait a few minutes and try again.",
                retry_after_seconds=_WAITLIST_WINDOW_SECONDS,
            )
    except AppError:
        raise
    except Exception:  # noqa: BLE001
        return


@router.post(
    "/waitlist",
    response_model=WaitlistJoinResponse,
    status_code=201,
    summary="Join the public waitlist (phone or email, consent, honeypot, rate limit, dedupe, no OTP)",
)
async def post_waitlist(
    body: WaitlistJoinBody,
    request: Request,
    response: Response,
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
    redis_client: Redis = Depends(get_redis),  # noqa: B008
) -> WaitlistJoinResponse:
    # Honeypot: silently succeed for bots without storing anything.
    if body.website.strip():
        return WaitlistJoinResponse(
            status="joined",
            deduplicated=False,
            message="Thanks, you are on the list.",
        )

    if not body.consent:
        raise AppError(
            422,
            "consent_required",
            "Please tick the consent box so we know you want launch updates.",
        )

    client_ip = request.client.host if request.client else ""
    await _check_waitlist_rate_limit(redis_client, client_ip)

    contact_type, contact_value = _normalize_contact(body.phone_or_email)
    contact_hash = _sha256(f"{contact_type}:{contact_value}")

    existing = (
        await db.scalars(select(WaitlistEntry).where(WaitlistEntry.contact_hash == contact_hash))
    ).first()
    if existing is not None:
        response.status_code = 200
        return WaitlistJoinResponse(
            status="already_joined",
            deduplicated=True,
            message="You are already on the waitlist. We will write once when we launch.",
        )

    ts = datetime.now(UTC)
    db.add(
        WaitlistEntry(
            id=new_uuid7(),
            contact_type=contact_type,
            contact_value=contact_value,
            contact_hash=contact_hash,
            business_name=(body.business_name or "").strip() or None,
            language=body.language,
            consent_accepted=True,
            consent_text_version=body.consent_text_version,
            source_path=(body.source_path or "/")[:120],
            ip_hash=_sha256(client_ip) if client_ip else None,
            created_at=ts,
            updated_at=ts,
        )
    )
    await db.commit()
    return WaitlistJoinResponse(
        status="joined",
        deduplicated=False,
        message="You are on the waitlist. We will message you when ReelVani opens.",
    )


@router.post(
    "/analytics/event",
    status_code=202,
    summary="Record a cookie-free first-party marketing event (no PII, no IP stored)",
)
async def post_marketing_event(
    body: MarketingEventBody,
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> dict[str, str]:
    ts = datetime.now(UTC)
    db.add(
        MarketingEvent(
            id=new_uuid7(),
            event_name=body.event_name,
            path=body.path[:200],
            label=body.label[:120] if body.label else None,
            referrer_host=body.referrer_host[:120] if body.referrer_host else None,
            created_at=ts,
            updated_at=ts,
        )
    )
    await db.commit()
    return {"status": "recorded"}
