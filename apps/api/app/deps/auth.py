"""Authentication and active-business FastAPI dependencies (AGENTS.md rules t3, t7)."""
from __future__ import annotations

import uuid
from dataclasses import dataclass

import jwt
from fastapi import Depends, Header
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.errors import AppError, ErrorCode
from app.core.redis import get_redis
from app.core.security import decode_access_token
from app.db.models.business import BusinessMember
from app.db.models.user import RefreshToken, User
from app.db.session import get_async_db
from app.db.tenant_scope import set_business_context
from app.services.rate_limit import RateLimiter, RedisRateLimiter


@dataclass(frozen=True)
class BusinessContext:
    user: User
    business_id: uuid.UUID
    role: str
    db: AsyncSession


def get_rate_limiter() -> RateLimiter:
    return RedisRateLimiter(get_redis())


async def get_current_user(
    authorization: str | None = Header(default=None, alias="Authorization"),
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> User:
    if not authorization or not authorization.startswith("Bearer "):
        raise AppError(401, "not_authenticated", "Sign in to continue.")
    token = authorization.removeprefix("Bearer ").strip()
    if not token:
        raise AppError(401, "not_authenticated", "Sign in to continue.")

    try:
        payload = decode_access_token(token)
    except jwt.ExpiredSignatureError as exc:
        raise AppError(401, "token_expired", "Session expired. Please refresh or sign in again.") from exc
    except jwt.PyJWTError as exc:
        raise AppError(401, "token_invalid", "Sign in to continue.") from exc

    if payload.get("typ") != "access":
        raise AppError(401, "token_invalid", "Sign in to continue.")

    sub = payload.get("sub")
    if not isinstance(sub, str):
        raise AppError(401, "token_invalid", "Sign in to continue.")
    try:
        user_id = uuid.UUID(sub)
    except ValueError as exc:
        raise AppError(401, "token_invalid", "Sign in to continue.") from exc

    user = (await db.scalars(select(User).where(User.id == user_id))).first()
    if user is None or user.status != "active":
        raise AppError(401, ErrorCode.ACCOUNT_INACTIVE.value, "Sign in to continue.")

    sid = payload.get("sid")
    if isinstance(sid, str) and sid:
        try:
            family_uuid = uuid.UUID(sid)
        except ValueError as exc:
            raise AppError(401, ErrorCode.TOKEN_INVALID.value, "Sign in to continue.") from exc
        active_sess = (
            await db.scalars(
                select(RefreshToken).where(
                    RefreshToken.user_id == user.id,
                    RefreshToken.family_id == family_uuid,
                    RefreshToken.revoked_at.is_(None),
                )
            )
        ).first()
        if active_sess is None:
            raise AppError(401, ErrorCode.SESSION_REVOKED.value, "This session was signed out. Please sign in again.")
    return user


async def get_current_business(
    x_business_id: str | None = Header(default=None, alias="X-Business-Id"),
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> BusinessContext:
    """Enforce two-lock tenant isolation for every business-scoped endpoint.

    1. Checks X-Business-Id against business_members for the logged-in user (404 if not a member).
    2. Runs set_config('app.business_id', :id, true) for the current transaction (RLS second lock).
    """
    if not x_business_id:
        raise AppError(400, "business_header_required", "Select a business to continue.")
    try:
        business_id = uuid.UUID(x_business_id.strip())
    except ValueError as exc:
        raise AppError(404, "business_not_found", "Business not found.") from exc

    # Set transaction-scoped app.business_id FIRST so RLS permits querying business_members
    # for the candidate business_id; non-members still fail immediately with 404.
    await set_business_context(db, business_id)

    membership = (
        await db.scalars(
            select(BusinessMember).where(
                BusinessMember.business_id == business_id,
                BusinessMember.user_id == user.id,
            )
        )
    ).first()
    if membership is None:
        raise AppError(404, "business_not_found", "Business not found.")

    return BusinessContext(user=user, business_id=business_id, role=membership.role, db=db)
