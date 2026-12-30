"""Two-lock tenant isolation helpers (AGENTS.md rules t1 to t7).

Lock 1: App code always filters by business_id through BusinessScopedRepo / TenantRepo.
Lock 2: PostgreSQL 16+ enforces ENABLE + FORCE ROW LEVEL SECURITY using transaction-scoped
        set_config('app.business_id', :id, true) (same as SET LOCAL, safe with PgBouncer).
"""
import uuid
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager
from typing import Generic, TypeVar

from sqlalchemy import select, text
from sqlalchemy.ext.asyncio import AsyncSession

from app.db.compat import RLS_SETTING
from app.db.session import AsyncSessionLocal

T = TypeVar("T")


async def set_business_context(session: AsyncSession, business_id: uuid.UUID | str) -> None:
    """Bind the active business id to the current transaction only (never session-level)."""
    normalized = str(uuid.UUID(str(business_id)))
    await session.execute(
        text("SELECT set_config(:key, :val, true)"),
        {"key": RLS_SETTING, "val": normalized},
    )


async def clear_business_context(session: AsyncSession) -> None:
    """Clear the active business id for the current transaction (empty -> NULL under RLS)."""
    await session.execute(
        text("SELECT set_config(:key, '', true)"),
        {"key": RLS_SETTING},
    )


@asynccontextmanager
async def business_session(business_id: uuid.UUID | str) -> AsyncIterator[AsyncSession]:
    """Open an async transaction scoped to one business via set_config(..., true)."""
    async with AsyncSessionLocal() as session:
        async with session.begin():
            await set_business_context(session, business_id)
            yield session


class BusinessScopedRepo(Generic[T]):
    """Async repository enforcing explicit business_id filtering alongside PostgreSQL RLS."""

    def __init__(self, db: AsyncSession, model: type[T], business_id: uuid.UUID):
        self.db = db
        self.model = model
        self.business_id = business_id

    def _base(self):
        return select(self.model).where(self.model.business_id == self.business_id)  # type: ignore[attr-defined]

    async def get_by_id(self, entity_id: uuid.UUID) -> T | None:
        result = await self.db.scalars(self._base().where(self.model.id == entity_id))  # type: ignore[attr-defined]
        return result.first()

    async def list(self, limit: int = 50) -> list[T]:
        capped = max(1, min(limit, 50))
        q = self._base().order_by(self.model.created_at.desc()).limit(capped)  # type: ignore[attr-defined]
        result = await self.db.scalars(q)
        return list(result)
