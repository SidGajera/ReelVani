"""Business (tenant), membership, and brand memory models."""
import uuid
from datetime import datetime

from sqlalchemy import Boolean, CheckConstraint, ForeignKey, Index, String, Text, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column

from app.db.compat import JSONB_TYPE, TS_TYPE, UUID_TYPE
from app.db.models.base import Base, TimestampMixin, UUIDPrimaryKeyMixin


class Business(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """The tenant root. A user can own many businesses (limit set by plan)."""

    __tablename__ = "businesses"
    owner_user_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("users.id", name="fk_businesses_owner_user_id"),
        nullable=False,
    )
    name: Mapped[str] = mapped_column(String(120), nullable=False)
    address_line1: Mapped[str | None] = mapped_column(String(160), nullable=True)
    address_line2: Mapped[str | None] = mapped_column(String(160), nullable=True)
    city: Mapped[str | None] = mapped_column(String(80), nullable=True)
    state: Mapped[str | None] = mapped_column(String(80), nullable=True)
    pincode: Mapped[str | None] = mapped_column(String(12), nullable=True)
    country: Mapped[str] = mapped_column(String(2), default="IN", server_default="IN", nullable=False)
    phone_e164: Mapped[str | None] = mapped_column(String(20), nullable=True)
    description: Mapped[str | None] = mapped_column(Text, nullable=True)
    category: Mapped[str | None] = mapped_column(String(60), nullable=True)
    language_default: Mapped[str] = mapped_column(String(2), default="gu", server_default="gu", nullable=False)
    logo_asset_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID_TYPE,
        ForeignKey("assets.id", name="fk_businesses_logo_asset_id", use_alter=True),
        nullable=True,
    )
    brand_tint_hex: Mapped[str | None] = mapped_column(String(7), nullable=True)
    ai_assist_enabled: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true", nullable=False)
    deleted_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    __table_args__ = (
        CheckConstraint("language_default IN ('gu', 'hi', 'mr', 'en')", name="ck_businesses_language_default"),
        Index("ix_businesses_owner_user_id", "owner_user_id"),
    )


class BusinessMember(TimestampMixin, Base):
    """Membership table enabling multi-business switching and future teams."""

    __tablename__ = "business_members"
    business_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("businesses.id", name="fk_business_members_business_id"),
        primary_key=True,
    )
    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("users.id", name="fk_business_members_user_id"),
        primary_key=True,
    )
    role: Mapped[str] = mapped_column(String(16), default="owner", server_default="owner", nullable=False)
    __table_args__ = (
        CheckConstraint("role IN ('owner', 'editor', 'viewer')", name="ck_business_members_role"),
        Index("ix_business_members_business_id", "business_id"),
        Index("ix_business_members_user_id", "user_id"),
    )


class BrandMemory(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Per-business brand memory rules, tone, caption style, and color grade."""

    __tablename__ = "brand_memory"
    business_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("businesses.id", name="fk_brand_memory_business_id"),
        nullable=False,
    )
    key: Mapped[str] = mapped_column(String(80), nullable=False)
    value_json: Mapped[dict] = mapped_column(JSONB_TYPE, nullable=False)
    locked: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false", nullable=False)
    source: Mapped[str] = mapped_column(String(24), default="user", server_default="user", nullable=False)
    __table_args__ = (
        CheckConstraint("source IN ('user', 'last_approved_edit')", name="ck_brand_memory_source"),
        UniqueConstraint("business_id", "key", name="uq_brand_memory_business_key"),
        Index("ix_brand_memory_business_id", "business_id"),
    )
