"""Unit tests for PostgreSQL deadlock (40P01) and serialization (40001) retry wrapper."""
from __future__ import annotations

from unittest.mock import AsyncMock

import pytest
from sqlalchemy.exc import DBAPIError, OperationalError

from app.db.retry import is_retryable_db_conflict, run_with_db_retry


class _FakePgError(Exception):
    def __init__(self, sqlstate: str) -> None:
        super().__init__(f"sqlstate={sqlstate}")
        self.sqlstate = sqlstate


def test_is_retryable_detects_40001_and_40p01_only() -> None:
    assert is_retryable_db_conflict(DBAPIError("stmt", {}, _FakePgError("40001"))) is True
    assert is_retryable_db_conflict(OperationalError("stmt", {}, _FakePgError("40P01"))) is True
    assert is_retryable_db_conflict(DBAPIError("stmt", {}, _FakePgError("23505"))) is False
    assert is_retryable_db_conflict(ValueError("nope")) is False


@pytest.mark.asyncio
async def test_run_with_db_retry_retries_and_rolls_back() -> None:
    db = AsyncMock()
    attempts = 0

    async def _flaky() -> str:
        nonlocal attempts
        attempts += 1
        if attempts < 3:
            raise OperationalError("UPDATE", {}, _FakePgError("40P01"))
        return "ok"

    result = await run_with_db_retry(db, _flaky, max_attempts=3, base_delay_s=0.001, operation="quota")
    assert result == "ok"
    assert attempts == 3
    assert db.rollback.await_count == 2


@pytest.mark.asyncio
async def test_run_with_db_retry_does_not_retry_non_conflict() -> None:
    db = AsyncMock()
    attempts = 0

    async def _boom() -> str:
        nonlocal attempts
        attempts += 1
        raise DBAPIError("INSERT", {}, _FakePgError("23505"))

    with pytest.raises(DBAPIError):
        await run_with_db_retry(db, _boom, max_attempts=3, base_delay_s=0.001, operation="unique")
    assert attempts == 1
    assert db.rollback.await_count == 0
