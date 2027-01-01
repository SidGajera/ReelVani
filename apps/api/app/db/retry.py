"""Retry helper for PostgreSQL serialization failures (40001) and deadlocks (40P01).

Used around atomic quota reservations, counter updates, and billing state writes.
"""
from __future__ import annotations

import asyncio
import logging
import random
from collections.abc import Awaitable, Callable
from typing import TypeVar

from sqlalchemy.exc import DBAPIError, OperationalError
from sqlalchemy.ext.asyncio import AsyncSession

log = logging.getLogger("reelvani.db.retry")

T = TypeVar("T")

_RETRYABLE_SQLSTATES = frozenset({"40001", "40P01"})


def is_retryable_db_conflict(exc: BaseException) -> bool:
    """Return True when exc wraps PostgreSQL SQLSTATE 40001 (serialization) or 40P01 (deadlock)."""
    if not isinstance(exc, (DBAPIError, OperationalError)):
        return False
    orig = getattr(exc, "orig", None)
    if orig is None:
        return False
    for attr in ("sqlstate", "pgcode"):
        code = getattr(orig, attr, None)
        if isinstance(code, str) and code in _RETRYABLE_SQLSTATES:
            return True
    cls_name = type(orig).__name__
    return cls_name in ("SerializationError", "DeadlockDetectedError")


async def run_with_db_retry(
    db: AsyncSession,
    fn: Callable[[], Awaitable[T]],
    *,
    max_attempts: int = 3,
    base_delay_s: float = 0.05,
    max_delay_s: float = 0.5,
    operation: str = "db_write",
) -> T:
    """Run an async DB transaction callable, rolling back and retrying on 40001/40P01."""
    if max_attempts < 1:
        raise ValueError("max_attempts must be >= 1")
    last_exc: BaseException | None = None
    for attempt in range(1, max_attempts + 1):
        try:
            return await fn()
        except BaseException as exc:
            if not is_retryable_db_conflict(exc):
                raise
            last_exc = exc
            await db.rollback()
            if attempt >= max_attempts:
                break
            delay = min(max_delay_s, base_delay_s * (2 ** (attempt - 1)))
            jitter = random.uniform(0.0, delay * 0.25)  # noqa: S311
            log.warning(
                "retryable db conflict operation=%s attempt=%d/%d delay_ms=%.1f",
                operation,
                attempt,
                max_attempts,
                (delay + jitter) * 1000,
            )
            await asyncio.sleep(delay + jitter)
    assert last_exc is not None
    raise last_exc
