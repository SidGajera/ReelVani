"""Test GET /v1/jobs/active returns running/queued jobs for mobile resync."""
from __future__ import annotations

import uuid
from datetime import UTC, datetime
from typing import Any
from unittest.mock import MagicMock

from fastapi.testclient import TestClient

from app.db.models.jobs import RenderJob
from app.db.models.user import User
from app.deps.auth import BusinessContext, get_current_business
from app.main import app


class _Scalars:
    def __init__(self, items: list[Any]) -> None:
        self._items = items

    def all(self) -> list[Any]:
        return list(self._items)


class _FakeDb:
    def __init__(self, jobs: list[RenderJob]) -> None:
        self.jobs = jobs

    async def scalars(self, stmt: Any) -> _Scalars:
        sql = str(stmt)
        if "FROM render_jobs" in sql:
            return _Scalars(self.jobs)
        return _Scalars([])


def test_get_v1_jobs_active_returns_running_jobs_without_uuid_collision() -> None:
    now = datetime.now(UTC)
    biz_id = uuid.uuid4()
    proj_id = uuid.uuid4()
    running_job = RenderJob(
        id=uuid.uuid4(),
        business_id=biz_id,
        project_id=proj_id,
        state="running",
        progress_pct=42,
        stage="rendering_reel",
        options_json={},
        idempotency_key="active-1",
        attempt=1,
        created_at=now,
        updated_at=now,
    )
    user = User(id=uuid.uuid4(), phone_e164="+919876543210", language="en", status="active", created_at=now, updated_at=now)
    ctx = BusinessContext(user=user, business_id=biz_id, role="owner", db=_FakeDb([running_job]))  # type: ignore[arg-type]

    async def _ov_biz() -> BusinessContext:
        return ctx

    app.dependency_overrides[get_current_business] = _ov_biz
    try:
        c = TestClient(app)
        resp = c.get("/v1/jobs/active", headers={"X-Business-Id": str(biz_id)})
        assert resp.status_code == 200, resp.text
        data = resp.json()
        assert len(data["items"]) == 1
        assert data["items"][0]["id"] == str(running_job.id)
        assert data["items"][0]["state"] == "running"
        assert data["items"][0]["progress_pct"] == 42
    finally:
        app.dependency_overrides.clear()
        _ = MagicMock
