"""User, auth (OTP, refresh tokens), and admin user models (non-tenant tables)."""
import uuid
from datetime import datetime

from sqlalchemy import Boolean, CheckConstraint, ForeignKey, Index, SmallInteger, String, Text, func
from sqlalchemy.orm import Mapped, mapped_column

from app.db.compat import TS_TYPE, UUID_TYPE
from app.db.models.base import Base, TimestampMixin, UUIDPrimaryKeyMixin


class User(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Personal profile (separate from business profile per AGENTS.md)."""

    __tablename__ = "users"
    first_name: Mapped[str | None] = mapped_column(String(80), nullable=True)
    last_name: Mapped[str | None] = mapped_column(String(80), nullable=True)
    email: Mapped[str | None] = mapped_column(String(254), nullable=True)
    email_verified_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    phone_e164: Mapped[str] = mapped_column(String(20), unique=True, nullable=False)
    language: Mapped[str] = mapped_column(String(2), default="gu", server_default="gu", nullable=False)
    status: Mapped[str] = mapped_column(String(16), default="active", server_default="active", nullable=False)
    last_login_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    __table_args__ = (
        CheckConstraint("language IN ('gu', 'hi', 'mr', 'en')", name="ck_users_language"),
        CheckConstraint("status IN ('active', 'suspended', 'deleted')", name="ck_users_status"),
        Index(
            "uq_users_email_lower",
            func.lower(email),
            unique=True,
            postgresql_where=email.is_not(None),
        ),
    )


class AdminUser(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Platform admin role with mandatory MFA (separate from normal user permissions)."""

    __tablename__ = "admin_users"
    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("users.id", name="fk_admin_users_user_id"),
        unique=True,
        nullable=False,
    )
    role: Mapped[str] = mapped_column(String(24), default="support", server_default="support", nullable=False)
    mfa_enabled: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false", nullable=False)
    __table_args__ = (
        CheckConstraint("role IN ('owner', 'support')", name="ck_admin_users_role"),
    )


class OtpCode(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Hashed phone OTP codes (non-tenant, checked auth path)."""

    __tablename__ = "otp_codes"
    phone_e164: Mapped[str] = mapped_column(String(20), nullable=False)
    code_hash: Mapped[str] = mapped_column(String(255), nullable=False)
    expires_at: Mapped[datetime] = mapped_column(TS_TYPE, nullable=False)
    attempts: Mapped[int] = mapped_column(SmallInteger, default=0, server_default="0", nullable=False)
    consumed_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    __table_args__ = (
        CheckConstraint("attempts >= 0 AND attempts <= 10", name="ck_otp_codes_attempts"),
        Index("ix_otp_codes_phone_created", "phone_e164", "created_at"),
    )


class RefreshToken(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Rotating hashed refresh tokens (non-tenant, checked auth path)."""

    __tablename__ = "refresh_tokens"
    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("users.id", name="fk_refresh_tokens_user_id"),
        nullable=False,
    )
    family_id: Mapped[uuid.UUID] = mapped_column(UUID_TYPE, nullable=False)
    token_hash: Mapped[str] = mapped_column(String(255), unique=True, nullable=False)
    expires_at: Mapped[datetime] = mapped_column(TS_TYPE, nullable=False)
    revoked_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    device: Mapped[str | None] = mapped_column(Text, nullable=True)
    __table_args__ = (
        Index("ix_refresh_tokens_user_expires", "user_id", "expires_at"),
        Index("ix_refresh_tokens_family_id", "family_id"),
    )
