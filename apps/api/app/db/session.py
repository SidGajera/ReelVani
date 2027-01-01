"""PostgreSQL 16+ connection pools (asyncpg for FastAPI, psycopg for Alembic/CLI)."""
from collections.abc import AsyncIterator, Iterator

from sqlalchemy import create_engine
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine
from sqlalchemy.orm import Session, sessionmaker

from app.core.config import get_settings

_s = get_settings()
_sync_connect_args: dict[str, object] = {"sslmode": "require"} if _s.db_ssl_required else {}
_async_connect_args: dict[str, object] = {"ssl": "require"} if _s.db_ssl_required else {}

engine = create_engine(
    _s.sync_database_url,
    pool_size=_s.db_pool_size,
    max_overflow=_s.db_max_overflow,
    pool_pre_ping=_s.db_pool_pre_ping,
    pool_recycle=_s.db_pool_recycle,
    pool_timeout=_s.db_pool_timeout,
    connect_args=_sync_connect_args,
)
SessionLocal = sessionmaker(bind=engine, expire_on_commit=False)

async_engine = create_async_engine(
    _s.async_database_url,
    pool_size=_s.db_pool_size,
    max_overflow=_s.db_max_overflow,
    pool_pre_ping=_s.db_pool_pre_ping,
    pool_recycle=_s.db_pool_recycle,
    pool_timeout=_s.db_pool_timeout,
    connect_args=_async_connect_args,
)
AsyncSessionLocal = async_sessionmaker(bind=async_engine, expire_on_commit=False)

# Separate pool for /admin-api and /admin/ai (DATABASE_URL_ADMIN, never shared with reelvani_app).
admin_async_engine = create_async_engine(
    _s.async_admin_database_url,
    pool_size=max(2, _s.db_pool_size // 2),
    max_overflow=max(2, _s.db_max_overflow // 2),
    pool_pre_ping=_s.db_pool_pre_ping,
    pool_recycle=_s.db_pool_recycle,
    pool_timeout=_s.db_pool_timeout,
    connect_args=_async_connect_args,
)
AdminAsyncSessionLocal = async_sessionmaker(bind=admin_async_engine, expire_on_commit=False)


def get_db() -> Iterator[Session]:
    """Sync session dependency (kept for Alembic/CLI scripts)."""
    with SessionLocal() as session:
        yield session


async def get_async_db() -> AsyncIterator[AsyncSession]:
    """Async session dependency for non-blocking FastAPI routes."""
    async with AsyncSessionLocal() as session:
        yield session


async def get_admin_async_db() -> AsyncIterator[AsyncSession]:
    """Dedicated async session dependency for admin routes (DATABASE_URL_ADMIN)."""
    async with AdminAsyncSessionLocal() as session:
        yield session


async def dispose_engines() -> None:
    """Gracefully dispose DB connection pools on shutdown."""
    await admin_async_engine.dispose()
    await async_engine.dispose()
    engine.dispose()
