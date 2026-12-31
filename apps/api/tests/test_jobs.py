"""Step 6 API job tests using fakeredis: transitions, idempotency, cancel, SSE stream."""
from __future__ import annotations

import asyncio
import json
import uuid
from datetime import UTC, datetime
from typing import Any

import fakeredis.aioredis
import httpx
import pytest

from app.core.errors import AppError
from app.core.redis import get_redis
from app.core.security import create_access_token
from app.db.models.business import Business, BusinessMember
from app.db.models.jobs import OutboxEvent, RenderJob, RenderOutput
from app.db.models.user import User
from app.db.session import get_async_db
from app.main import app
from app.services.jobs import (
    cancel_flag_key,
    friendly_job_message,
    progress_channel,
    stream_job_events_sse,
    validate_job_transition,
)


class _Scalars:
    def __init__(self, items: list[Any]) -> None:
        self._items = items

    def first(self) -> Any:
        return self._items[0] if self._items else None

    def all(self) -> list[Any]:
        return list(self._items)


class _FakeJobsDb:
    def __init__(self) -> None:
        self.users: list[User] = []
        self.members: list[BusinessMember] = []
        self.jobs: list[RenderJob] = []
        self.outbox: list[OutboxEvent] = []
        self.set_config_calls: list[tuple[str, str]] = []

    def add(self, obj: Any) -> None:
        if isinstance(obj, User):
            self.users.append(obj)
        elif isinstance(obj, BusinessMember):
            self.members.append(obj)
        elif isinstance(obj, RenderJob):
            self.jobs.append(obj)
        elif isinstance(obj, OutboxEvent):
            self.outbox.append(obj)
        else:
            raise AssertionError(f"Unexpected model: {type(obj)}")

    async def commit(self) -> None:
        pass

    async def execute(self, stmt: Any, params: dict[str, Any] | None = None) -> None:
        if "set_config" in str(stmt) and params:
            self.set_config_calls.append((params["key"], params["val"]))

    async def scalar(self, stmt: Any) -> int:
        # Count RenderJob rows matching where criteria
        rows = list(self.jobs)
        for crit in getattr(stmt, "_where_criteria", ()):
            left = getattr(crit, "left", None)
            right = getattr(crit, "right", None)
            col = getattr(left, "name", None)
            if col and hasattr(right, "value"):
                rows = [r for r in rows if getattr(r, col) == right.value]
        return len(rows)

    async def scalars(self, stmt: Any) -> _Scalars:
        entity = stmt.column_descriptions[0]["entity"]
        if entity is User:
            rows: list[Any] = list(self.users)
        elif entity is BusinessMember:
            rows = list(self.members)
        elif entity is RenderJob:
            rows = list(self.jobs)
        elif entity is RenderOutput:
            rows = []
        else:
            raise AssertionError(f"Unexpected entity: {entity}")

        for crit in getattr(stmt, "_where_criteria", ()):
            op_name = getattr(getattr(crit, "operator", None), "__name__", "")
            left = getattr(crit, "left", None)
            right = getattr(crit, "right", None)
            col = getattr(left, "name", None)
            if col and op_name == "eq" and hasattr(right, "value"):
                rows = [r for r in rows if getattr(r, col) == right.value]
        return _Scalars(rows)


def test_job_state_transitions_and_friendly_errors() -> None:
    validate_job_transition("queued", "running")
    validate_job_transition("running", "partial")
    validate_job_transition("partial", "done")
    validate_job_transition("failed", "queued")
    with pytest.raises(AppError) as exc_info:
        validate_job_transition("done", "running")
    assert exc_info.value.status == 409

    assert "Storage" in (friendly_job_message("low_storage") or "")
    assert "clip" in (friendly_job_message("bad_file") or "")
    assert "\u2014" not in (friendly_job_message("cancelled") or "")


@pytest.mark.asyncio
async def test_idempotency_concurrency_cap_and_cancel_with_fakeredis() -> None:
    fake_redis = fakeredis.aioredis.FakeRedis(decode_responses=True)
    db = _FakeJobsDb()
    now = datetime.now(UTC)
    user = User(id=uuid.uuid4(), phone_e164="+919800001111", language="gu", status="active", created_at=now, updated_at=now)
    biz = Business(id=uuid.uuid4(), owner_user_id=user.id, name="Shop J", created_at=now, updated_at=now)
    project_id = uuid.uuid4()
    db.add(user)
    db.add(BusinessMember(business_id=biz.id, user_id=user.id, role="owner", created_at=now, updated_at=now))
    # Seed 2 already-running jobs to hit default per-business cap (2)
    for idx in range(2):
        db.add(
            RenderJob(
                id=uuid.uuid4(),
                business_id=biz.id,
                project_id=project_id,
                state="running",
                progress_pct=20,
                stage="transcode",
                options_json={},
                idempotency_key=f"running-key-{idx}",
                attempt=1,
                created_at=now,
                updated_at=now,
            )
        )

    headers = {"Authorization": f"Bearer {create_access_token(str(user.id))}", "X-Business-Id": str(biz.id)}

    async def _override_db():
        yield db

    app.dependency_overrides[get_async_db] = _override_db
    app.dependency_overrides[get_redis] = lambda: fake_redis
    try:
        transport = httpx.ASGITransport(app=app)
        async with httpx.AsyncClient(transport=transport, base_url="http://testserver") as client:
            payload = {"project_id": str(project_id), "idempotency_key": "double-tap-key-001", "queue": "render"}

            # First tap creates job with queue_position=1 (2 already running)
            r1 = await client.post("/jobs", headers=headers, json=payload)
            assert r1.status_code == 202
            job_id = r1.json()["id"]
            assert r1.json()["queue_position"] == 1
            assert db.outbox[0].topic == "queue.render.job"

            # Double tap returns SAME job (200), never creates duplicate
            r2 = await client.post("/jobs", headers=headers, json=payload)
            assert r2.status_code == 200
            assert r2.json()["id"] == job_id
            assert len(db.jobs) == 3

            # Poll GET /jobs/{id}
            r_poll = await client.get(f"/jobs/{job_id}", headers=headers)
            assert r_poll.status_code == 200
            assert r_poll.json()["state"] == "queued"

            # Cancel queued job cancels immediately and keeps completed files
            r_cancel = await client.post(f"/jobs/{job_id}/cancel", headers=headers)
            assert r_cancel.status_code == 200
            assert r_cancel.json()["cancel_requested"] is True
            assert r_cancel.json()["kept_existing_outputs"] is True
            assert await fake_redis.get(cancel_flag_key(job_id)) == "1"

            # Running job cancel leaves state running until worker stops between stages
            running_id = str(db.jobs[0].id)
            r_cancel_run = await client.post(f"/jobs/{running_id}/cancel", headers=headers)
            assert r_cancel_run.status_code == 200
            assert r_cancel_run.json()["state"] == "running"
            assert await fake_redis.get(cancel_flag_key(running_id)) == "1"
    finally:
        app.dependency_overrides.clear()
        await fake_redis.aclose()


@pytest.mark.asyncio
async def test_sse_stream_progress_and_terminal_stop_with_fakeredis() -> None:
    fake_redis = fakeredis.aioredis.FakeRedis(decode_responses=True)
    job_id = uuid.uuid4()
    initial = {"job_id": str(job_id), "state": "running", "progress_pct": 10, "stage": "transcode"}
    chunks: list[str] = []

    gen = stream_job_events_sse(
        redis_client=fake_redis,
        job_id=job_id,
        initial_snapshot=initial,
        idle_timeout_seconds=3.0,
    )
    first = await gen.__anext__()
    assert json.loads(first.removeprefix("data: ").strip())["progress_pct"] == 10
    chunks.append(first)

    async def _publisher() -> None:
        await asyncio.sleep(0.05)
        await fake_redis.publish(
            progress_channel(job_id),
            json.dumps({"job_id": str(job_id), "state": "running", "progress_pct": 60, "stage": "captions"}),
        )
        await fake_redis.publish(
            progress_channel(job_id),
            json.dumps({"job_id": str(job_id), "state": "done", "progress_pct": 100, "stage": "done"}),
        )

    pub_task = asyncio.create_task(_publisher())
    async for event in gen:
        chunks.append(event)
    await pub_task

    assert len(chunks) == 3
    final_data = json.loads(chunks[-1].removeprefix("data: ").strip())
    assert final_data["state"] == "done"
    await fake_redis.aclose()
