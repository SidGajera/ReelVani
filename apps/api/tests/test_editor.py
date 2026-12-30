"""Step 7 editor tests: EDL validation, preview_only lock, optimistic 409, analyze, typed preview."""
from __future__ import annotations

import uuid
from datetime import UTC, datetime
from typing import Any

import pytest
from fastapi.testclient import TestClient
from pydantic import ValidationError

from app.core.security import create_access_token
from app.db.models.business import BusinessMember
from app.db.models.jobs import OutboxEvent, RenderJob
from app.db.models.media import Project
from app.db.models.user import User
from app.db.session import get_async_db
from app.main import app
from app.schemas.edl import EdlDocument, TailoredForMark


class _Scalars:
    def __init__(self, items: list[Any]) -> None:
        self._items = items

    def first(self) -> Any:
        return self._items[0] if self._items else None

    def all(self) -> list[Any]:
        return list(self._items)


class _FakeEditorDb:
    def __init__(self) -> None:
        self.users: list[User] = []
        self.members: list[BusinessMember] = []
        self.projects: list[Project] = []
        self.jobs: list[RenderJob] = []
        self.outbox: list[OutboxEvent] = []

    def add(self, obj: Any) -> None:
        if isinstance(obj, User):
            self.users.append(obj)
        elif isinstance(obj, BusinessMember):
            self.members.append(obj)
        elif isinstance(obj, Project):
            self.projects.append(obj)
        elif isinstance(obj, RenderJob):
            self.jobs.append(obj)
        elif isinstance(obj, OutboxEvent):
            self.outbox.append(obj)

    async def commit(self) -> None:
        pass

    async def execute(self, _stmt: Any, _params: dict[str, Any] | None = None) -> None:
        return None

    async def scalars(self, stmt: Any) -> _Scalars:
        entity = stmt.column_descriptions[0]["entity"]
        if entity is User:
            rows: list[Any] = list(self.users)
        elif entity is BusinessMember:
            rows = list(self.members)
        elif entity is Project:
            rows = list(self.projects)
        elif entity is RenderJob:
            rows = list(self.jobs)
        else:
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
        return _Scalars(rows)


def test_edl_tailored_for_mark_is_preview_only() -> None:
    doc = EdlDocument()
    assert doc.overlays.tailored_for_mark.preview_only is True
    with pytest.raises(ValidationError):
        TailoredForMark(preview_only=False)  # type: ignore[arg-type]


def test_edl_optimistic_locking_analyze_instruction_preview_and_apply() -> None:
    db = _FakeEditorDb()
    now = datetime.now(UTC)
    user = User(id=uuid.uuid4(), phone_e164="+919800002222", language="gu", status="active", created_at=now, updated_at=now)
    biz_id = uuid.uuid4()
    other_biz_id = uuid.uuid4()
    asset_id = uuid.uuid4()
    proj = Project(
        id=uuid.uuid4(),
        business_id=biz_id,
        title="Morning Flour Reel",
        status="draft",
        edl_json={
            "schema_version": "1.0",
            "video_clips": [
                {
                    "id": "clip-1",
                    "source_asset_id": str(asset_id),
                    "in_ms": 0,
                    "out_ms": 15000,
                    "speed": 1.0,
                    "crop_keyframes": [],
                }
            ],
        },
        edl_version=1,
        created_at=now,
        updated_at=now,
    )
    db.add(user)
    db.add(BusinessMember(business_id=biz_id, user_id=user.id, role="owner", created_at=now, updated_at=now))
    db.add(proj)

    headers = {"Authorization": f"Bearer {create_access_token(str(user.id))}", "X-Business-Id": str(biz_id)}
    other_headers = {"Authorization": f"Bearer {create_access_token(str(user.id))}", "X-Business-Id": str(other_biz_id)}

    async def _override_db():
        yield db

    app.dependency_overrides[get_async_db] = _override_db
    try:
        client = TestClient(app)

        # Cross-tenant denied (404)
        assert client.get(f"/projects/{proj.id}/edl", headers=other_headers).status_code == 404

        # Get EDL
        r_get = client.get(f"/projects/{proj.id}/edl", headers=headers)
        assert r_get.status_code == 200
        assert r_get.json()["edl_version"] == 1
        assert r_get.json()["edl"]["overlays"]["tailored_for_mark"]["preview_only"] is True

        # Save EDL increments version
        edl_data = r_get.json()["edl"]
        edl_data["captions"]["style_preset"] = "warm_pill"
        r_put = client.put(
            f"/projects/{proj.id}/edl",
            headers=headers,
            json={"expected_edl_version": 1, "edl": edl_data},
        )
        assert r_put.status_code == 200
        assert r_put.json()["edl_version"] == 2

        # Stale version returns 409 optimistic lock conflict
        r_stale = client.put(
            f"/projects/{proj.id}/edl",
            headers=headers,
            json={"expected_edl_version": 1, "edl": edl_data},
        )
        assert r_stale.status_code == 409
        assert r_stale.json()["code"] == "edl_version_conflict"

        # Analyze queues outbox event (asr.transcribe)
        r_an = client.post(
            f"/projects/{proj.id}/analyze",
            headers=headers,
            json={"language": "gu", "include_hook_check": True},
        )
        assert r_an.status_code == 202
        assert db.outbox[0].topic == "asr.transcribe"

        # Typed instruction returns preview requiring approval
        r_prev = client.post(
            f"/projects/{proj.id}/instructions/preview",
            headers=headers,
            json={"instruction": "zoom on the price"},
        )
        assert r_prev.status_code == 200
        assert r_prev.json()["requires_approval"] is True
        sid = r_prev.json()["suggestion"]["id"]

        # Suggestions list includes preview
        r_sug = client.get(f"/projects/{proj.id}/suggestions", headers=headers)
        assert r_sug.status_code == 200
        assert any(i["id"] == sid for i in r_sug.json()["items"])

        # Apply suggestion updates EDL non-destructively (adds punch-in keyframe, bumps edl_version)
        r_apply = client.post(f"/projects/{proj.id}/suggestions/{sid}/apply", headers=headers)
        assert r_apply.status_code == 200
        assert r_apply.json()["edl_version"] == 3
        keyframes = r_apply.json()["edl"]["video_clips"][0]["crop_keyframes"]
        assert len(keyframes) == 1 and keyframes[0]["scale"] == 1.12
    finally:
        app.dependency_overrides.clear()
