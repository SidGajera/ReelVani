"""MySQL has no row level security, so tenant isolation is enforced HERE (PROMPT 1.7).

Rule: routers never query tenant owned tables directly. They use TenantRepo, which always
adds tenant_id. tests/test_tenant_isolation.py proves tenant A cannot see tenant B.
"""
from typing import Generic, TypeVar

from sqlalchemy import select
from sqlalchemy.orm import Session

T = TypeVar("T")


class TenantRepo(Generic[T]):
    def __init__(self, db: Session, model: type[T], tenant_id: int):
        self.db, self.model, self.tenant_id = db, model, tenant_id

    def _base(self):
        return select(self.model).where(self.model.tenant_id == self.tenant_id)  # type: ignore[attr-defined]

    def get_by_public_id(self, public_id: str) -> T | None:
        return self.db.scalars(self._base().where(self.model.public_id == public_id)).first()  # type: ignore[attr-defined]

    def list(self, limit: int = 50, before_id: int | None = None) -> list[T]:
        """Keyset pagination (before_id), never offset on big tables."""
        q = self._base().order_by(self.model.id.desc()).limit(min(limit, 100))  # type: ignore[attr-defined]
        if before_id:
            q = q.where(self.model.id < before_id)  # type: ignore[attr-defined]
        return list(self.db.scalars(q))
