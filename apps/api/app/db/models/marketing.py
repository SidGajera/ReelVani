"""Public marketing site models: waitlist entries and cookie-free first-party events."""
from __future__ import annotations

from sqlalchemy import Boolean, CheckConstraint, Index, String
from sqlalchemy.orm import Mapped, mapped_column

from app.db.models.base import Base, TimestampMixin, UUIDPrimaryKeyMixin


class WaitlistEntry(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Pre-launch waitlist signups (phone or email, plain consent, deduplicated by hash)."""

    __tablename__ = "waitlist_entries"
    contact_type: Mapped[str] = mapped_column(String(8), nullable=False)
    contact_value: Mapped[str] = mapped_column(String(255), nullable=False)
    contact_hash: Mapped[str] = mapped_column(String(64), unique=True, nullable=False)
    business_name: Mapped[str | None] = mapped_column(String(120), nullable=True)
    language: Mapped[str] = mapped_column(String(8), default="en", server_default="en", nullable=False)
    consent_accepted: Mapped[bool] = mapped_column(Boolean, nullable=False)
    consent_text_version: Mapped[str] = mapped_column(String(32), default="v1", server_default="v1", nullable=False)
    source_path: Mapped[str | None] = mapped_column(String(120), nullable=True)
    ip_hash: Mapped[str | None] = mapped_column(String(64), nullable=True)
    __table_args__ = (
        CheckConstraint("contact_type IN ('phone', 'email')", name="ck_waitlist_contact_type"),
        CheckConstraint("consent_accepted = true", name="ck_waitlist_consent_true"),
        Index("ix_waitlist_entries_created", "created_at"),
    )


class MarketingEvent(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Cookie-free first-party marketing analytics (no PII, no IP stored)."""

    __tablename__ = "marketing_events"
    event_name: Mapped[str] = mapped_column(String(40), nullable=False)
    path: Mapped[str] = mapped_column(String(200), nullable=False)
    label: Mapped[str | None] = mapped_column(String(120), nullable=True)
    referrer_host: Mapped[str | None] = mapped_column(String(120), nullable=True)
    __table_args__ = (
        CheckConstraint(
            "event_name IN ('page_view', 'cta_click', 'waitlist_submit')",
            name="ck_marketing_events_name",
        ),
        Index("ix_marketing_events_name_created", "event_name", "created_at"),
    )
