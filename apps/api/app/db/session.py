"""MySQL 8.4 InnoDB utf8mb4 connection pool. Small pool and pre-ping for hosted databases."""
from collections.abc import Iterator

from sqlalchemy import create_engine
from sqlalchemy.orm import Session, sessionmaker

from app.core.config import get_settings

_s = get_settings()
_connect_args: dict = {"ssl": {}} if _s.mysql_ssl_required else {}
engine = create_engine(
    _s.database_url, pool_size=5, max_overflow=5, pool_pre_ping=True, pool_recycle=1800,
    connect_args=_connect_args,
)
SessionLocal = sessionmaker(bind=engine, expire_on_commit=False)


def get_db() -> Iterator[Session]:
    with SessionLocal() as session:
        yield session
