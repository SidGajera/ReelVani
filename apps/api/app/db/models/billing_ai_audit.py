"""Plans, subscriptions, usage metering, AI Gateway tables, and audit log."""
import uuid
from datetime import datetime

from sqlalchemy import (
    BigInteger,
    Boolean,
    CheckConstraint,
    ForeignKey,
    Index,
    Integer,
    String,
    Text,
    UniqueConstraint,
)
from sqlalchemy.orm import Mapped, mapped_column

from app.db.compat import JSONB_TYPE, TS_TYPE, UUID_TYPE
from app.db.models.base import Base, TimestampMixin, UUIDPrimaryKeyMixin


class Plan(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Non-tenant catalog of subscription plans."""

    __tablename__ = "plans"
    code: Mapped[str] = mapped_column(String(32), unique=True, nullable=False)
    monthly_videos: Mapped[int | None] = mapped_column(Integer, nullable=True)  # NULL = unlimited
    watermark_free: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false", nullable=False)
    max_minutes_per_video: Mapped[int] = mapped_column(Integer, nullable=False)
    __table_args__ = (
        CheckConstraint("max_minutes_per_video > 0", name="ck_plans_max_minutes"),
    )


class Subscription(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Per-business subscription linked to a plan."""

    __tablename__ = "subscriptions"
    business_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("businesses.id", name="fk_subscriptions_business_id"),
        nullable=False,
    )
    plan_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("plans.id", name="fk_subscriptions_plan_id"),
        nullable=False,
    )
    status: Mapped[str] = mapped_column(String(20), default="active", server_default="active", nullable=False)
    period_start: Mapped[datetime] = mapped_column(TS_TYPE, nullable=False)
    period_end: Mapped[datetime] = mapped_column(TS_TYPE, nullable=False)
    provider: Mapped[str | None] = mapped_column(String(32), nullable=True)
    provider_subscription_id: Mapped[str | None] = mapped_column(String(128), nullable=True)
    __table_args__ = (
        CheckConstraint(
            "status IN ('active', 'trialing', 'past_due', 'cancelled')",
            name="ck_subscriptions_status",
        ),
        Index("ix_subscriptions_business_status", "business_id", "status"),
    )


class BillingWebhookEvent(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Idempotent inbound payment webhook log (non-tenant lookup before dispatch)."""

    __tablename__ = "billing_webhook_events"
    provider: Mapped[str] = mapped_column(String(32), nullable=False)
    event_id: Mapped[str] = mapped_column(String(128), unique=True, nullable=False)
    event_type: Mapped[str] = mapped_column(String(80), nullable=False)
    payload_json: Mapped[dict] = mapped_column(JSONB_TYPE, default=dict, server_default="{}", nullable=False)
    status: Mapped[str] = mapped_column(String(20), default="received", server_default="received", nullable=False)
    processed_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    __table_args__ = (
        CheckConstraint(
            "status IN ('received', 'processed', 'ignored', 'failed')",
            name="ck_billing_webhook_events_status",
        ),
        Index("ix_billing_webhook_events_status_created", "status", "created_at"),
    )


class UsageEvent(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Append-only usage metering (archived after 12 months per AGENTS.md d3)."""

    __tablename__ = "usage_events"
    business_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("businesses.id", name="fk_usage_events_business_id"),
        nullable=False,
    )
    kind: Mapped[str] = mapped_column(String(40), nullable=False)
    units: Mapped[int] = mapped_column(BigInteger, default=1, server_default="1", nullable=False)
    __table_args__ = (
        CheckConstraint("units >= 0", name="ck_usage_events_units"),
        Index("ix_usage_events_business_created", "business_id", "created_at"),
    )


class AiUsage(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Append-only AI Gateway usage log (archived after 12 months per AGENTS.md d3)."""

    __tablename__ = "ai_usage"
    business_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("businesses.id", name="fk_ai_usage_business_id"),
        nullable=False,
    )
    task: Mapped[str] = mapped_column(String(48), nullable=False)
    provider: Mapped[str] = mapped_column(String(32), nullable=False)
    model: Mapped[str] = mapped_column(String(80), nullable=False)
    tokens_in: Mapped[int] = mapped_column(Integer, default=0, server_default="0", nullable=False)
    tokens_out: Mapped[int] = mapped_column(Integer, default=0, server_default="0", nullable=False)
    cost_micro: Mapped[int] = mapped_column(BigInteger, default=0, server_default="0", nullable=False)
    latency_ms: Mapped[int] = mapped_column(Integer, default=0, server_default="0", nullable=False)
    cache_hit: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false", nullable=False)
    prompt_version: Mapped[int | None] = mapped_column(Integer, nullable=True)
    status: Mapped[str] = mapped_column(String(24), nullable=False)
    __table_args__ = (
        Index("ix_ai_usage_business_created", "business_id", "created_at"),
        Index("ix_ai_usage_task_created", "task", "created_at"),
    )


class AiRoute(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Admin-controlled ordered provider routing per task (non-tenant)."""

    __tablename__ = "ai_routes"
    task: Mapped[str] = mapped_column(String(48), unique=True, nullable=False)
    provider_order_json: Mapped[list] = mapped_column(JSONB_TYPE, default=list, server_default="[]", nullable=False)
    enabled: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true", nullable=False)
    max_cost_micro_per_call: Mapped[int] = mapped_column(BigInteger, default=0, server_default="0", nullable=False)
    updated_by: Mapped[uuid.UUID | None] = mapped_column(
        UUID_TYPE,
        ForeignKey("users.id", name="fk_ai_routes_updated_by"),
        nullable=True,
    )


class AiProviderSetting(TimestampMixin, Base):
    """Admin-controlled enable/disable flag per AI provider (keys stay in env only)."""

    __tablename__ = "ai_provider_settings"
    provider: Mapped[str] = mapped_column(String(32), primary_key=True)
    enabled: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false", nullable=False)
    updated_by: Mapped[uuid.UUID | None] = mapped_column(
        UUID_TYPE,
        ForeignKey("users.id", name="fk_ai_provider_settings_updated_by"),
        nullable=True,
    )
    __table_args__ = (
        CheckConstraint(
            "provider IN ('openai', 'gemini', 'claude', 'whisper')",
            name="ck_ai_provider_settings_provider",
        ),
    )


class PromptTemplate(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Versioned AI prompt templates (non-tenant)."""

    __tablename__ = "prompt_templates"
    task: Mapped[str] = mapped_column(String(48), nullable=False)
    version: Mapped[int] = mapped_column(Integer, nullable=False)
    body: Mapped[str] = mapped_column(Text, nullable=False)
    schema_json: Mapped[dict] = mapped_column(JSONB_TYPE, default=dict, server_default="{}", nullable=False)
    active: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false", nullable=False)
    __table_args__ = (
        UniqueConstraint("task", "version", name="uq_prompt_templates_task_version"),
        Index("ix_prompt_templates_task_active", "task", "active"),
    )


class AuditLog(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Append-only auth, export, and admin audit log (archived after 12 months)."""

    __tablename__ = "audit_log"
    user_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID_TYPE,
        ForeignKey("users.id", name="fk_audit_log_user_id"),
        nullable=True,
    )
    business_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID_TYPE,
        ForeignKey("businesses.id", name="fk_audit_log_business_id"),
        nullable=True,
    )
    action: Mapped[str] = mapped_column(String(60), nullable=False)
    ip: Mapped[str | None] = mapped_column(String(45), nullable=True)
    ua: Mapped[str | None] = mapped_column(Text, nullable=True)
    __table_args__ = (
        Index("ix_audit_log_business_created", "business_id", "created_at"),
        Index("ix_audit_log_created", "created_at"),
    )
