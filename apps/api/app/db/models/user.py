"""User, auth (OTP, refresh tokens), and admin user models (non-tenant tables)."""
import uuid
from datetime import datetime

from sqlalchemy import Boolean, CheckConstraint, ForeignKey, Index, SmallInteger, String, Text, func
from sqlalchemy.orm import Mapped, mapped_column

from app.db.compat import JSONB_TYPE, TS_TYPE, UUID_TYPE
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
    last_active_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    deletion_requested_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    deletion_scheduled_for: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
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
    email: Mapped[str | None] = mapped_column(String(254), nullable=True)
    password_hash: Mapped[str | None] = mapped_column(String(255), nullable=True)
    totp_secret: Mapped[str | None] = mapped_column(String(128), nullable=True)
    failed_login_attempts: Mapped[int] = mapped_column(SmallInteger, default=0, server_default="0", nullable=False)
    locked_until: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    support_business_id: Mapped[uuid.UUID | None] = mapped_column(UUID_TYPE, nullable=True)
    support_access_expires_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    __table_args__ = (
        CheckConstraint("role IN ('owner', 'super_admin', 'support', 'engineer')", name="ck_admin_users_role"),
        Index(
            "uq_admin_users_email_lower",
            func.lower(email),
            unique=True,
            postgresql_where=email.is_not(None),
        ),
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
    device_id: Mapped[uuid.UUID | None] = mapped_column(UUID_TYPE, nullable=True)
    platform: Mapped[str | None] = mapped_column(String(20), nullable=True)
    app_version: Mapped[str | None] = mapped_column(String(32), nullable=True)
    last_seen_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    __table_args__ = (
        Index("ix_refresh_tokens_user_expires", "user_id", "expires_at"),
        Index("ix_refresh_tokens_family_id", "family_id"),
        Index("ix_refresh_tokens_user_active", "user_id", "revoked_at"),
    )


class DevicePushToken(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Registered FCM/push tokens per user session (non-tenant)."""

    __tablename__ = "device_push_tokens"
    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("users.id", name="fk_device_push_tokens_user_id", ondelete="CASCADE"),
        nullable=False,
    )
    session_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID_TYPE,
        ForeignKey("refresh_tokens.id", name="fk_device_push_tokens_session_id", ondelete="SET NULL"),
        nullable=True,
    )
    platform: Mapped[str] = mapped_column(String(20), nullable=False)
    token: Mapped[str] = mapped_column(Text, unique=True, nullable=False)
    last_seen_at: Mapped[datetime] = mapped_column(TS_TYPE, server_default=func.now(), nullable=False)
    __table_args__ = (
        CheckConstraint("platform IN ('ios', 'android', 'web')", name="ck_device_push_tokens_platform"),
        Index("ix_device_push_tokens_user_id", "user_id"),
        Index("ix_device_push_tokens_session_id", "session_id"),
    )


class IdempotencyKey(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Stored API Idempotency-Key responses for safe mobile retries (non-tenant)."""

    __tablename__ = "idempotency_keys"
    scope_key: Mapped[str] = mapped_column(String(160), unique=True, nullable=False)
    request_hash: Mapped[str] = mapped_column(String(64), nullable=False)
    status_code: Mapped[int] = mapped_column(SmallInteger, nullable=False)
    response_json: Mapped[dict] = mapped_column(JSONB_TYPE, default=dict, server_default="{}", nullable=False)
    expires_at: Mapped[datetime] = mapped_column(TS_TYPE, nullable=False)
    __table_args__ = (
        Index("ix_idempotency_keys_expires_at", "expires_at"),
    )
