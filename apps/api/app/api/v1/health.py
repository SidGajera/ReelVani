from fastapi import APIRouter, Depends
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.core.errors import AppError
from app.db.session import get_db

router = APIRouter(tags=["health"])


@router.get("/health")
def health() -> dict:
    return {"status": "ok"}


@router.get("/health/deep")
def health_deep(db: Session = Depends(get_db)) -> dict:  # noqa: B008
    try:
        db.execute(text("select 1"))
    except Exception as exc:  # noqa: BLE001
        raise AppError(503, "database_unreachable", "Database check failed") from exc
    s = get_settings()
    return {"status": "ok", "env": s.app_env, "storage": s.storage_driver}
