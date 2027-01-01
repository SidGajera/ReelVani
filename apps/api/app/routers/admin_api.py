"""Dedicated /admin-api router for separate Next.js admin app (admin.<domain>).

Security invariants:
- Separate session cookie `rv_admin_session` (HttpOnly, SameSite=Strict, Secure on staging/prod).
- Separate CSRF cookie `rv_admin_csrf` checked against `X-CSRF-Token` on every write.
- Email + Argon2id password + mandatory 6-digit TOTP; 5 wrong tries lock for 15 minutes.
- Strict server-side RBAC:
  - `super_admin` / `owner`: full read/write with atomic `admin_audit_log` + required reason on risky actions.
  - `support`: read-only, single assigned shop, time-limited (`support_access_expires_at`).
  - `engineer`: logs / jobs / health / audit only (403 on customer data).
- AI keys never stored or returned (only `key_set` + `key_last4`).
- Phone numbers masked in lists; full phone on profile view logs `user.phone_viewed`.
- Every list server-side paginated with max 50 rows.
"""
from __future__ import annotations

import secrets
import uuid
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from typing import Any, Literal

from fastapi import APIRouter, Cookie, Depends, Header, Query, Request, Response
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import delete, func, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.ai.providers import build_default_llm_adapters, mask_api_key
from app.core.config import get_settings
from app.core.errors import AppError
from app.core.security import csrf_matches, hash_token, new_csrf_token, verify_password, verify_totp
from app.db.compat import new_uuid7
from app.db.models.admin_support import (
    AdminAuditLog,
    AdminSession,
    FeatureFlag,
    PolicyRule,
    Ticket,
    TicketMessage,
    TicketSection,
)
from app.db.models.billing_ai_audit import AiProviderSetting, AiRoute, AiUsage, Plan, Subscription
from app.db.models.business import Business
from app.db.models.jobs import RenderJob
from app.db.models.marketing import WaitlistEntry
from app.db.models.user import AdminUser, DevicePushToken, RefreshToken, User
from app.db.session import get_admin_async_db
from app.services.admin_audit import mask_phone_e164, record_admin_audit

router = APIRouter(prefix="/admin-api", tags=["admin-api"])

ADMIN_SESSION_COOKIE = "rv_admin_session"
ADMIN_CSRF_COOKIE = "rv_admin_csrf"
_LOCK_ATTEMPTS = 5
_LOCK_MINUTES = 15
_SESSION_HOURS = 8
_SUPER_ROLES = frozenset({"super_admin", "owner"})


@dataclass(frozen=True)
class AdminContext:
    admin: AdminUser
    session: AdminSession
    ip: str | None
    ua: str | None


def _utcnow() -> datetime:
    return datetime.now(UTC)


async def get_admin_session(
    request: Request,
    session_cookie: str | None = Cookie(default=None, alias=ADMIN_SESSION_COOKIE),
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> AdminContext:
    if not session_cookie:
        raise AppError(401, "admin_auth_required", "Admin sign in required.")
    thash = hash_token(session_cookie)
    ts = _utcnow()
    sess = (
        await db.scalars(
            select(AdminSession).where(
                AdminSession.token_hash == thash,
                AdminSession.revoked_at.is_(None),
            )
        )
    ).first()
    if sess is None or sess.expires_at <= ts or not sess.mfa_verified:
        raise AppError(401, "admin_session_invalid", "Admin session expired. Sign in again.")
    admin = (await db.scalars(select(AdminUser).where(AdminUser.id == sess.admin_user_id))).first()
    if admin is None:
        raise AppError(401, "admin_auth_required", "Admin account not found.")
    if admin.role == "support":
        if admin.support_access_expires_at is None or admin.support_access_expires_at <= ts:
            raise AppError(403, "support_access_expired", "Support access window has expired.")
    return AdminContext(
        admin=admin,
        session=sess,
        ip=request.client.host if request.client else None,
        ua=request.headers.get("user-agent"),
    )


async def require_super_admin_read(
    ctx: AdminContext = Depends(get_admin_session),  # noqa: B008
) -> AdminContext:
    if ctx.admin.role not in _SUPER_ROLES:
        raise AppError(403, "admin_forbidden", "Super admin access required.")
    return ctx


async def require_super_admin_write(
    ctx: AdminContext = Depends(require_super_admin_read),  # noqa: B008
    csrf_cookie: str | None = Cookie(default=None, alias=ADMIN_CSRF_COOKIE),
    csrf_header: str | None = Header(default=None, alias="X-CSRF-Token"),
) -> AdminContext:
    if not csrf_matches(csrf_cookie or "", csrf_header or "") or not csrf_matches(
        ctx.session.csrf_token, csrf_header or ""
    ):
        raise AppError(403, "csrf_invalid", "Missing or invalid admin CSRF token.")
    return ctx


async def require_support_or_super_read(
    ctx: AdminContext = Depends(get_admin_session),  # noqa: B008
) -> AdminContext:
    if ctx.admin.role not in (_SUPER_ROLES | {"support"}):
        raise AppError(403, "admin_forbidden", "Customer data access is restricted for this role.")
    return ctx


async def require_engineer_or_super_read(
    ctx: AdminContext = Depends(get_admin_session),  # noqa: B008
) -> AdminContext:
    if ctx.admin.role not in (_SUPER_ROLES | {"engineer"}):
        raise AppError(403, "admin_forbidden", "Engineer or super admin role required.")
    return ctx


# --- Request schemas (all extra="forbid") ---
class AdminLoginBody(BaseModel):
    model_config = ConfigDict(extra="forbid")
    email: str = Field(..., min_length=3, max_length=254)
    password: str = Field(..., min_length=8, max_length=200)
    totp_code: str = Field(..., min_length=6, max_length=6, pattern=r"^\d{6}$")


class ReasonToggleBody(BaseModel):
    model_config = ConfigDict(extra="forbid")
    enabled: bool
    reason: str | None = Field(default=None, max_length=400)


class RouteEditBody(BaseModel):
    model_config = ConfigDict(extra="forbid")
    provider_order: list[Literal["openai", "gemini", "claude"]] = Field(..., min_length=1, max_length=3)
    enabled: bool = True
    max_cost_micro_per_call: int = Field(default=0, ge=0)
    reason: str | None = Field(default=None, max_length=400)


class ReasonOnlyBody(BaseModel):
    model_config = ConfigDict(extra="forbid")
    reason: str = Field(..., min_length=3, max_length=400)


class PlanChangeBody(BaseModel):
    model_config = ConfigDict(extra="forbid")
    plan_code: str = Field(..., min_length=2, max_length=32)
    reason: str = Field(..., min_length=3, max_length=400)


class PlanUpdateBody(BaseModel):
    model_config = ConfigDict(extra="forbid")
    monthly_videos: int | None = Field(default=None, ge=0)
    watermark_free: bool
    max_minutes_per_video: int = Field(..., ge=1, le=60)
    reason: str = Field(..., min_length=3, max_length=400)


class AdminTicketReplyBody(BaseModel):
    model_config = ConfigDict(extra="forbid")
    body: str = Field(..., min_length=1, max_length=4000)
    is_internal: bool = False


class PolicyRuleBody(BaseModel):
    model_config = ConfigDict(extra="forbid")
    code: str = Field(..., min_length=2, max_length=64)
    category: str = Field(..., min_length=2, max_length=32)
    severity: Literal["warn", "block"]
    title: str = Field(..., min_length=2, max_length=120)
    message: str = Field(..., min_length=2, max_length=400)
    suggestion: str = Field(..., min_length=2, max_length=400)
    pattern: str = Field(..., min_length=1, max_length=400)
    active: bool = True


# --- Auth routes ---
@router.post("/auth/login")
async def admin_login(
    body: AdminLoginBody,
    request: Request,
    response: Response,
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    s = get_settings()
    ts = _utcnow()
    email_norm = body.email.strip().lower()
    admin = (
        await db.scalars(select(AdminUser).where(func.lower(AdminUser.email) == email_norm))
    ).first()
    if admin is None:
        raise AppError(401, "admin_invalid_credentials", "Invalid credentials or code.")
    if admin.locked_until is not None and admin.locked_until > ts:
        raise AppError(423, "admin_account_locked", "Account locked for 15 minutes after 5 failed tries.")

    pw_ok = admin.password_hash is not None and verify_password(body.password, admin.password_hash)
    totp_ok = admin.totp_secret is not None and verify_totp(admin.totp_secret, body.totp_code)
    if not (pw_ok and totp_ok):
        admin.failed_login_attempts += 1
        if admin.failed_login_attempts >= _LOCK_ATTEMPTS:
            admin.locked_until = ts + timedelta(minutes=_LOCK_MINUTES)
        admin.updated_at = ts
        record_admin_audit(
            db,
            admin_user_id=admin.id,
            role=admin.role,
            action="auth.login_failed",
            target_type="admin_user",
            target_id=str(admin.id),
            ip=request.client.host if request.client else None,
            ua=request.headers.get("user-agent"),
            now=ts,
        )
        await db.commit()
        if admin.failed_login_attempts >= _LOCK_ATTEMPTS:
            raise AppError(423, "admin_account_locked", "Account locked for 15 minutes after 5 failed tries.")
        raise AppError(401, "admin_invalid_credentials", "Invalid credentials or code.")

    admin.failed_login_attempts = 0
    admin.locked_until = None
    admin.updated_at = ts
    raw_token = secrets.token_urlsafe(48)
    csrf_tok = new_csrf_token()
    sess = AdminSession(
        id=new_uuid7(),
        admin_user_id=admin.id,
        token_hash=hash_token(raw_token),
        csrf_token=csrf_tok,
        mfa_verified=True,
        expires_at=ts + timedelta(hours=_SESSION_HOURS),
        ip=request.client.host if request.client else None,
        ua=request.headers.get("user-agent"),
        created_at=ts,
        updated_at=ts,
    )
    db.add(sess)
    record_admin_audit(
        db,
        admin_user_id=admin.id,
        role=admin.role,
        action="auth.login_success",
        target_type="admin_user",
        target_id=str(admin.id),
        ip=request.client.host if request.client else None,
        ua=request.headers.get("user-agent"),
        now=ts,
    )
    await db.commit()

    secure_cookie = s.app_env in ("staging", "production")
    response.set_cookie(
        ADMIN_SESSION_COOKIE,
        raw_token,
        httponly=True,
        secure=secure_cookie,
        samesite="strict",
        max_age=_SESSION_HOURS * 3600,
        path="/",
    )
    response.set_cookie(
        ADMIN_CSRF_COOKIE,
        csrf_tok,
        httponly=False,
        secure=secure_cookie,
        samesite="strict",
        max_age=_SESSION_HOURS * 3600,
        path="/",
    )
    return {"admin_id": str(admin.id), "role": admin.role, "email": admin.email}


@router.post("/auth/logout")
async def admin_logout(
    response: Response,
    ctx: AdminContext = Depends(get_admin_session),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, str]:
    ts = _utcnow()
    ctx.session.revoked_at = ts
    ctx.session.updated_at = ts
    record_admin_audit(
        db,
        admin_user_id=ctx.admin.id,
        role=ctx.admin.role,
        action="auth.logout",
        target_type="admin_session",
        target_id=str(ctx.session.id),
        ip=ctx.ip,
        ua=ctx.ua,
        now=ts,
    )
    await db.commit()
    response.delete_cookie(ADMIN_SESSION_COOKIE)
    response.delete_cookie(ADMIN_CSRF_COOKIE)
    return {"status": "logged_out"}


@router.get("/auth/me")
async def admin_me(ctx: AdminContext = Depends(get_admin_session)) -> dict[str, Any]:  # noqa: B008
    return {
        "admin_id": str(ctx.admin.id),
        "role": ctx.admin.role,
        "email": ctx.admin.email,
        "support_business_id": str(ctx.admin.support_business_id) if ctx.admin.support_business_id else None,
        "support_access_expires_at": (
            ctx.admin.support_access_expires_at.isoformat() if ctx.admin.support_access_expires_at else None
        ),
    }


# --- Board 1: Overview ---
@router.get("/overview")
async def admin_overview(
    _ctx: AdminContext = Depends(require_super_admin_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    users_count = int((await db.scalar(select(func.count()).select_from(User))) or 0)
    open_tickets = int(
        (await db.scalar(select(func.count()).select_from(Ticket).where(Ticket.status == "open"))) or 0
    )
    active_subs = int(
        (await db.scalar(select(func.count()).select_from(Subscription).where(Subscription.status == "active"))) or 0
    )
    return {"users_count": users_count, "open_tickets": open_tickets, "active_subscriptions": active_subs}


# --- Board 2 & 3: AI control + AI usage ---
@router.get("/ai")
async def admin_ai_control(
    _ctx: AdminContext = Depends(require_super_admin_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    s = get_settings()
    key_map = {"openai": s.openai_api_key, "gemini": s.gemini_api_key, "claude": s.anthropic_api_key}
    rows = {r.provider: r.enabled for r in (await db.scalars(select(AiProviderSetting))).all()}
    providers = []
    for name in ("openai", "gemini", "claude"):
        kset, last4 = mask_api_key(key_map[name])
        providers.append({"provider": name, "enabled": rows.get(name, False), "key_set": kset, "key_last4": last4})
    routes = [
        {
            "task": r.task,
            "provider_order": r.provider_order_json,
            "enabled": r.enabled,
            "max_cost_micro_per_call": r.max_cost_micro_per_call,
        }
        for r in (await db.scalars(select(AiRoute).order_by(AiRoute.task.asc()).limit(50))).all()
    ]
    flag = (await db.scalars(select(FeatureFlag).where(FeatureFlag.key == "ai_global"))).first()
    return {
        "global_enabled": bool(flag.enabled) if flag is not None else s.ai_global_enabled,
        "providers": providers,
        "routes": routes,
    }


@router.post("/ai/global")
async def admin_toggle_ai_global(
    body: ReasonToggleBody,
    ctx: AdminContext = Depends(require_super_admin_write),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    reason = body.reason if not body.enabled else (body.reason or "Enabled AI gateway")
    record_admin_audit(
        db,
        admin_user_id=ctx.admin.id,
        role=ctx.admin.role,
        action="ai.global.toggle",
        target_type="feature_flag",
        target_id="ai_global",
        reason=reason,
        payload={"enabled": body.enabled},
        ip=ctx.ip,
        ua=ctx.ua,
    )
    flag = (await db.scalars(select(FeatureFlag).where(FeatureFlag.key == "ai_global"))).first()
    if flag is None:
        flag = FeatureFlag(key="ai_global", enabled=body.enabled, description="Global AI switch", updated_by=ctx.admin.id)
        db.add(flag)
    else:
        flag.enabled = body.enabled
        flag.updated_by = ctx.admin.id
    await db.commit()
    return {"key": "ai_global", "enabled": flag.enabled}


@router.post("/ai/providers/{provider}")
async def admin_toggle_provider(
    provider: Literal["openai", "gemini", "claude"],
    body: ReasonToggleBody,
    ctx: AdminContext = Depends(require_super_admin_write),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    row = (await db.scalars(select(AiProviderSetting).where(AiProviderSetting.provider == provider))).first()
    if row is None:
        row = AiProviderSetting(provider=provider, enabled=body.enabled, updated_by=ctx.admin.user_id)
        db.add(row)
    else:
        row.enabled = body.enabled
        row.updated_by = ctx.admin.user_id
    record_admin_audit(
        db,
        admin_user_id=ctx.admin.id,
        role=ctx.admin.role,
        action="ai.provider.toggle",
        target_type="ai_provider",
        target_id=provider,
        reason=body.reason,
        payload={"enabled": body.enabled},
        ip=ctx.ip,
        ua=ctx.ua,
    )
    await db.commit()
    return {"provider": provider, "enabled": row.enabled}


@router.post("/ai/providers/{provider}/test")
async def admin_test_provider(
    provider: Literal["openai", "gemini", "claude"],
    ctx: AdminContext = Depends(require_super_admin_write),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    s = get_settings()
    adapters = build_default_llm_adapters(s)
    ok = provider in adapters
    record_admin_audit(
        db,
        admin_user_id=ctx.admin.id,
        role=ctx.admin.role,
        action="ai.provider.test",
        target_type="ai_provider",
        target_id=provider,
        payload={"configured": ok},
        ip=ctx.ip,
        ua=ctx.ua,
    )
    await db.commit()
    return {"provider": provider, "ok": ok, "detail": "Key configured in env" if ok else "No API key set in env"}


@router.put("/ai/routes/{task}")
async def admin_update_route(
    task: str,
    body: RouteEditBody,
    ctx: AdminContext = Depends(require_super_admin_write),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    row = (await db.scalars(select(AiRoute).where(AiRoute.task == task))).first()
    if row is None:
        row = AiRoute(
            id=new_uuid7(),
            task=task,
            provider_order_json=list(body.provider_order),
            enabled=body.enabled,
            max_cost_micro_per_call=body.max_cost_micro_per_call,
            updated_by=ctx.admin.user_id,
        )
        db.add(row)
    else:
        row.provider_order_json = list(body.provider_order)
        row.enabled = body.enabled
        row.max_cost_micro_per_call = body.max_cost_micro_per_call
        row.updated_by = ctx.admin.user_id
    record_admin_audit(
        db,
        admin_user_id=ctx.admin.id,
        role=ctx.admin.role,
        action="ai.route.update",
        target_type="ai_route",
        target_id=task,
        reason=body.reason,
        payload={"provider_order": list(body.provider_order), "enabled": body.enabled},
        ip=ctx.ip,
        ua=ctx.ua,
    )
    await db.commit()
    return {"task": task, "provider_order": list(body.provider_order), "enabled": body.enabled}


@router.get("/ai/usage")
async def admin_ai_usage(
    limit: int = Query(default=20, ge=1, le=50),
    _ctx: AdminContext = Depends(require_super_admin_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    rows = list(
        (await db.scalars(select(AiUsage).order_by(AiUsage.created_at.desc()).limit(limit))).all()
    )
    return {
        "items": [
            {
                "id": str(r.id),
                "task": r.task,
                "provider": r.provider,
                "tokens_in": r.tokens_in,
                "tokens_out": r.tokens_out,
                "cost_micro": r.cost_micro,
                "cache_hit": r.cache_hit,
                "status": r.status,
                "created_at": r.created_at.isoformat(),
            }
            for r in rows
        ]
    }


# --- Board 4 & 5: Users and businesses (phone masked in lists, logged on profile view) ---
@router.get("/users")
async def admin_list_users(
    limit: int = Query(default=20, ge=1, le=50),
    ctx: AdminContext = Depends(require_support_or_super_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    users = list((await db.scalars(select(User).order_by(User.created_at.desc()).limit(limit))).all())
    items = []
    for u in users:
        biz_count = int(
            (await db.scalar(select(func.count()).select_from(Business).where(Business.owner_user_id == u.id))) or 0
        )
        items.append(
            {
                "id": str(u.id),
                "name": f"{u.first_name or ''} {u.last_name or ''}".strip() or "-",
                "phone_masked": mask_phone_e164(u.phone_e164),
                "businesses_count": biz_count,
                "status": u.status,
                "last_active_at": u.last_active_at.isoformat() if u.last_active_at else None,
            }
        )
    if ctx.admin.role == "support" and ctx.admin.support_business_id:
        biz = (await db.scalars(select(Business).where(Business.id == ctx.admin.support_business_id))).first()
        items = [i for i in items if biz is not None and i["id"] == str(biz.owner_user_id)]
    return {"items": items}


@router.get("/users/{user_id}")
async def admin_user_profile(
    user_id: uuid.UUID,
    ctx: AdminContext = Depends(require_support_or_super_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    user = (await db.scalars(select(User).where(User.id == user_id))).first()
    if user is None:
        raise AppError(404, "user_not_found", "User not found.")
    if ctx.admin.role == "support":
        if not ctx.admin.support_business_id:
            raise AppError(403, "support_scope_missing", "Support admin has no assigned shop.")
        allowed_biz = (
            await db.scalars(
                select(Business).where(
                    Business.id == ctx.admin.support_business_id,
                    Business.owner_user_id == user.id,
                )
            )
        ).first()
        if allowed_biz is None:
            raise AppError(403, "support_scope_denied", "Access restricted to your assigned shop.")

    record_admin_audit(
        db,
        admin_user_id=ctx.admin.id,
        role=ctx.admin.role,
        action="user.phone_viewed",
        target_type="user",
        target_id=str(user.id),
        ip=ctx.ip,
        ua=ctx.ua,
    )
    await db.commit()
    tickets = list((await db.scalars(select(Ticket).where(Ticket.user_id == user.id).limit(20))).all())
    return {
        "id": str(user.id),
        "first_name": user.first_name,
        "last_name": user.last_name,
        "email": user.email,
        "phone_e164": user.phone_e164,
        "status": user.status,
        "last_active_at": user.last_active_at.isoformat() if user.last_active_at else None,
        "tickets_count": len(tickets),
    }


@router.post("/users/{user_id}/suspend")
async def admin_suspend_user(
    user_id: uuid.UUID,
    body: ReasonOnlyBody,
    ctx: AdminContext = Depends(require_super_admin_write),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    user = (await db.scalars(select(User).where(User.id == user_id))).first()
    if user is None:
        raise AppError(404, "user_not_found", "User not found.")
    ts = _utcnow()
    user.status = "suspended"
    user.updated_at = ts
    rev = await db.execute(
        update(RefreshToken)
        .where(RefreshToken.user_id == user.id, RefreshToken.revoked_at.is_(None))
        .values(revoked_at=ts, updated_at=ts)
    )
    await db.execute(delete(DevicePushToken).where(DevicePushToken.user_id == user.id))
    record_admin_audit(
        db,
        admin_user_id=ctx.admin.id,
        role=ctx.admin.role,
        action="user.suspend",
        target_type="user",
        target_id=str(user.id),
        reason=body.reason,
        payload={"revoked_sessions": int(getattr(rev, "rowcount", 0) or 0)},
        ip=ctx.ip,
        ua=ctx.ua,
    )
    await db.commit()
    return {
        "id": str(user.id),
        "status": user.status,
        "revoked_sessions": int(getattr(rev, "rowcount", 0) or 0),
    }


# --- Board 6: Subscriptions ---
@router.get("/subscriptions")
async def admin_list_subscriptions(
    limit: int = Query(default=20, ge=1, le=50),
    _ctx: AdminContext = Depends(require_super_admin_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    rows = list(
        (await db.scalars(select(Subscription).order_by(Subscription.created_at.desc()).limit(limit))).all()
    )
    return {
        "items": [
            {
                "id": str(s.id),
                "business_id": str(s.business_id),
                "status": s.status,
                "period_end": s.period_end.isoformat(),
            }
            for s in rows
        ]
    }


@router.post("/subscriptions/{sub_id}/refund")
async def admin_refund_subscription(
    sub_id: uuid.UUID,
    body: ReasonOnlyBody,
    ctx: AdminContext = Depends(require_super_admin_write),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    record_admin_audit(
        db,
        admin_user_id=ctx.admin.id,
        role=ctx.admin.role,
        action="subscription.refund",
        target_type="subscription",
        target_id=str(sub_id),
        reason=body.reason,
        ip=ctx.ip,
        ua=ctx.ua,
    )
    await db.commit()
    return {"id": str(sub_id), "status": "refund_recorded"}


@router.post("/subscriptions/{sub_id}/change-plan")
async def admin_change_subscription_plan(
    sub_id: uuid.UUID,
    body: PlanChangeBody,
    ctx: AdminContext = Depends(require_super_admin_write),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    sub = (await db.scalars(select(Subscription).where(Subscription.id == sub_id))).first()
    plan = (await db.scalars(select(Plan).where(Plan.code == body.plan_code))).first()
    if sub is None or plan is None:
        raise AppError(404, "not_found", "Subscription or plan not found.")
    sub.plan_id = plan.id
    record_admin_audit(
        db,
        admin_user_id=ctx.admin.id,
        role=ctx.admin.role,
        action="subscription.plan_change",
        target_type="subscription",
        target_id=str(sub.id),
        reason=body.reason,
        payload={"plan_code": body.plan_code},
        ip=ctx.ip,
        ua=ctx.ua,
    )
    await db.commit()
    return {"id": str(sub.id), "plan_code": plan.code}


# --- Board 7: Tickets ---
@router.get("/tickets/sections")
async def admin_ticket_sections(
    _ctx: AdminContext = Depends(require_support_or_super_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    rows = list((await db.scalars(select(TicketSection).order_by(TicketSection.code.asc()).limit(50))).all())
    return {
        "items": [
            {"code": r.code, "label": r.label, "first_reply_goal_minutes": r.first_reply_goal_minutes}
            for r in rows
        ]
    }


@router.get("/tickets")
async def admin_list_tickets(
    limit: int = Query(default=20, ge=1, le=50),
    status: str | None = Query(default=None),
    ctx: AdminContext = Depends(require_support_or_super_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    stmt = select(Ticket)
    if status:
        stmt = stmt.where(Ticket.status == status)
    if ctx.admin.role == "support" and ctx.admin.support_business_id:
        stmt = stmt.where(Ticket.target_business_id == ctx.admin.support_business_id)
    rows = list((await db.scalars(stmt.order_by(Ticket.created_at.desc()).limit(limit))).all())
    return {
        "items": [
            {
                "id": str(t.id),
                "user_id": str(t.user_id),
                "section_code": t.section_code,
                "subject": t.subject,
                "status": t.status,
                "first_reply_due_at": t.first_reply_due_at.isoformat(),
                "rating": t.rating,
            }
            for t in rows
        ]
    }


@router.get("/tickets/{ticket_id}")
async def admin_ticket_detail(
    ticket_id: uuid.UUID,
    ctx: AdminContext = Depends(require_support_or_super_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    ticket = (await db.scalars(select(Ticket).where(Ticket.id == ticket_id))).first()
    if ticket is None:
        raise AppError(404, "ticket_not_found", "Ticket not found.")
    if ctx.admin.role == "support" and ctx.admin.support_business_id:
        if ticket.target_business_id != ctx.admin.support_business_id:
            raise AppError(403, "support_scope_denied", "Ticket outside assigned shop.")
    msgs = list(
        (
            await db.scalars(
                select(TicketMessage)
                .where(TicketMessage.ticket_id == ticket.id)
                .order_by(TicketMessage.created_at.asc())
            )
        ).all()
    )
    return {
        "id": str(ticket.id),
        "user_id": str(ticket.user_id),
        "subject": ticket.subject,
        "status": ticket.status,
        "context": ticket.context_json,
        "messages": [
            {
                "id": str(m.id),
                "sender_type": m.sender_type,
                "body": m.body,
                "is_internal": m.is_internal,
                "created_at": m.created_at.isoformat(),
            }
            for m in msgs
        ],
    }


@router.post("/tickets/{ticket_id}/replies", status_code=201)
async def admin_reply_ticket(
    ticket_id: uuid.UUID,
    body: AdminTicketReplyBody,
    ctx: AdminContext = Depends(require_super_admin_write),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    ticket = (await db.scalars(select(Ticket).where(Ticket.id == ticket_id))).first()
    if ticket is None:
        raise AppError(404, "ticket_not_found", "Ticket not found.")
    ts = _utcnow()
    msg = TicketMessage(
        id=new_uuid7(),
        ticket_id=ticket.id,
        sender_type="admin",
        sender_id=ctx.admin.id,
        body=body.body.strip(),
        is_internal=body.is_internal,
        created_at=ts,
        updated_at=ts,
    )
    db.add(msg)
    if not body.is_internal:
        ticket.status = "waiting_on_user"
        ticket.customer_unread = True
        if ticket.first_replied_at is None:
            ticket.first_replied_at = ts
    ticket.updated_at = ts
    record_admin_audit(
        db,
        admin_user_id=ctx.admin.id,
        role=ctx.admin.role,
        action="ticket.internal_note" if body.is_internal else "ticket.reply",
        target_type="ticket",
        target_id=str(ticket.id),
        payload={"is_internal": body.is_internal},
        ip=ctx.ip,
        ua=ctx.ua,
        now=ts,
    )
    await db.commit()
    return {"id": str(msg.id), "status": ticket.status, "is_internal": msg.is_internal}


@router.post("/tickets/{ticket_id}/resolve")
async def admin_resolve_ticket(
    ticket_id: uuid.UUID,
    ctx: AdminContext = Depends(require_super_admin_write),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    ticket = (await db.scalars(select(Ticket).where(Ticket.id == ticket_id))).first()
    if ticket is None:
        raise AppError(404, "ticket_not_found", "Ticket not found.")
    ts = _utcnow()
    ticket.status = "resolved"
    ticket.resolved_at = ts
    ticket.customer_unread = True
    record_admin_audit(
        db,
        admin_user_id=ctx.admin.id,
        role=ctx.admin.role,
        action="ticket.resolve",
        target_type="ticket",
        target_id=str(ticket.id),
        ip=ctx.ip,
        ua=ctx.ua,
        now=ts,
    )
    await db.commit()
    return {"id": str(ticket.id), "status": ticket.status}


# --- Board 8, 9, 10, 11, 12, 13 ---
@router.get("/jobs")
async def admin_list_jobs(
    limit: int = Query(default=20, ge=1, le=50),
    _ctx: AdminContext = Depends(require_engineer_or_super_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    rows = list((await db.scalars(select(RenderJob).order_by(RenderJob.created_at.desc()).limit(limit))).all())
    return {
        "items": [
            {
                "id": str(j.id),
                "state": j.state,
                "progress_pct": j.progress_pct,
                "stage": j.stage,
                "error_code": j.error_code,
            }
            for j in rows
        ]
    }


@router.get("/plans")
async def admin_list_plans(
    _ctx: AdminContext = Depends(require_super_admin_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    rows = list((await db.scalars(select(Plan).order_by(Plan.code.asc()).limit(50))).all())
    return {
        "items": [
            {
                "code": p.code,
                "monthly_videos": p.monthly_videos,
                "watermark_free": p.watermark_free,
                "max_minutes_per_video": p.max_minutes_per_video,
            }
            for p in rows
        ]
    }


@router.put("/plans/{code}")
async def admin_update_plan(
    code: str,
    body: PlanUpdateBody,
    ctx: AdminContext = Depends(require_super_admin_write),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    plan = (await db.scalars(select(Plan).where(Plan.code == code))).first()
    if plan is None:
        raise AppError(404, "plan_not_found", "Plan not found.")
    plan.monthly_videos = body.monthly_videos
    plan.watermark_free = body.watermark_free
    plan.max_minutes_per_video = body.max_minutes_per_video
    record_admin_audit(
        db,
        admin_user_id=ctx.admin.id,
        role=ctx.admin.role,
        action="plan.update",
        target_type="plan",
        target_id=code,
        reason=body.reason,
        payload=body.model_dump(mode="json", exclude={"reason"}),
        ip=ctx.ip,
        ua=ctx.ua,
    )
    await db.commit()
    return {"code": plan.code, "monthly_videos": plan.monthly_videos, "watermark_free": plan.watermark_free}


@router.get("/policy-rules")
async def admin_list_policy_rules(
    limit: int = Query(default=20, ge=1, le=50),
    _ctx: AdminContext = Depends(require_super_admin_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    rows = list((await db.scalars(select(PolicyRule).order_by(PolicyRule.code.asc()).limit(limit))).all())
    return {
        "items": [
            {
                "id": str(r.id),
                "code": r.code,
                "category": r.category,
                "severity": r.severity,
                "title": r.title,
                "active": r.active,
            }
            for r in rows
        ]
    }


@router.post("/policy-rules", status_code=201)
async def admin_create_policy_rule(
    body: PolicyRuleBody,
    ctx: AdminContext = Depends(require_super_admin_write),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    rule = PolicyRule(
        id=new_uuid7(),
        code=body.code,
        category=body.category,
        severity=body.severity,
        title=body.title,
        message=body.message,
        suggestion=body.suggestion,
        pattern=body.pattern,
        active=body.active,
    )
    db.add(rule)
    record_admin_audit(
        db,
        admin_user_id=ctx.admin.id,
        role=ctx.admin.role,
        action="policy_rule.create",
        target_type="policy_rule",
        target_id=body.code,
        ip=ctx.ip,
        ua=ctx.ua,
    )
    await db.commit()
    return {"id": str(rule.id), "code": rule.code}


@router.get("/audit-log")
async def admin_list_audit_log(
    limit: int = Query(default=20, ge=1, le=50),
    _ctx: AdminContext = Depends(require_engineer_or_super_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    rows = list(
        (await db.scalars(select(AdminAuditLog).order_by(AdminAuditLog.created_at.desc()).limit(limit))).all()
    )
    return {
        "items": [
            {
                "id": str(r.id),
                "admin_user_id": str(r.admin_user_id),
                "role": r.role,
                "action": r.action,
                "target_type": r.target_type,
                "target_id": r.target_id,
                "reason": r.reason,
                "created_at": r.created_at.isoformat(),
            }
            for r in rows
        ]
    }


@router.get("/system-health")
async def admin_system_health(
    _ctx: AdminContext = Depends(require_engineer_or_super_read),  # noqa: B008
) -> dict[str, Any]:
    s = get_settings()
    return {"status": "ok", "env": s.app_env, "storage_driver": s.storage_driver}


@router.get("/settings")
async def admin_get_settings(
    _ctx: AdminContext = Depends(require_super_admin_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    flags = list((await db.scalars(select(FeatureFlag).order_by(FeatureFlag.key.asc()).limit(50))).all())
    return {
        "flags": [
            {"key": f.key, "enabled": f.enabled, "description": f.description}
            for f in flags
        ]
    }


@router.put("/settings/flags/{key}")
async def admin_set_flag(
    key: str,
    body: ReasonToggleBody,
    ctx: AdminContext = Depends(require_super_admin_write),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    action = "ai.global.toggle" if key == "ai_global" else "settings.flag.update"
    reason = body.reason if (key == "ai_global" and not body.enabled) else (body.reason or "Flag updated")
    record_admin_audit(
        db,
        admin_user_id=ctx.admin.id,
        role=ctx.admin.role,
        action=action,
        target_type="feature_flag",
        target_id=key,
        reason=reason,
        payload={"enabled": body.enabled},
        ip=ctx.ip,
        ua=ctx.ua,
    )
    flag = (await db.scalars(select(FeatureFlag).where(FeatureFlag.key == key))).first()
    if flag is None:
        flag = FeatureFlag(key=key, enabled=body.enabled, description="", updated_by=ctx.admin.id)
        db.add(flag)
    else:
        flag.enabled = body.enabled
        flag.updated_by = ctx.admin.id
    await db.commit()
    return {"key": flag.key, "enabled": flag.enabled}


def _mask_email(addr: str) -> str:
    local, _, domain = addr.partition("@")
    if not domain:
        return "***"
    prefix = local[:2] if len(local) > 2 else local[:1]
    return f"{prefix}***@{domain}"


@router.get("/waitlist")
async def admin_list_waitlist(
    limit: int = Query(default=20, ge=1, le=50),
    offset: int = Query(default=0, ge=0),
    _ctx: AdminContext = Depends(require_super_admin_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> dict[str, Any]:
    total = int((await db.scalar(select(func.count()).select_from(WaitlistEntry))) or 0)
    rows = list(
        (
            await db.scalars(
                select(WaitlistEntry)
                .order_by(WaitlistEntry.created_at.desc())
                .offset(offset)
                .limit(limit)
            )
        ).all()
    )
    return {
        "total": total,
        "items": [
            {
                "id": str(r.id),
                "contact_type": r.contact_type,
                "contact_masked": (
                    mask_phone_e164(r.contact_value)
                    if r.contact_type == "phone"
                    else _mask_email(r.contact_value)
                ),
                "business_name": r.business_name,
                "language": r.language,
                "consent_accepted": r.consent_accepted,
                "consent_text_version": r.consent_text_version,
                "source_path": r.source_path,
                "created_at": r.created_at.isoformat(),
            }
            for r in rows
        ],
    }


@router.get("/waitlist/export.csv")
async def admin_export_waitlist_csv(
    ctx: AdminContext = Depends(require_super_admin_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> Response:
    import csv
    import io

    rows = list(
        (
            await db.scalars(
                select(WaitlistEntry).order_by(WaitlistEntry.created_at.desc()).limit(5000)
            )
        ).all()
    )
    record_admin_audit(
        db,
        admin_user_id=ctx.admin.id,
        role=ctx.admin.role,
        action="waitlist.exported_csv",
        target_type="waitlist",
        target_id="all",
        reason="Admin exported waitlist CSV",
        payload={"row_count": len(rows)},
        ip=ctx.ip,
        ua=ctx.ua,
    )
    await db.commit()

    buf = io.StringIO()
    writer = csv.writer(buf)
    writer.writerow(
        ["id", "contact_type", "contact_value", "business_name", "language", "consent_version", "source_path", "created_at"]
    )
    for r in rows:
        writer.writerow(
            [
                str(r.id),
                r.contact_type,
                r.contact_value,
                r.business_name or "",
                r.language,
                r.consent_text_version,
                r.source_path or "",
                r.created_at.isoformat(),
            ]
        )
    return Response(
        content=buf.getvalue(),
        media_type="text/csv; charset=utf-8",
        headers={
            "Content-Disposition": 'attachment; filename="reelvani-waitlist.csv"',
            "Cache-Control": "no-store",
        },
    )
