from datetime import datetime

from sqlalchemy import CHAR, DateTime, func
from sqlalchemy.dialects.mysql import BIGINT
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column
from ulid import ULID

PK = BIGINT(unsigned=True)


def new_public_id() -> str:
    return str(ULID())


class Base(DeclarativeBase):
    pass


class IdMixin:
    """BIGINT UNSIGNED primary key for joins, ULID public_id for URLs and APIs (PROMPT 1.6)."""

    id: Mapped[int] = mapped_column(PK, primary_key=True, autoincrement=True)
    public_id: Mapped[str] = mapped_column(CHAR(26), unique=True, default=new_public_id, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime, server_default=func.utc_timestamp(), nullable=False)
