"""Phone OTP authentication, rotating refresh tokens, and audit logging service.

Rules:
- OTP: 6 digits, HMAC-hashed in DB, expires in 5 min, max 5 attempts, 30 s resend cooldown.
- SMS delivery is NEVER inline: request_otp writes an OutboxEvent in the same transaction.
- First verify creates ONLY the User (phone_e164). Personal & business forms follow login.
- Access JWT: 15 min. Refresh token: 30 days, hashed, rotated on each use.
- Reusing a revoked refresh token revokes the entire token family.
- Audit log entries recorded for request, verify, logout, and reuse detection.
"""
from __future__ import annotations

import uuid
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta

from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_settings
from app.core.errors import AppError
from app.core.security import (
    create_access_token,
    hash_code,
    hash_token,
    new_login_code,
    new_refresh_token,
    verify_code_constant_time,
)
from app.db.compat import new_uuid7
from app.db.models.billing_ai_audit import AuditLog
from app.db.models.business import Business, BusinessMember
from app.db.models.jobs import OutboxEvent
from app.db.models.user import OtpCode, RefreshToken, User
from app.services.auth_metrics import record_login_outcome
from app.services.rate_limit import RateLimiter, hash_rate_key


@dataclass(frozen=True)
class AuthTokens:
    access_token: str
    refresh_token: str
    expires_in_seconds: int
    is_new_user: bool


@dataclass(frozen=True)
class RequestOtpOutcome:
    expires_in_seconds: int
    resend_after_seconds: int
    outbox_event_id: uuid.UUID


def _utcnow() -> datetime:
    return datetime.now(UTC)


async def request_otp(
    db: AsyncSession,
    *,
    phone_e164: str,
    ip: str | None,
    user_agent: str | None,
    request_id: str,
    rate_limiter: RateLimiter | None = None,
    settings: Settings | None = None,
    now: datetime | None = None,
) -> RequestOtpOutcome:
    s = settings or get_settings()
    ts = now or _utcnow()

    if rate_limiter is not None:
        await rate_limiter.check_and_increment(
            f"otp:phone:{hash_rate_key(phone_e164)}",
            limit=s.otp_phone_limit_per_hour,
            window_seconds=3600,
        )
        if ip:
            await rate_limiter.check_and_increment(
                f"otp:ip:{hash_rate_key(ip)}",
                limit=s.otp_ip_limit_per_hour,
                window_seconds=3600,
            )

    latest = (
        await db.scalars(
            select(OtpCode)
            .where(OtpCode.phone_e164 == phone_e164)
            .order_by(OtpCode.created_at.desc())
            .limit(1)
        )
    ).first()

    if latest is not None and latest.created_at is not None:
        elapsed = (ts - latest.created_at).total_seconds()
        if elapsed < s.otp_resend_cooldown_seconds:
            wait_seconds = max(1, int(s.otp_resend_cooldown_seconds - elapsed))
            raise AppError(
                429,
                "otp_cooldown",
                "A code was just sent. Please wait a moment before requesting another.",
                retry_after_seconds=wait_seconds,
            )

    code = new_login_code()
    otp_id = new_uuid7()
    otp = OtpCode(
        id=otp_id,
        phone_e164=phone_e164,
        code_hash=hash_code(code),
        expires_at=ts + timedelta(seconds=s.otp_ttl_seconds),
        attempts=0,
        consumed_at=None,
        created_at=ts,
        updated_at=ts,
    )
    db.add(otp)

    outbox_id = new_uuid7()
    db.add(
        OutboxEvent(
            id=outbox_id,
            business_id=None,
            topic="otp.sms.send",
            payload_json={
                "otp_code_id": str(otp_id),
                "phone_e164": phone_e164,
                "code": code,
                "request_id": request_id,
            },
            status="pending",
            created_at=ts,
            updated_at=ts,
        )
    )

    db.add(
        AuditLog(
            id=new_uuid7(),
            user_id=None,
            business_id=None,
            action="auth.otp.request",
            ip=ip,
            ua=user_agent,
            created_at=ts,
            updated_at=ts,
        )
    )
    await db.commit()
    return RequestOtpOutcome(
        expires_in_seconds=s.otp_ttl_seconds,
        resend_after_seconds=s.otp_resend_cooldown_seconds,
        outbox_event_id=outbox_id,
    )


async def verify_otp(
    db: AsyncSession,
    *,
    phone_e164: str,
    code: str,
    device: str | None,
    ip: str | None,
    user_agent: str | None,
    request_id: str,
    device_id: uuid.UUID | None = None,
    platform: str | None = None,
    app_version: str | None = None,
    settings: Settings | None = None,
    now: datetime | None = None,
) -> AuthTokens:
    s = settings or get_settings()
    ts = now or _utcnow()

    otp = (
        await db.scalars(
            select(OtpCode)
            .where(OtpCode.phone_e164 == phone_e164, OtpCode.consumed_at.is_(None))
            .order_by(OtpCode.created_at.desc())
            .limit(1)
        )
    ).first()

    if otp is None:
        record_login_outcome(success=False, request_id=request_id)
        raise AppError(401, "otp_invalid", "That code did not match. Please check and try again.")

    if otp.attempts >= s.otp_max_attempts:
        record_login_outcome(success=False, request_id=request_id)
        raise AppError(429, "otp_locked", "Too many wrong codes. Please request a new code.")

    if otp.expires_at <= ts:
        record_login_outcome(success=False, request_id=request_id)
        raise AppError(401, "otp_expired", "That code expired. Please request a new code.")

    if not verify_code_constant_time(code, otp.code_hash):
        otp.attempts += 1
        otp.updated_at = ts
        await db.commit()
        record_login_outcome(success=False, request_id=request_id)
        if otp.attempts >= s.otp_max_attempts:
            raise AppError(429, "otp_locked", "Too many wrong codes. Please request a new code.")
        raise AppError(401, "otp_invalid", "That code did not match. Please check and try again.")

    otp.consumed_at = ts
    otp.updated_at = ts

    user = (await db.scalars(select(User).where(User.phone_e164 == phone_e164))).first()
    is_new_user = False
    if user is None:
        # Per latest multi-business rule: create ONLY the user (phone) on first verify.
        # Personal and business profile forms come after login.
        is_new_user = True
        user = User(
            id=new_uuid7(),
            phone_e164=phone_e164,
            language="gu",
            status="active",
            last_login_at=ts,
            created_at=ts,
            updated_at=ts,
        )
        db.add(user)
        await db.flush()
    else:
        if user.status != "active":
            await db.commit()
            record_login_outcome(success=False, request_id=request_id)
            raise AppError(403, "account_inactive", "This account is not active right now.")
        user.last_login_at = ts
        user.updated_at = ts

    raw_refresh = new_refresh_token()
    family_id = new_uuid7()
    db.add(
        RefreshToken(
            id=new_uuid7(),
            user_id=user.id,
            family_id=family_id,
            token_hash=hash_token(raw_refresh),
            expires_at=ts + timedelta(days=s.refresh_token_days),
            revoked_at=None,
            device=device,
            device_id=device_id,
            platform=platform,
            app_version=app_version,
            last_seen_at=ts,
            created_at=ts,
            updated_at=ts,
        )
    )
    db.add(
        AuditLog(
            id=new_uuid7(),
            user_id=user.id,
            business_id=None,
            action="auth.otp.verify",
            ip=ip,
            ua=user_agent,
            created_at=ts,
            updated_at=ts,
        )
    )
    await db.commit()

    access_token = create_access_token(
        subject=str(user.id),
        tenant_public_id="",
        minutes=s.access_token_minutes,
        session_id=str(family_id),
    )
    record_login_outcome(success=True, request_id=request_id)
    return AuthTokens(
        access_token=access_token,
        refresh_token=raw_refresh,
        expires_in_seconds=s.access_token_minutes * 60,
        is_new_user=is_new_user,
    )


async def rotate_refresh_token(
    db: AsyncSession,
    *,
    refresh_token: str,
    device: str | None,
    ip: str | None,
    user_agent: str | None,
    device_id: uuid.UUID | None = None,
    platform: str | None = None,
    app_version: str | None = None,
    settings: Settings | None = None,
    now: datetime | None = None,
) -> AuthTokens:
    s = settings or get_settings()
    ts = now or _utcnow()

    token_digest = hash_token(refresh_token)
    existing = (
        await db.scalars(select(RefreshToken).where(RefreshToken.token_hash == token_digest))
    ).first()
    if existing is None:
        raise AppError(401, "refresh_invalid", "Session expired. Please sign in again.")

    if existing.revoked_at is not None:
        # Reuse of a rotated/revoked token: revoke the entire family immediately.
        await db.execute(
            update(RefreshToken)
            .where(RefreshToken.family_id == existing.family_id, RefreshToken.revoked_at.is_(None))
            .values(revoked_at=ts, updated_at=ts)
        )
        db.add(
            AuditLog(
                id=new_uuid7(),
                user_id=existing.user_id,
                business_id=None,
                action="auth.refresh.reuse_detected",
                ip=ip,
                ua=user_agent,
                created_at=ts,
                updated_at=ts,
            )
        )
        await db.commit()
        raise AppError(401, "refresh_token_reused", "Session expired. Please sign in again.")

    if existing.expires_at <= ts:
        existing.revoked_at = ts
        existing.updated_at = ts
        await db.commit()
        raise AppError(401, "refresh_expired", "Session expired. Please sign in again.")

    user = (await db.scalars(select(User).where(User.id == existing.user_id))).first()
    if user is None or user.status != "active":
        await db.execute(
            update(RefreshToken)
            .where(RefreshToken.family_id == existing.family_id, RefreshToken.revoked_at.is_(None))
            .values(revoked_at=ts, updated_at=ts)
        )
        await db.commit()
        raise AppError(401, "account_inactive", "Session expired. Please sign in again.")

    existing.revoked_at = ts
    existing.updated_at = ts

    raw_next = new_refresh_token()
    db.add(
        RefreshToken(
            id=new_uuid7(),
            user_id=user.id,
            family_id=existing.family_id,
            token_hash=hash_token(raw_next),
            expires_at=ts + timedelta(days=s.refresh_token_days),
            revoked_at=None,
            device=device or existing.device,
            device_id=device_id or existing.device_id,
            platform=platform or existing.platform,
            app_version=app_version or existing.app_version,
            last_seen_at=ts,
            created_at=ts,
            updated_at=ts,
        )
    )
    await db.commit()

    access_token = create_access_token(
        subject=str(user.id),
        tenant_public_id="",
        minutes=s.access_token_minutes,
        session_id=str(existing.family_id),
    )
    return AuthTokens(
        access_token=access_token,
        refresh_token=raw_next,
        expires_in_seconds=s.access_token_minutes * 60,
        is_new_user=False,
    )


async def logout(
    db: AsyncSession,
    *,
    refresh_token: str,
    ip: str | None,
    user_agent: str | None,
    now: datetime | None = None,
) -> None:
    ts = now or _utcnow()
    token_digest = hash_token(refresh_token)
    existing = (
        await db.scalars(select(RefreshToken).where(RefreshToken.token_hash == token_digest))
    ).first()

    user_id: uuid.UUID | None = None
    if existing is not None:
        user_id = existing.user_id
        if existing.revoked_at is None:
            existing.revoked_at = ts
            existing.updated_at = ts

    db.add(
        AuditLog(
            id=new_uuid7(),
            user_id=user_id,
            business_id=None,
            action="auth.logout",
            ip=ip,
            ua=user_agent,
            created_at=ts,
            updated_at=ts,
        )
    )
    await db.commit()


async def list_user_businesses(db: AsyncSession, user_id: uuid.UUID) -> list[tuple[uuid.UUID, str, str]]:
    """Return (business_id, name, role) tuples for businesses the user belongs to."""
    stmt = (
        select(BusinessMember.business_id, Business.name, BusinessMember.role)
        .join(Business, Business.id == BusinessMember.business_id)
        .where(BusinessMember.user_id == user_id, Business.deleted_at.is_(None))
        .limit(50)
    )
    rows = (await db.execute(stmt)).all()
    return [(row[0], row[1], row[2]) for row in rows]
