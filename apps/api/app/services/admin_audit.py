"""Single atomic admin audit helper and phone masking utility."""
from __future__ import annotations

import uuid
from datetime import UTC, datetime
from typing import Any

from sqlalchemy.ext.asyncio import AsyncSession

from app.core.errors import AppError
from app.db.compat import new_uuid7
from app.db.models.admin_support import AdminAuditLog

RISKY_ADMIN_ACTIONS: frozenset[str] = frozenset(
    {
        "ai.global.toggle",
        "user.suspend",
        "subscription.refund",
        "subscription.plan_change",
        "plan.update",
        "ticket.close",
    }
)


def mask_phone_e164(phone: str | None) -> str:
    """Return masked phone for list views (e.g. +91 ***** 3210)."""
    if not phone:
        return "-"
    cleaned = phone.strip()
    if len(cleaned) <= 4:
        return "*" * len(cleaned)
    prefix = cleaned[:3] if cleaned.startswith("+") else ""
    last4 = cleaned[-4:]
    return f"{prefix} ***** {last4}".strip()


def record_admin_audit(
    db: AsyncSession,
    *,
    admin_user_id: uuid.UUID,
    role: str,
    action: str,
    target_type: str,
    target_id: str,
    reason: str | None = None,
    payload: dict[str, Any] | None = None,
    ip: str | None = None,
    ua: str | None = None,
    now: datetime | None = None,
) -> AdminAuditLog:
    """Stage an immutable admin_audit_log row in the SAME transaction as the write.

    Risky actions MUST supply a non-empty typed reason (422 otherwise).
    """
    cleaned_reason = (reason or "").strip() or None
    if action in RISKY_ADMIN_ACTIONS and not cleaned_reason:
        raise AppError(
            422,
            "reason_required",
            f"A typed reason is required for action '{action}'.",
        )
    ts = now or datetime.now(UTC)
    entry = AdminAuditLog(
        id=new_uuid7(),
        admin_user_id=admin_user_id,
        role=role,
        action=action,
        target_type=target_type,
        target_id=target_id,
        reason=cleaned_reason,
        payload_json=payload or {},
        ip=ip,
        ua=ua,
        created_at=ts,
        updated_at=ts,
    )
    db.add(entry)
    return entry
