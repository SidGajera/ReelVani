"""Shared dependencies. Auth is implemented in Step 4. Until then every protected route 401s."""
from fastapi import Depends
from sqlalchemy.orm import Session

from app.core.errors import AppError
from app.db.session import get_db


class Principal:
    def __init__(self, user_id: int, tenant_id: int, tenant_public_id: str):
        self.user_id, self.tenant_id, self.tenant_public_id = user_id, tenant_id, tenant_public_id


def current_principal(db: Session = Depends(get_db)) -> Principal:  # noqa: B008
    raise AppError(401, "not_authenticated", "Sign in to continue")
