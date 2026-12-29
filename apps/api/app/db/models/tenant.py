from datetime import datetime

from sqlalchemy import DateTime, Enum, String
from sqlalchemy.orm import Mapped, mapped_column

from .base import Base, IdMixin


class Tenant(IdMixin, Base):
    """One business account. Everything customer owned carries tenant_id."""

    __tablename__ = "tenants"
    name: Mapped[str] = mapped_column(String(120), nullable=False)
    plan: Mapped[str] = mapped_column(Enum("free", "studio", name="plan_tier"), default="free", server_default="free", nullable=False)
    deleted_at: Mapped[datetime | None] = mapped_column(DateTime, nullable=True)
