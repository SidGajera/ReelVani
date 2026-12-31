"""HTTP Idempotency-Key helper: same key + same body replays; different body -> 422."""
from __future__ import annotations

import hashlib
import json
from datetime import UTC, datetime, timedelta
from typing import Any

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.errors import AppError, ErrorCode
from app.db.compat import new_uuid7
from app.db.models.user import IdempotencyKey


def hash_request_body(body: Any) -> str:
    canonical = json.dumps(body, sort_keys=True, separators=(",", ":"), default=str).encode("utf-8")
    return hashlib.sha256(canonical).hexdigest()


def build_scope_key(actor_scope: str, method: str, path: str, idempotency_key: str) -> str:
    raw = f"{actor_scope}:{method.upper()}:{path}:{idempotency_key.strip()}"
    digest = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:32]
    return f"idem:{digest}:{idempotency_key.strip()[:80]}"


async def check_idempotency(
    db: AsyncSession,
    *,
    scope_key: str,
    request_hash: str,
    now: datetime | None = None,
) -> tuple[int, dict[str, Any]] | None:
    """Return cached (status_code, response_json) on exact replay, raise 422 on payload mismatch."""
    ts = now or datetime.now(UTC)
    existing = (
        await db.scalars(
            select(IdempotencyKey).where(IdempotencyKey.scope_key == scope_key)
        )
    ).first()
    if existing is None or existing.expires_at <= ts:
        return None
    if existing.request_hash != request_hash:
        raise AppError(
            422,
            ErrorCode.IDEMPOTENCY_KEY_CONFLICT.value,
            "Idempotency-Key was already used with a different request body.",
        )
    return int(existing.status_code), dict(existing.response_json or {})


async def store_idempotency(
    db: AsyncSession,
    *,
    scope_key: str,
    request_hash: str,
    status_code: int,
    response_json: dict[str, Any],
    ttl_hours: int = 24,
    now: datetime | None = None,
) -> None:
    ts = now or datetime.now(UTC)
    row = IdempotencyKey(
        id=new_uuid7(),
        scope_key=scope_key,
        request_hash=request_hash,
        status_code=status_code,
        response_json=response_json,
        expires_at=ts + timedelta(hours=ttl_hours),
        created_at=ts,
        updated_at=ts,
    )
    db.add(row)
    await db.commit()
