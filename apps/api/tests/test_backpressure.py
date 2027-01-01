"""Backpressure unit tests: per-business cap, global cap, friendly queue position message."""
from __future__ import annotations

import uuid
from unittest.mock import AsyncMock, MagicMock

import pytest

from app.core.config import Settings
from app.core.errors import AppError
from app.schemas.jobs import JobCreateBody
from app.services.jobs import create_job_idempotent


def _scalars_result(val: object) -> MagicMock:
    m = MagicMock()
    m.first.return_value = val
    return m


@pytest.mark.asyncio
async def test_per_business_queue_cap_returns_429() -> None:
    db = AsyncMock()
    db.add = MagicMock()
    db.scalars.return_value = _scalars_result(None)  # no existing idempotent job
    # running_biz=1, queued_biz=5 (at cap)
    db.scalar.side_effect = [1, 5]
    s = Settings(
        app_env="test",
        worker_max_jobs_per_business=1,
        worker_max_queued_jobs_per_business=5,
        worker_global_max_queued_jobs=100,
    )
    with pytest.raises(AppError) as exc:
        await create_job_idempotent(
            db,
            business_id=uuid.uuid4(),
            body=JobCreateBody(
                project_id=uuid.uuid4(),
                idempotency_key="idem-backpressure-1",
                queue="render",
            ),
            request_id="req-bp-1",
            settings=s,
        )
    assert exc.value.status == 429
    assert exc.value.code == "business_queue_limit"


@pytest.mark.asyncio
async def test_global_queue_cap_returns_429() -> None:
    db = AsyncMock()
    db.add = MagicMock()
    db.scalars.return_value = _scalars_result(None)
    # running_biz=0, queued_biz=0, queued_global=10 (at cap)
    db.scalar.side_effect = [0, 0, 10]
    s = Settings(
        app_env="test",
        worker_max_jobs_per_business=1,
        worker_max_queued_jobs_per_business=5,
        worker_global_max_queued_jobs=10,
    )
    with pytest.raises(AppError) as exc:
        await create_job_idempotent(
            db,
            business_id=uuid.uuid4(),
            body=JobCreateBody(
                project_id=uuid.uuid4(),
                idempotency_key="idem-backpressure-2",
                queue="render",
            ),
            request_id="req-bp-2",
            settings=s,
        )
    assert exc.value.status == 429
    assert exc.value.code == "queue_full"


@pytest.mark.asyncio
async def test_queue_position_returned_when_active_or_queued() -> None:
    db = AsyncMock()
    db.add = MagicMock()
    db.scalars.return_value = _scalars_result(None)
    # running_biz=1, queued_biz=1, queued_global=6 -> position 7
    db.scalar.side_effect = [1, 1, 6]
    s = Settings(
        app_env="test",
        worker_max_jobs_per_business=1,
        worker_max_queued_jobs_per_business=5,
        worker_global_max_queued_jobs=100,
    )
    _job, pos, created = await create_job_idempotent(
        db,
        business_id=uuid.uuid4(),
        body=JobCreateBody(
            project_id=uuid.uuid4(),
            idempotency_key="idem-backpressure-3",
            queue="render",
        ),
        request_id="req-bp-3",
        settings=s,
    )
    assert created is True
    assert pos == 7
