"""Step 9 API tests: POST /projects/{id}/generate, Policy Shield, quota, idempotency, and P1-21 retry."""
from __future__ import annotations

import uuid
from datetime import UTC, datetime
from typing import Any

from fastapi.testclient import TestClient

from app.core.security import create_access_token
from app.db.models.billing_ai_audit import AuditLog, Plan, Subscription, UsageEvent
from app.db.models.business import Business, BusinessMember
from app.db.models.jobs import OutboxEvent, PolicyCheck, RenderJob, RenderOutput
from app.db.models.media import Project
from app.db.models.user import User
from app.db.session import get_async_db
from app.main import app


class _Scalars:
    def __init__(self, items: list[Any]) -> None:
        self._items = items

    def first(self) -> Any:
        return self._items[0] if self._items else None

    def all(self) -> list[Any]:
        return list(self._items)


class _Result:
    def __init__(self, rows: list[tuple[Any, ...]]) -> None:
        self._rows = rows

    def first(self) -> tuple[Any, ...] | None:
        return self._rows[0] if self._rows else None


class _FakeRenderDb:
    def __init__(self) -> None:
        self.users: list[User] = []
        self.businesses: list[Business] = []
        self.members: list[BusinessMember] = []
        self.projects: list[Project] = []
        self.policy_checks: list[PolicyCheck] = []
        self.plans: list[Plan] = []
        self.subscriptions: list[Subscription] = []
        self.usage_events: list[UsageEvent] = []
        self.jobs: list[RenderJob] = []
        self.outputs: list[RenderOutput] = []
        self.outbox: list[OutboxEvent] = []
        self.audit: list[AuditLog] = []

    def add(self, obj: Any) -> None:
        if isinstance(obj, User):
            self.users.append(obj)
        elif isinstance(obj, Business):
            self.businesses.append(obj)
        elif isinstance(obj, BusinessMember):
            self.members.append(obj)
        elif isinstance(obj, Project):
            self.projects.append(obj)
        elif isinstance(obj, PolicyCheck):
            self.policy_checks.append(obj)
        elif isinstance(obj, Plan):
            self.plans.append(obj)
        elif isinstance(obj, Subscription):
            self.subscriptions.append(obj)
        elif isinstance(obj, UsageEvent):
            self.usage_events.append(obj)
        elif isinstance(obj, RenderJob):
            self.jobs.append(obj)
        elif isinstance(obj, RenderOutput):
            self.outputs.append(obj)
        elif isinstance(obj, OutboxEvent):
            self.outbox.append(obj)
        elif isinstance(obj, AuditLog):
            self.audit.append(obj)

    async def flush(self) -> None:
        pass

    async def commit(self) -> None:
        pass

    async def execute(self, stmt: Any, _params: dict[str, Any] | None = None) -> _Result:
        # Handle active Subscription + Plan join.
        descs = getattr(stmt, "column_descriptions", [])
        if len(descs) == 2 and descs[0].get("entity") is Subscription and descs[1].get("entity") is Plan:
            biz_filter: uuid.UUID | None = None
            for crit in getattr(stmt, "_where_criteria", ()):
                left = getattr(crit, "left", None)
                right = getattr(crit, "right", None)
                if getattr(left, "name", None) == "business_id" and hasattr(right, "value"):
                    biz_filter = right.value
            for sub in self.subscriptions:
                if biz_filter is not None and sub.business_id != biz_filter:
                    continue
                if sub.status in ("active", "trialing"):
                    plan = next((p for p in self.plans if p.id == sub.plan_id), None)
                    if plan is not None:
                        return _Result([(sub, plan)])
        return _Result([])

    async def scalar(self, stmt: Any) -> int:
        sql = str(stmt).lower()
        biz_filter: uuid.UUID | None = None
        state_filter: str | None = None
        for crit in getattr(stmt, "_where_criteria", ()):
            left = getattr(crit, "left", None)
            right = getattr(crit, "right", None)
            col = getattr(left, "name", None)
            if col == "business_id" and hasattr(right, "value"):
                biz_filter = right.value
            elif col == "state" and hasattr(right, "value"):
                state_filter = right.value
        if "usage_events" in sql:
            return sum(
                u.units
                for u in self.usage_events
                if u.kind == "render_video" and (biz_filter is None or u.business_id == biz_filter)
            )
        if "render_jobs" in sql:
            return sum(
                1
                for j in self.jobs
                if (biz_filter is None or j.business_id == biz_filter)
                and (state_filter is None or j.state == state_filter)
            )
        return 0

    async def scalars(self, stmt: Any) -> _Scalars:
        entity = stmt.column_descriptions[0]["entity"]
        if entity is User:
            rows: list[Any] = list(self.users)
        elif entity is BusinessMember:
            rows = list(self.members)
        elif entity is Business:
            rows = list(self.businesses)
        elif entity is Project:
            rows = list(self.projects)
        elif entity is PolicyCheck:
            rows = list(self.policy_checks)
        elif entity is RenderJob:
            rows = list(self.jobs)
        elif entity is RenderOutput:
            rows = list(self.outputs)
        else:
            # Handle select(Business.id)
            if getattr(entity, "key", None) == "id":
                return _Scalars([b.id for b in self.businesses])
            rows = []

        for crit in getattr(stmt, "_where_criteria", ()):
            op_name = getattr(getattr(crit, "operator", None), "__name__", "")
            left = getattr(crit, "left", None)
            right = getattr(crit, "right", None)
            col = getattr(left, "name", None)
            if not col:
                continue
            if op_name == "eq" and hasattr(right, "value"):
                rows = [r for r in rows if getattr(r, col) == right.value]
            elif op_name == "is_" and "IS NULL" in str(crit).upper():
                rows = [r for r in rows if getattr(r, col) is None]
        if entity is PolicyCheck:
            rows.sort(key=lambda r: r.created_at, reverse=True)
        return _Scalars(rows)


def _seed_base() -> tuple[_FakeRenderDb, User, uuid.UUID, uuid.UUID, dict[str, str]]:
    db = _FakeRenderDb()
    now = datetime.now(UTC)
    user = User(id=uuid.uuid4(), phone_e164="+919800003333", language="gu", status="active", created_at=now, updated_at=now)
    biz_id = uuid.uuid4()
    biz = Business(id=biz_id, owner_user_id=user.id, name="Gajera Mills", category="flour_mill", language_default="gu", created_at=now, updated_at=now)
    proj = Project(id=uuid.uuid4(), business_id=biz_id, title="Festive Reel", status="ready", edl_json={"schema_version": "1.0", "video_clips": []}, edl_version=2, created_at=now, updated_at=now)
    db.users.append(user)
    db.businesses.append(biz)
    db.members.append(BusinessMember(business_id=biz_id, user_id=user.id, role="owner", created_at=now, updated_at=now))
    db.projects.append(proj)
    token = create_access_token(str(user.id))
    headers = {"Authorization": f"Bearer {token}", "X-Business-Id": str(biz_id)}
    return db, user, biz_id, proj.id, headers


def test_generate_all_options_idempotency_quota_and_policy_shield() -> None:
    db, _user, biz_id, project_id, headers = _seed_base()

    async def _override_db() -> Any:
        yield db

    app.dependency_overrides[get_async_db] = _override_db
    try:
        client = TestClient(app)
        body = {
            "idempotency_key": "gen-key-0001",
            "options": {
                "reel_9_16": True,
                "square_1_1": True,
                "cover_with_logo": True,
                "srt": True,
                "mp3": True,
                "hindi_version": True,
                "english_version": True,
                "hook_variants": True,
            },
        }
        r1 = client.post(f"/projects/{project_id}/generate", headers=headers, json=body)
        assert r1.status_code == 202, r1.text
        data1 = r1.json()
        assert data1["plan_code"] == "free"
        assert data1["watermark_free"] is False
        assert data1["reassurance"] == "Nothing posts without your approval. Easy undo anytime."
        # 1 reel + 1 square + 1 cover + 1 srt + 1 mp3 + 2 lang + 3 hook = 10 outputs!
        assert len(data1["outputs"]) == 10
        assert sum(1 for o in data1["outputs"] if o["kind"] == "hook_variant") == 3
        assert sum(1 for o in data1["outputs"] if o["kind"] == "lang_variant") == 2
        assert len(db.outbox) == 1 and db.outbox[0].topic == "render.job"
        assert len(db.audit) == 1 and db.audit[0].action == "export.generate_requested"
        assert len(db.usage_events) == 1

        # Double tap returns 200 with same job and NO extra quota charge.
        r_dup = client.post(f"/projects/{project_id}/generate", headers=headers, json=body)
        assert r_dup.status_code == 200
        assert r_dup.json()["job_id"] == data1["job_id"]
        assert len(db.usage_events) == 1

        # Use remaining 2 Free renders -> 4th returns 402 quota_exceeded.
        assert client.post(f"/projects/{project_id}/generate", headers=headers, json={"idempotency_key": "gen-key-0002"}).status_code == 202
        assert client.post(f"/projects/{project_id}/generate", headers=headers, json={"idempotency_key": "gen-key-0003"}).status_code == 202
        r4 = client.post(f"/projects/{project_id}/generate", headers=headers, json={"idempotency_key": "gen-key-0004"})
        assert r4.status_code == 402
        assert r4.json()["code"] == "quota_exceeded"

        # Upgrade to Studio (unlimited, watermark_free=True).
        now = datetime.now(UTC)
        studio_plan = Plan(id=uuid.uuid4(), code="studio", monthly_videos=None, watermark_free=True, max_minutes_per_video=5, created_at=now, updated_at=now)
        db.plans.append(studio_plan)
        db.subscriptions.append(Subscription(id=uuid.uuid4(), business_id=biz_id, plan_id=studio_plan.id, status="active", period_start=now, period_end=now, created_at=now, updated_at=now))
        r_studio = client.post(f"/projects/{project_id}/generate", headers=headers, json={"idempotency_key": "gen-key-studio"})
        assert r_studio.status_code == 202
        assert r_studio.json()["watermark_free"] is True

        # Policy Shield block stops export with 409.
        db.policy_checks.append(PolicyCheck(id=uuid.uuid4(), business_id=biz_id, project_id=project_id, result="block", findings_json=[{"code": "medical_claim"}], created_at=now, updated_at=now))
        r_block = client.post(f"/projects/{project_id}/generate", headers=headers, json={"idempotency_key": "gen-key-blocked"})
        assert r_block.status_code == 409
        assert r_block.json()["code"] == "policy_shield_blocked"
    finally:
        app.dependency_overrides.clear()


def test_partial_retry_resets_only_failed_outputs() -> None:
    db, _user, _biz_id, project_id, headers = _seed_base()

    async def _override_db() -> Any:
        yield db

    app.dependency_overrides[get_async_db] = _override_db
    try:
        client = TestClient(app)
        r = client.post(
            f"/projects/{project_id}/generate",
            headers=headers,
            json={"idempotency_key": "gen-partial-01", "options": {"square_1_1": True, "srt": True}},
        )
        assert r.status_code == 202
        job_id = uuid.UUID(r.json()["job_id"])
        job = db.jobs[0]
        job.state = "partial"
        db.outputs[0].state = "done"
        db.outputs[1].state = "failed"
        db.outputs[1].error_code = "timeout"
        db.outputs[2].state = "done"

        retry_resp = client.post(f"/jobs/{job_id}/retry-failed", headers=headers)
        assert retry_resp.status_code == 202, retry_resp.text
        body = retry_resp.json()
        assert body["state"] == "queued"
        assert body["kept_done_count"] == 2
        assert body["retried_output_ids"] == [str(db.outputs[1].id)]
        assert db.outputs[0].state == "done"
        assert db.outputs[1].state == "queued"
        assert db.outputs[1].error_code is None
        assert db.outbox[-1].payload_json["only_output_ids"] == [str(db.outputs[1].id)]
    finally:
        app.dependency_overrides.clear()
