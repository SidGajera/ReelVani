"""Concurrency test proving 20 parallel Generate calls from a Free user create at most 3 jobs."""
from __future__ import annotations

import asyncio
import uuid
from unittest.mock import AsyncMock, MagicMock

import pytest

from app.core.config import Settings
from app.core.errors import AppError
from app.schemas.render import GenerateOptions
from app.services.render import create_generate_job


@pytest.mark.asyncio
async def test_20_parallel_free_generate_calls_create_at_most_3_jobs() -> None:
    """Simulates row-level FOR UPDATE lock on businesses(id) across 20 concurrent calls."""
    row_lock = asyncio.Lock()
    state = {"used": 0, "created": 0, "quota_blocked": 0}
    biz_id = uuid.uuid4()
    user_id = uuid.uuid4()
    project_id = uuid.uuid4()

    fake_project = MagicMock()
    fake_project.edl_version = 1

    settings = Settings(
        app_env="test",
        worker_max_jobs_per_business=1,
        worker_max_queued_jobs_per_business=50,
        worker_global_max_queued_jobs=100,
    )

    async def _one_call(idx: int) -> None:
        db = AsyncMock()
        db.add = MagicMock()
        locked_for_this_call = False

        async def _scalars(stmt: object) -> MagicMock:
            nonlocal locked_for_this_call
            sql = str(stmt)
            m = MagicMock()
            if "FROM projects" in sql:
                m.first.return_value = fake_project
            elif "FROM render_jobs" in sql:
                m.first.return_value = None
            elif "FROM policy_checks" in sql:
                m.first.return_value = None
            elif "FROM businesses" in sql and "FOR UPDATE" in sql:
                await row_lock.acquire()
                locked_for_this_call = True
                m.first.return_value = biz_id
            else:
                m.first.return_value = None
            return m

        async def _execute(_stmt: object) -> MagicMock:
            m = MagicMock()
            m.first.return_value = None  # Free plan (limit=3)
            return m

        async def _scalar(stmt: object) -> int:
            sql = str(stmt)
            if "usage_events" in sql:
                return state["used"]
            return 0

        async def _commit() -> None:
            nonlocal locked_for_this_call
            state["used"] += 1
            state["created"] += 1
            if locked_for_this_call:
                locked_for_this_call = False
                row_lock.release()

        db.scalars.side_effect = _scalars
        db.execute.side_effect = _execute
        db.scalar.side_effect = _scalar
        db.commit.side_effect = _commit

        try:
            await create_generate_job(
                db,
                business_id=biz_id,
                user_id=user_id,
                project_id=project_id,
                idempotency_key=f"parallel-free-{idx}",
                options=GenerateOptions(),
                request_id=f"req-par-{idx}",
                settings=settings,
            )
        except AppError as exc:
            if locked_for_this_call:
                locked_for_this_call = False
                row_lock.release()
            assert exc.status == 402
            assert exc.code == "quota_exceeded"
            state["quota_blocked"] += 1

    await asyncio.gather(*(_one_call(i) for i in range(20)))
    assert state["created"] == 3
    assert state["quota_blocked"] == 17
    assert state["used"] == 3
