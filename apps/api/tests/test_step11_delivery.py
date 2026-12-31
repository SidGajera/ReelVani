"""Step 11 API tests: per-output job status, Content-Disposition download, ZIP enqueue, 7d share redirect, GET /projects."""
from __future__ import annotations

import uuid
from datetime import UTC, datetime
from typing import Any

from fastapi.testclient import TestClient

from app.core.security import create_access_token
from app.db.models.billing_ai_audit import AuditLog
from app.db.models.business import Business, BusinessMember
from app.db.models.jobs import OutboxEvent, RenderJob, RenderOutput
from app.db.models.media import Asset, Project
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


class _FakeDeliveryDb:
    def __init__(self) -> None:
        self.users: list[User] = []
        self.businesses: list[Business] = []
        self.members: list[BusinessMember] = []
        self.projects: list[Project] = []
        self.assets: list[Asset] = []
        self.jobs: list[RenderJob] = []
        self.outputs: list[RenderOutput] = []
        self.outbox: list[OutboxEvent] = []
        self.audit: list[AuditLog] = []

    def add(self, obj: Any) -> None:
        for cls, bucket in (
            (OutboxEvent, self.outbox),
            (AuditLog, self.audit),
        ):
            if isinstance(obj, cls):
                bucket.append(obj)
                return

    async def flush(self) -> None:
        pass

    async def commit(self) -> None:
        pass

    async def execute(self, _stmt: Any, _params: dict[str, Any] | None = None) -> None:
        return None

    async def scalars(self, stmt: Any) -> _Scalars:
        entity = stmt.column_descriptions[0]["entity"]
        table_map = {
            User: self.users,
            Business: self.businesses,
            BusinessMember: self.members,
            Project: self.projects,
            Asset: self.assets,
            RenderJob: self.jobs,
            RenderOutput: self.outputs,
        }
        rows = list(table_map.get(entity, []))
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


def test_step11_job_outputs_zip_download_disposition_share_link_and_projects() -> None:
    db = _FakeDeliveryDb()
    now = datetime.now(UTC)
    user = User(id=uuid.uuid4(), phone_e164="+919800005555", language="en", status="active", created_at=now, updated_at=now)
    biz_id = uuid.uuid4()
    proj_id = uuid.uuid4()
    job_id = uuid.uuid4()
    asset_id = uuid.uuid4()
    out_done_id = uuid.uuid4()
    out_fail_id = uuid.uuid4()

    db.users.append(user)
    db.businesses.append(Business(id=biz_id, owner_user_id=user.id, name="Delivery Mill", category="flour_mill", language_default="en", created_at=now, updated_at=now))
    db.members.append(BusinessMember(business_id=biz_id, user_id=user.id, role="owner", created_at=now, updated_at=now))
    db.projects.append(Project(id=proj_id, business_id=biz_id, title="Diwali Reel", status="ready", edl_json={}, edl_version=1, created_at=now, updated_at=now))
    db.assets.append(Asset(id=asset_id, business_id=biz_id, kind="export", storage_key=f"{biz_id}/{job_id}/exports/reel.mp4", bytes=12345, mime="video/mp4", status="ready", created_at=now, updated_at=now))
    db.jobs.append(
        RenderJob(
            id=job_id,
            business_id=biz_id,
            project_id=proj_id,
            state="partial",
            progress_pct=50,
            stage="partial",
            options_json={"outputs": [{"output_id": str(out_done_id), "variant": "9:16"}, {"output_id": str(out_fail_id), "variant": "1:1"}]},
            idempotency_key="step11-key-01",
            attempt=1,
            created_at=now,
            updated_at=now,
        )
    )
    db.outputs.append(RenderOutput(id=out_done_id, business_id=biz_id, render_job_id=job_id, kind="reel_mp4", asset_id=asset_id, state="done", created_at=now, updated_at=now))
    db.outputs.append(RenderOutput(id=out_fail_id, business_id=biz_id, render_job_id=job_id, kind="square_mp4", asset_id=None, state="failed", error_code="timeout", created_at=now, updated_at=now))

    token = create_access_token(str(user.id))
    headers = {"Authorization": f"Bearer {token}", "X-Business-Id": str(biz_id)}

    async def _override_db() -> Any:
        yield db

    app.dependency_overrides[get_async_db] = _override_db
    try:
        client = TestClient(app)

        # 1. GET /projects returns recent project list for Your Studio.
        lp = client.get("/projects", headers=headers)
        assert lp.status_code == 200
        assert lp.json()["items"][0]["title"] == "Diwali Reel"

        # 2. GET /jobs/{id} includes per-output bars, states, variants, asset_ids.
        gj = client.get(f"/jobs/{job_id}", headers=headers)
        assert gj.status_code == 200
        outputs = gj.json()["outputs"]
        assert len(outputs) == 2
        assert outputs[0]["state"] == "done" and outputs[0]["progress_pct"] == 100 and outputs[0]["asset_id"] == str(asset_id)
        assert outputs[1]["state"] == "failed" and outputs[1]["error_code"] == "timeout"

        # 3. POST /jobs/{id}/download-all enqueues worker ZIP job.
        dz = client.post(f"/jobs/{job_id}/download-all", headers=headers)
        assert dz.status_code == 202
        assert dz.json()["output_count"] == 1
        assert db.outbox[-1].topic == "export.zip_build"

        # 4. GET /assets/{id}/url?download=1 returns <=900s URL with download token.
        du = client.get(f"/assets/{asset_id}/url?download=1", headers=headers)
        assert du.status_code == 200
        assert du.json()["expires_in_seconds"] <= 900

        # 5. POST /assets/{id}/share-link creates 7-day link; GET /share/{tok} redirects to <=900s storage URL.
        sl = client.post(f"/assets/{asset_id}/share-link", headers=headers)
        assert sl.status_code == 200
        assert sl.json()["expires_in_seconds"] == 604_800
        assert sl.json()["reassurance"] == "Nothing posts without your approval. Easy undo anytime."
        share_path = "/share/" + sl.json()["share_url"].split("/share/", 1)[1]
        redir = client.get(share_path, follow_redirects=False)
        assert redir.status_code == 307
        assert "/local-storage/download/" in redir.headers["location"]

        # Tampered share token returns 403.
        bad = client.get("/share/bad.token", follow_redirects=False)
        assert bad.status_code == 403
    finally:
        app.dependency_overrides.clear()
