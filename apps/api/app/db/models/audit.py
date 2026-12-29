from datetime import datetime

from sqlalchemy import JSON, DateTime, Index, String, func
from sqlalchemy.dialects.mysql import BIGINT
from sqlalchemy.orm import Mapped, mapped_column

from .base import PK, Base


class AuditLog(Base):
    """Append only. Never store secrets, OTPs or file contents here."""

    __tablename__ = "audit_log"
    id: Mapped[int] = mapped_column(BIGINT(unsigned=True), primary_key=True, autoincrement=True)
    tenant_id: Mapped[int | None] = mapped_column(PK, nullable=True)
    actor_type: Mapped[str] = mapped_column(String(12), nullable=False)  # user, admin, system, worker
    actor_id: Mapped[int | None] = mapped_column(PK, nullable=True)
    action: Mapped[str] = mapped_column(String(60), nullable=False)
    entity: Mapped[str] = mapped_column(String(40), nullable=False)
    entity_public_id: Mapped[str | None] = mapped_column(String(26), nullable=True)
    meta: Mapped[dict | None] = mapped_column(JSON, nullable=True)
    ip: Mapped[str | None] = mapped_column(String(45), nullable=True)
    request_id: Mapped[str | None] = mapped_column(String(40), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime, server_default=func.utc_timestamp(), nullable=False)
    __table_args__ = (Index("ix_audit_created", "created_at"), Index("ix_audit_tenant_created", "tenant_id", "created_at"))


class UsageEvent(Base):
    __tablename__ = "usage_events"
    id: Mapped[int] = mapped_column(BIGINT(unsigned=True), primary_key=True, autoincrement=True)
    tenant_id: Mapped[int] = mapped_column(PK, nullable=False)
    kind: Mapped[str] = mapped_column(String(40), nullable=False)  # video_generated, seconds_processed
    amount: Mapped[int] = mapped_column(BIGINT(unsigned=True), default=1, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime, server_default=func.utc_timestamp(), nullable=False)
    __table_args__ = (Index("ix_usage_tenant_created", "tenant_id", "created_at"),)
