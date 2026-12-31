"""Mobile API readiness endpoints: app config, sessions, push tokens, logout-all, DELETE /v1/me."""
from __future__ import annotations

import uuid
from datetime import UTC, datetime, timedelta

from fastapi import APIRouter, Depends, Header, Query, Request, Response
from sqlalchemy import delete, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.errors import AppError, ErrorCode
from app.core.http_cache import decode_cursor, encode_cursor
from app.core.security import decode_access_token, verify_code_constant_time
from app.db.compat import new_uuid7
from app.db.models.billing_ai_audit import AuditLog
from app.db.models.jobs import OutboxEvent
from app.db.models.user import DevicePushToken, OtpCode, RefreshToken, User
from app.db.session import get_async_db
from app.deps.auth import get_current_user
from app.schemas.mobile import (
    AppConfigResponse,
    DeleteAccountBody,
    DeleteAccountResponse,
    DeletePushTokenBody,
    LogoutAllResponse,
    PushTokenBody,
    PushTokenResponse,
    SessionItem,
    SessionsListResponse,
)

router = APIRouter(tags=["mobile"])


def _utcnow() -> datetime:
    return datetime.now(UTC)


def _current_session_family_id(authorization: str | None) -> uuid.UUID | None:
    if not authorization or not authorization.startswith("Bearer "):
        return None
    token = authorization.removeprefix("Bearer ").strip()
    try:
        payload = decode_access_token(token)
        sid = payload.get("sid")
        return uuid.UUID(str(sid)) if sid else None
    except Exception:  # noqa: BLE001
        return None


@router.get(
    "/app/config",
    response_model=AppConfigResponse,
    summary="Mobile app version gate and maintenance status",
)
async def get_app_config(response: Response) -> AppConfigResponse:
    s = get_settings()
    response.headers["Cache-Control"] = "public, max-age=60"
    return AppConfigResponse(
        min_app_version=s.min_app_version,
        latest_app_version=s.latest_app_version,
        update_url=s.app_update_url,
        maintenance=s.app_maintenance,
        message=s.app_maintenance_message,
    )


@router.get(
    "/me/sessions",
    response_model=SessionsListResponse,
    summary="List active sessions for signed-in user (cursor paginated)",
)
async def list_my_sessions(
    limit: int = Query(default=20, ge=1, le=50),
    cursor: str | None = Query(default=None),
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> SessionsListResponse:
    stmt = select(RefreshToken).where(
        RefreshToken.user_id == user.id,
        RefreshToken.revoked_at.is_(None),
    )
    if cursor:
        decoded = decode_cursor(cursor)
        if decoded is not None:
            c_ts, _c_id = decoded
            stmt = stmt.where(RefreshToken.created_at < c_ts)
    rows = list((await db.scalars(stmt.order_by(RefreshToken.created_at.desc()).limit(limit + 1))).all())
    next_cursor: str | None = None
    if len(rows) > limit:
        rows = rows[:limit]
        next_cursor = encode_cursor(rows[-1].created_at, rows[-1].id)
    return SessionsListResponse(
        items=[
            SessionItem(
                id=r.id,
                family_id=r.family_id,
                device=r.device,
                device_id=r.device_id,
                platform=r.platform,
                app_version=r.app_version,
                last_seen_at=r.last_seen_at,
                expires_at=r.expires_at,
                created_at=r.created_at,
            )
            for r in rows
        ],
        next_cursor=next_cursor,
    )


@router.delete(
    "/me/sessions/{session_id}",
    status_code=204,
    summary="Revoke one session (by row id or family_id) and delete its push tokens",
)
async def revoke_my_session(
    session_id: uuid.UUID,
    request: Request,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> Response:
    ts = _utcnow()
    row = (
        await db.scalars(
            select(RefreshToken).where(
                RefreshToken.user_id == user.id,
                (RefreshToken.id == session_id) | (RefreshToken.family_id == session_id),
            )
        )
    ).first()
    if row is None:
        raise AppError(404, ErrorCode.SESSION_NOT_FOUND.value, "Session not found.")
    await db.execute(
        update(RefreshToken)
        .where(RefreshToken.user_id == user.id, RefreshToken.family_id == row.family_id)
        .values(revoked_at=ts, updated_at=ts)
    )
    await db.execute(
        delete(DevicePushToken).where(
            DevicePushToken.user_id == user.id,
            DevicePushToken.session_id == row.id,
        )
    )
    db.add(
        AuditLog(
            id=new_uuid7(),
            user_id=user.id,
            business_id=None,
            action="auth.session_revoked",
            ip=request.client.host if request.client else None,
            ua=request.headers.get("user-agent"),
            created_at=ts,
            updated_at=ts,
        )
    )
    await db.commit()
    return Response(status_code=204)


@router.post(
    "/auth/logout-all",
    response_model=LogoutAllResponse,
    summary="Revoke all sessions and delete all push tokens for signed-in user",
)
async def logout_all_sessions(
    request: Request,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> LogoutAllResponse:
    ts = _utcnow()
    res = await db.execute(
        update(RefreshToken)
        .where(RefreshToken.user_id == user.id, RefreshToken.revoked_at.is_(None))
        .values(revoked_at=ts, updated_at=ts)
    )
    await db.execute(delete(DevicePushToken).where(DevicePushToken.user_id == user.id))
    db.add(
        AuditLog(
            id=new_uuid7(),
            user_id=user.id,
            business_id=None,
            action="auth.logout_all",
            ip=request.client.host if request.client else None,
            ua=request.headers.get("user-agent"),
            created_at=ts,
            updated_at=ts,
        )
    )
    await db.commit()
    return LogoutAllResponse(revoked_sessions=int(getattr(res, "rowcount", 0) or 0))


@router.post(
    "/me/push-tokens",
    response_model=PushTokenResponse,
    summary="Register or update FCM push token for the current session",
)
async def register_push_token(
    body: PushTokenBody,
    authorization: str | None = Header(default=None, alias="Authorization"),
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> PushTokenResponse:
    ts = _utcnow()
    sid = _current_session_family_id(authorization)
    session_row_id: uuid.UUID | None = None
    if sid is not None:
        srow = (
            await db.scalars(
                select(RefreshToken).where(
                    RefreshToken.user_id == user.id,
                    RefreshToken.family_id == sid,
                    RefreshToken.revoked_at.is_(None),
                )
            )
        ).first()
        session_row_id = srow.id if srow is not None else None

    existing = (
        await db.scalars(select(DevicePushToken).where(DevicePushToken.token == body.token))
    ).first()
    if existing is not None:
        existing.user_id = user.id
        existing.session_id = session_row_id
        existing.platform = body.platform
        existing.last_seen_at = ts
        existing.updated_at = ts
        row = existing
    else:
        row = DevicePushToken(
            id=new_uuid7(),
            user_id=user.id,
            session_id=session_row_id,
            platform=body.platform,
            token=body.token,
            last_seen_at=ts,
            created_at=ts,
            updated_at=ts,
        )
        db.add(row)
    await db.commit()
    return PushTokenResponse(
        id=row.id,
        platform=row.platform,  # type: ignore[arg-type]
        session_id=row.session_id,
        last_seen_at=row.last_seen_at,
    )


@router.delete(
    "/me/push-tokens",
    status_code=204,
    summary="Remove a registered push token on logout",
)
async def delete_push_token(
    body: DeletePushTokenBody,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> Response:
    await db.execute(
        delete(DevicePushToken).where(
            DevicePushToken.user_id == user.id,
            DevicePushToken.token == body.token,
        )
    )
    await db.commit()
    return Response(status_code=204)


@router.delete(
    "/me",
    response_model=DeleteAccountResponse,
    status_code=202,
    summary="In-app account deletion: requires OTP re-confirm, starts grace period, revokes sessions",
)
async def delete_my_account(
    body: DeleteAccountBody,
    request: Request,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> DeleteAccountResponse:
    s = get_settings()
    ts = _utcnow()
    otp = (
        await db.scalars(
            select(OtpCode)
            .where(OtpCode.phone_e164 == user.phone_e164, OtpCode.consumed_at.is_(None))
            .order_by(OtpCode.created_at.desc())
            .limit(1)
        )
    ).first()
    if otp is None or otp.expires_at <= ts:
        raise AppError(400, ErrorCode.OTP_EXPIRED.value, "Request a fresh OTP to confirm account deletion.")
    if otp.attempts >= s.otp_max_attempts:
        raise AppError(429, ErrorCode.OTP_LOCKED.value, "Too many wrong tries. Request a new OTP.")
    if not verify_code_constant_time(body.otp_code, otp.code_hash):
        otp.attempts += 1
        otp.updated_at = ts
        await db.commit()
        raise AppError(400, ErrorCode.INVALID_OTP.value, "That code did not match. Please try again.")

    otp.consumed_at = ts
    otp.updated_at = ts
    scheduled_for = ts + timedelta(hours=s.account_delete_grace_hours)
    user.status = "deleted"
    user.deletion_requested_at = ts
    user.deletion_scheduled_for = scheduled_for
    user.updated_at = ts

    res = await db.execute(
        update(RefreshToken)
        .where(RefreshToken.user_id == user.id, RefreshToken.revoked_at.is_(None))
        .values(revoked_at=ts, updated_at=ts)
    )
    await db.execute(delete(DevicePushToken).where(DevicePushToken.user_id == user.id))
    db.add(
        OutboxEvent(
            id=new_uuid7(),
            business_id=None,
            topic="account.purge",
            payload_json={
                "user_id": str(user.id),
                "scheduled_for": scheduled_for.isoformat(),
                "request_id": getattr(request.state, "request_id", "-"),
            },
            status="pending",
            created_at=ts,
            updated_at=ts,
        )
    )
    db.add(
        AuditLog(
            id=new_uuid7(),
            user_id=user.id,
            business_id=None,
            action="account.deletion_requested",
            ip=request.client.host if request.client else None,
            ua=request.headers.get("user-agent"),
            created_at=ts,
            updated_at=ts,
        )
    )
    await db.commit()
    return DeleteAccountResponse(
        deletion_scheduled_for=scheduled_for,
        revoked_sessions=int(getattr(res, "rowcount", 0) or 0),
    )


@router.get(
    "/me/export",
    summary="DPDP data rights: export signed-in user profile, sessions metadata, and audit history (no secrets)",
)
async def export_my_data(
    request: Request,
    response: Response,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> dict[str, object]:
    ts = _utcnow()
    sessions = list(
        (await db.scalars(select(RefreshToken).where(RefreshToken.user_id == user.id))).all()
    )
    push_tokens = list(
        (await db.scalars(select(DevicePushToken).where(DevicePushToken.user_id == user.id))).all()
    )
    db.add(
        AuditLog(
            id=new_uuid7(),
            user_id=user.id,
            business_id=None,
            action="account.data_exported",
            ip=request.client.host if request.client else None,
            ua=request.headers.get("user-agent"),
            created_at=ts,
            updated_at=ts,
        )
    )
    await db.commit()
    response.headers["Cache-Control"] = "no-store"
    response.headers["Content-Disposition"] = 'attachment; filename="reelvani-my-data.json"'
    return {
        "exported_at": ts.isoformat(),
        "user": {
            "id": str(user.id),
            "first_name": user.first_name,
            "last_name": user.last_name,
            "email": user.email,
            "phone_e164": user.phone_e164,
            "language": user.language,
            "status": user.status,
            "created_at": user.created_at.isoformat(),
        },
        "sessions": [
            {
                "id": str(s.id),
                "platform": s.platform,
                "app_version": s.app_version,
                "last_seen_at": s.last_seen_at.isoformat() if s.last_seen_at else None,
                "revoked_at": s.revoked_at.isoformat() if s.revoked_at else None,
            }
            for s in sessions
        ],
        "push_token_count": len(push_tokens),
    }
