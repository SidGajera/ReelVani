"""Admin sessions, immutable admin_audit_log, feature flags, support tickets, and policy rules."""
from __future__ import annotations

import uuid
from datetime import datetime

from sqlalchemy import (
    Boolean,
    CheckConstraint,
    ForeignKey,
    Index,
    Integer,
    SmallInteger,
    String,
    Text,
)
from sqlalchemy.orm import Mapped, mapped_column

from app.db.compat import JSONB_TYPE, TS_TYPE, UUID_TYPE
from app.db.models.base import Base, TimestampMixin, UUIDPrimaryKeyMixin


class AdminSession(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Separate admin panel session cookie store (never shares customer refresh_tokens)."""

    __tablename__ = "admin_sessions"
    admin_user_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("admin_users.id", name="fk_admin_sessions_admin_id", ondelete="CASCADE"),
        nullable=False,
    )
    token_hash: Mapped[str] = mapped_column(String(128), unique=True, nullable=False)
    csrf_token: Mapped[str] = mapped_column(String(128), nullable=False)
    mfa_verified: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false", nullable=False)
    expires_at: Mapped[datetime] = mapped_column(TS_TYPE, nullable=False)
    revoked_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    ip: Mapped[str | None] = mapped_column(String(45), nullable=True)
    ua: Mapped[str | None] = mapped_column(Text, nullable=True)
    __table_args__ = (Index("ix_admin_sessions_admin_active", "admin_user_id", "revoked_at"),)


class AdminAuditLog(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Append-only admin audit log (UPDATE and DELETE revoked from every DB role)."""

    __tablename__ = "admin_audit_log"
    admin_user_id: Mapped[uuid.UUID] = mapped_column(UUID_TYPE, nullable=False)
    role: Mapped[str] = mapped_column(String(24), nullable=False)
    action: Mapped[str] = mapped_column(String(80), nullable=False)
    target_type: Mapped[str] = mapped_column(String(48), nullable=False)
    target_id: Mapped[str] = mapped_column(String(128), nullable=False)
    reason: Mapped[str | None] = mapped_column(Text, nullable=True)
    payload_json: Mapped[dict] = mapped_column(JSONB_TYPE, default=dict, server_default="{}", nullable=False)
    ip: Mapped[str | None] = mapped_column(String(45), nullable=True)
    ua: Mapped[str | None] = mapped_column(Text, nullable=True)
    __table_args__ = (
        Index("ix_admin_audit_log_created", "created_at"),
        Index("ix_admin_audit_log_admin_created", "admin_user_id", "created_at"),
    )


class FeatureFlag(TimestampMixin, Base):
    """Platform-wide feature flags managed from /admin-api/settings."""

    __tablename__ = "feature_flags"
    key: Mapped[str] = mapped_column(String(64), primary_key=True)
    enabled: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true", nullable=False)
    description: Mapped[str] = mapped_column(String(240), default="", server_default="", nullable=False)
    updated_by: Mapped[uuid.UUID | None] = mapped_column(UUID_TYPE, nullable=True)


class TicketSection(TimestampMixin, Base):
    """Help and support ticket sections with first-reply SLA goals."""

    __tablename__ = "ticket_sections"
    code: Mapped[str] = mapped_column(String(32), primary_key=True)
    label: Mapped[str] = mapped_column(String(80), nullable=False)
    first_reply_goal_minutes: Mapped[int] = mapped_column(Integer, default=240, server_default="240", nullable=False)
    active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true", nullable=False)


class Ticket(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Customer Help & Support ticket (scoped to user_id; target_business_id is optional context)."""

    __tablename__ = "tickets"
    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("users.id", name="fk_tickets_user_id"),
        nullable=False,
    )
    target_business_id: Mapped[uuid.UUID | None] = mapped_column(UUID_TYPE, nullable=True)
    section_code: Mapped[str] = mapped_column(
        String(32),
        ForeignKey("ticket_sections.code", name="fk_tickets_section_code"),
        nullable=False,
    )
    subject: Mapped[str] = mapped_column(String(160), nullable=False)
    status: Mapped[str] = mapped_column(String(24), default="open", server_default="open", nullable=False)
    priority: Mapped[str] = mapped_column(String(16), default="normal", server_default="normal", nullable=False)
    context_json: Mapped[dict] = mapped_column(JSONB_TYPE, default=dict, server_default="{}", nullable=False)
    first_reply_due_at: Mapped[datetime] = mapped_column(TS_TYPE, nullable=False)
    first_replied_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    resolved_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    rating: Mapped[int | None] = mapped_column(SmallInteger, nullable=True)
    rating_comment: Mapped[str | None] = mapped_column(String(400), nullable=True)
    customer_unread: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false", nullable=False)
    whatsapp_notify_allowed: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false", nullable=False)
    __table_args__ = (
        CheckConstraint("status IN ('open', 'waiting_on_user', 'resolved', 'closed')", name="ck_tickets_status"),
        CheckConstraint("priority IN ('low', 'normal', 'high', 'urgent')", name="ck_tickets_priority"),
        CheckConstraint("rating IS NULL OR (rating >= 1 AND rating <= 5)", name="ck_tickets_rating"),
        Index("ix_tickets_user_created", "user_id", "created_at"),
        Index("ix_tickets_status_created", "status", "created_at"),
    )


class TicketMessage(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Messages on a ticket. `is_internal=True` rows are strictly hidden from customers."""

    __tablename__ = "ticket_messages"
    ticket_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("tickets.id", name="fk_ticket_messages_ticket_id", ondelete="CASCADE"),
        nullable=False,
    )
    sender_type: Mapped[str] = mapped_column(String(16), nullable=False)
    sender_id: Mapped[uuid.UUID] = mapped_column(UUID_TYPE, nullable=False)
    body: Mapped[str] = mapped_column(Text, nullable=False)
    is_internal: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false", nullable=False)
    __table_args__ = (
        CheckConstraint("sender_type IN ('customer', 'admin')", name="ck_ticket_messages_sender_type"),
        Index("ix_ticket_messages_ticket_created", "ticket_id", "created_at"),
    )


class CannedReply(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Reusable support responses grouped by section."""

    __tablename__ = "canned_replies"
    section_code: Mapped[str] = mapped_column(String(32), nullable=False)
    title: Mapped[str] = mapped_column(String(120), nullable=False)
    body: Mapped[str] = mapped_column(Text, nullable=False)
    created_by: Mapped[uuid.UUID | None] = mapped_column(UUID_TYPE, nullable=True)


class PolicyRule(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Admin-managed Policy Shield rule definitions."""

    __tablename__ = "policy_rules"
    code: Mapped[str] = mapped_column(String(64), unique=True, nullable=False)
    category: Mapped[str] = mapped_column(String(32), nullable=False)
    severity: Mapped[str] = mapped_column(String(16), nullable=False)
    title: Mapped[str] = mapped_column(String(120), nullable=False)
    message: Mapped[str] = mapped_column(String(400), nullable=False)
    suggestion: Mapped[str] = mapped_column(String(400), nullable=False)
    pattern: Mapped[str] = mapped_column(Text, nullable=False)
    active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true", nullable=False)
    __table_args__ = (CheckConstraint("severity IN ('warn', 'block')", name="ck_policy_rules_severity"),)
