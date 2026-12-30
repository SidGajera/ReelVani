"""Load repository-root .env / .env.local cleanly on Windows and Linux.

Never prints or logs environment values.
"""
from __future__ import annotations

import os
from pathlib import Path

from dotenv import load_dotenv

REPO_ROOT = Path(__file__).resolve().parents[3]
_ENV_LOADED = False


def load_worker_env(*, force: bool = False) -> Path:
    """Load repo-root .env and .env.local without overriding explicit shell env vars."""
    global _ENV_LOADED
    if not _ENV_LOADED or force:
        env_file = REPO_ROOT / ".env"
        env_local = REPO_ROOT / ".env.local"
        if env_file.exists():
            load_dotenv(env_file, override=False)
        if env_local.exists():
            load_dotenv(env_local, override=False)
        _ENV_LOADED = True
    return REPO_ROOT


def to_asyncpg_dsn(raw_url: str) -> str:
    """Convert SQLAlchemy PostgreSQL URLs to plain postgresql:// DSN for asyncpg."""
    for prefix in ("postgresql+asyncpg://", "postgresql+psycopg://", "postgres://"):
        if raw_url.startswith(prefix):
            return "postgresql://" + raw_url[len(prefix) :]
    return raw_url


def resolved_media_root() -> Path:
    """Match apps/api/app/core/config.py Settings.resolved_media_root."""
    load_worker_env()
    raw = Path(os.environ.get("MEDIA_ROOT", "../../media-storage"))
    if raw.is_absolute():
        return raw
    api_root = REPO_ROOT / "apps" / "api"
    return (api_root / raw).resolve()
