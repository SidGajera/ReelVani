"""SQLAlchemy 2 declarative base and common UUIDv7 + TIMESTAMPTZ mixins."""
import uuid
from datetime import datetime

from sqlalchemy import func
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column

from app.db.compat import TS_TYPE, UUID_TYPE, new_uuid7


class Base(DeclarativeBase):
    pass


class UUIDPrimaryKeyMixin:
    id: Mapped[uuid.UUID] = mapped_column(UUID_TYPE, primary_key=True, default=new_uuid7)


class TimestampMixin:
    created_at: Mapped[datetime] = mapped_column(TS_TYPE, server_default=func.now(), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(
        TS_TYPE,
        server_default=func.now(),
        onupdate=func.now(),
        nullable=False,
    )
