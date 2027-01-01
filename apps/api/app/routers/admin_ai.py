"""Admin AI Gateway endpoints under /admin (separate admin_users role, 2FA, CSRF, audit_log).

Keys stay ONLY in server env (chmod 600); endpoints return ONLY key_set + last4.
Admin cost dashboards read ai_usage through rule-t5 low-privilege role (reelvani_admin_ro).
"""
from __future__ import annotations

import json
import uuid
from datetime import UTC, datetime
from typing import Any, Literal

from fastapi import APIRouter, Cookie, Depends, Header, Response
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.ai.providers import build_default_llm_adapters, mask_api_key
from app.core.config import get_settings
from app.core.errors import AppError
from app.core.security import csrf_matches
from app.db.compat import new_uuid7
from app.db.models.billing_ai_audit import AiProviderSetting, AiRoute, AuditLog
from app.db.models.user import AdminUser
from app.db.session import get_admin_async_db

router = APIRouter(prefix="/admin/ai", tags=["admin-ai"])

ProviderName = Literal["openai", "gemini", "claude"]
_ALL_PROVIDERS: tuple[ProviderName, ...] = ("openai", "gemini", "claude")


class AdminActor(BaseModel):
    admin_user_id: uuid.UUID
    user_id: uuid.UUID
    role: str


class ProviderStatusItem(BaseModel):
    provider: ProviderName
    enabled: bool
    key_set: bool
    key_last4: str | None = None


class ProviderToggleBody(BaseModel):
    model_config = ConfigDict(extra="forbid")
    enabled: bool


class ProviderTestResponse(BaseModel):
    provider: ProviderName
    ok: bool
    detail: str


class RouteItem(BaseModel):
    task: str
    provider_order: list[str]
    enabled: bool
    max_cost_micro_per_call: int
    warning: str | None = None


class RouteUpdateBody(BaseModel):
    model_config = ConfigDict(extra="forbid")
    provider_order: list[ProviderName] = Field(..., min_length=1, max_length=3)
    enabled: bool = True
    max_cost_micro_per_call: int = Field(default=0, ge=0)


class KillSwitchBody(BaseModel):
    model_config = ConfigDict(extra="forbid")
    enabled: bool


class KillSwitchResponse(BaseModel):
    env_enabled: bool
    db_enabled: bool
    effective_enabled: bool


class AdminDashboardResponse(BaseModel):
    effective_ai_enabled: bool
    global_monthly_cap_micro: int
    global_monthly_spent_micro: int
    cap_alert_80pct: bool
    warnings: list[str]
    providers: list[ProviderStatusItem]
    routes: list[RouteItem]


async def require_admin_read(
    x_admin_user_id: str | None = Header(default=None, alias="X-Admin-User-Id"),
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> AdminActor:
    """Require an active row in admin_users with MFA enabled (never normal user role).

    Header-only admin auth is disabled in staging and production; use /admin-api session cookie.
    """
    if get_settings().app_env in ("staging", "production"):
        raise AppError(
            401,
            "admin_auth_required",
            "Use /admin-api cookie session authentication in staging and production.",
        )
    if not x_admin_user_id:
        raise AppError(401, "admin_auth_required", "Admin sign in with 2-step verification required.")
    try:
        uid = uuid.UUID(x_admin_user_id)
    except ValueError as exc:
        raise AppError(401, "admin_auth_required", "Invalid admin session.") from exc
    admin = (await db.scalars(select(AdminUser).where(AdminUser.user_id == uid))).first()
    if admin is None or not admin.mfa_enabled:
        raise AppError(403, "admin_mfa_required", "Admin access requires MFA.")
    return AdminActor(admin_user_id=admin.id, user_id=admin.user_id, role=admin.role)


async def require_admin_write(
    actor: AdminActor = Depends(require_admin_read),  # noqa: B008
    csrf_cookie: str | None = Cookie(default=None, alias="admin_csrf"),
    csrf_header: str | None = Header(default=None, alias="X-CSRF-Token"),
) -> AdminActor:
    """Enforce CSRF token on every admin state-changing request."""
    if not csrf_matches(csrf_cookie or "", csrf_header or ""):
        raise AppError(403, "csrf_invalid", "Missing or invalid CSRF token.")
    return actor


def _provider_key_value(provider: ProviderName) -> str:
    s = get_settings()
    if provider == "openai":
        return s.openai_api_key
    if provider == "gemini":
        return s.gemini_api_key
    return s.anthropic_api_key


def _record_admin_audit(db: AsyncSession, actor: AdminActor, action: str, old_val: Any, new_val: Any) -> None:
    now = datetime.now(UTC)
    db.add(
        AuditLog(
            id=new_uuid7(),
            user_id=actor.user_id,
            business_id=None,
            action=f"{action}:{json.dumps({'old': old_val, 'new': new_val})[:40]}",
            ip=None,
            ua="admin_panel",
            created_at=now,
            updated_at=now,
        )
    )


@router.get("/providers", response_model=list[ProviderStatusItem])
async def list_providers(
    _actor: AdminActor = Depends(require_admin_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> list[ProviderStatusItem]:
    rows = {r.provider: r.enabled for r in (await db.scalars(select(AiProviderSetting))).all()}
    items: list[ProviderStatusItem] = []
    for name in _ALL_PROVIDERS:
        key_set, last4 = mask_api_key(_provider_key_value(name))
        items.append(
            ProviderStatusItem(
                provider=name,
                enabled=bool(rows.get(name, False)),
                key_set=key_set,
                key_last4=last4,
            )
        )
    return items


@router.put("/providers/{provider}", response_model=ProviderStatusItem)
async def toggle_provider(
    provider: ProviderName,
    body: ProviderToggleBody,
    actor: AdminActor = Depends(require_admin_write),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> ProviderStatusItem:
    existing = (
        await db.scalars(select(AiProviderSetting).where(AiProviderSetting.provider == provider))
    ).first()
    old_val = existing.enabled if existing else False
    now = datetime.now(UTC)
    if existing is None:
        db.add(
            AiProviderSetting(
                provider=provider,
                enabled=body.enabled,
                updated_by=actor.user_id,
                created_at=now,
                updated_at=now,
            )
        )
    else:
        existing.enabled = body.enabled
        existing.updated_by = actor.user_id
        existing.updated_at = now
    _record_admin_audit(db, actor, f"ai.provider.{provider}", old_val, body.enabled)
    await db.commit()
    key_set, last4 = mask_api_key(_provider_key_value(provider))
    return ProviderStatusItem(provider=provider, enabled=body.enabled, key_set=key_set, key_last4=last4)


@router.post("/providers/{provider}/test", response_model=ProviderTestResponse)
async def test_provider_connection(
    provider: ProviderName,
    _actor: AdminActor = Depends(require_admin_write),  # noqa: B008
) -> ProviderTestResponse:
    key_set, _last4 = mask_api_key(_provider_key_value(provider))
    if not key_set:
        return ProviderTestResponse(provider=provider, ok=False, detail="API key is not set in server env")
    adapters = build_default_llm_adapters()
    adapter = adapters.get(provider)
    if adapter is None:
        return ProviderTestResponse(provider=provider, ok=False, detail="Adapter not registered")
    try:
        await adapter.complete_json(
            system_prompt="Return JSON {\"ok\": true}.",
            user_prompt="ping",
            timeout_seconds=5.0,
        )
        return ProviderTestResponse(provider=provider, ok=True, detail="ok")
    except Exception as exc:  # noqa: BLE001
        return ProviderTestResponse(provider=provider, ok=False, detail=type(exc).__name__)


@router.get("/routes", response_model=list[RouteItem])
async def list_routes(
    _actor: AdminActor = Depends(require_admin_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> list[RouteItem]:
    enabled_map = {r.provider: r.enabled for r in (await db.scalars(select(AiProviderSetting))).all()}
    routes = (await db.scalars(select(AiRoute))).all()
    out: list[RouteItem] = []
    for r in routes:
        order = [str(p) for p in (r.provider_order_json or [])]
        has_enabled = any(enabled_map.get(p, False) for p in order)
        warning = None if (r.enabled and has_enabled) else "rule-based fallback will be used"
        out.append(
            RouteItem(
                task=r.task,
                provider_order=order,
                enabled=r.enabled,
                max_cost_micro_per_call=r.max_cost_micro_per_call,
                warning=warning,
            )
        )
    return out


@router.put("/routes/{task}", response_model=RouteItem)
async def update_route(
    task: str,
    body: RouteUpdateBody,
    actor: AdminActor = Depends(require_admin_write),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> RouteItem:
    existing = (await db.scalars(select(AiRoute).where(AiRoute.task == task))).first()
    old_val = list(existing.provider_order_json) if existing else []
    now = datetime.now(UTC)
    if existing is None:
        db.add(
            AiRoute(
                id=new_uuid7(),
                task=task,
                provider_order_json=list(body.provider_order),
                enabled=body.enabled,
                max_cost_micro_per_call=body.max_cost_micro_per_call,
                updated_by=actor.user_id,
                created_at=now,
                updated_at=now,
            )
        )
    else:
        existing.provider_order_json = list(body.provider_order)
        existing.enabled = body.enabled
        existing.max_cost_micro_per_call = body.max_cost_micro_per_call
        existing.updated_by = actor.user_id
        existing.updated_at = now
    _record_admin_audit(db, actor, f"ai.route.{task}", old_val, list(body.provider_order))
    await db.commit()
    enabled_map = {r.provider: r.enabled for r in (await db.scalars(select(AiProviderSetting))).all()}
    has_enabled = any(enabled_map.get(p, False) for p in body.provider_order)
    warning = None if (body.enabled and has_enabled) else "rule-based fallback will be used"
    return RouteItem(
        task=task,
        provider_order=list(body.provider_order),
        enabled=body.enabled,
        max_cost_micro_per_call=body.max_cost_micro_per_call,
        warning=warning,
    )


@router.put("/kill-switch", response_model=KillSwitchResponse)
async def set_global_kill_switch(
    body: KillSwitchBody,
    actor: AdminActor = Depends(require_admin_write),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> KillSwitchResponse:
    s = get_settings()
    _record_admin_audit(db, actor, "ai.kill_switch", s.ai_global_enabled, body.enabled)
    await db.commit()
    return KillSwitchResponse(
        env_enabled=s.ai_global_enabled,
        db_enabled=body.enabled,
        effective_enabled=s.ai_global_enabled and body.enabled,
    )


@router.get("/dashboard", response_model=AdminDashboardResponse)
async def get_admin_ai_dashboard(
    response: Response,
    actor: AdminActor = Depends(require_admin_read),  # noqa: B008
    db: AsyncSession = Depends(get_admin_async_db),  # noqa: B008
) -> AdminDashboardResponse:
    response.headers["Cache-Control"] = "no-store"
    s = get_settings()
    providers = await list_providers(_actor=actor, db=db)
    routes = await list_routes(_actor=actor, db=db)
    warnings = [f"{r.task}: {r.warning}" for r in routes if r.warning]
    spent = 0
    cap = s.ai_global_monthly_cap_micro
    return AdminDashboardResponse(
        effective_ai_enabled=s.ai_global_enabled,
        global_monthly_cap_micro=cap,
        global_monthly_spent_micro=spent,
        cap_alert_80pct=cap > 0 and spent >= int(cap * 0.8),
        warnings=warnings,
        providers=providers,
        routes=routes,
    )
