"""Step 5 media upload tests: magic bytes, oversize, resume, tenant isolation, 150 KB list budget."""
from __future__ import annotations

import uuid
from datetime import UTC, datetime
from typing import Any

import pytest
from fastapi.testclient import TestClient

from app.core.config import Settings
from app.core.security import create_access_token
from app.db.models.business import Business, BusinessMember
from app.db.models.jobs import OutboxEvent
from app.db.models.media import Asset
from app.db.models.user import User
from app.db.session import get_async_db
from app.main import app
from app.routers.assets import get_storage_client
from app.services.storage import CompletedPart, check_disk_guard
from app.services.upload_validation import sniff_magic_mime, verify_magic_bytes_match


class _FakeStorage:
    def __init__(self) -> None:
        self.uploads: dict[str, tuple[str, str]] = {}
        self.completed: dict[str, list[CompletedPart]] = {}
        self.signed_gets: list[tuple[str, int]] = []

    def create_multipart_upload(self, key: str, content_type: str) -> str:
        uid = f"mpu-{len(self.uploads) + 1}"
        self.uploads[uid] = (key, content_type)
        return uid

    def presign_upload_part(self, key: str, upload_id: str, part_number: int, expires_in: int) -> str:
        return f"https://storage.local/{key}?uploadId={upload_id}&partNumber={part_number}&exp={expires_in}"

    def complete_multipart_upload(self, key: str, upload_id: str, parts: list[CompletedPart]) -> None:
        _ = (key, upload_id)
        self.completed[upload_id] = list(parts)

    def presign_put_object(self, key: str, content_type: str, expires_in: int) -> str:
        _ = content_type
        return f"https://storage.local/{key}?put=1&exp={expires_in}"

    def presign_get_object(
        self,
        key: str,
        expires_in: int,
        download_filename: str | None = None,
    ) -> str:
        _ = download_filename
        self.signed_gets.append((key, expires_in))
        return f"https://storage.local/{key}?get=1&exp={expires_in}"

    def head_object_bytes(self, key: str) -> int:
        _ = key
        return 1024


class _Scalars:
    def __init__(self, items: list[Any]) -> None:
        self._items = items

    def first(self) -> Any:
        return self._items[0] if self._items else None

    def all(self) -> list[Any]:
        return list(self._items)


class _FakeDb:
    def __init__(self) -> None:
        self.users: list[User] = []
        self.businesses: list[Business] = []
        self.members: list[BusinessMember] = []
        self.assets: list[Asset] = []
        self.outbox: list[OutboxEvent] = []

    def add(self, obj: Any) -> None:
        if isinstance(obj, User):
            self.users.append(obj)
        elif isinstance(obj, Business):
            self.businesses.append(obj)
        elif isinstance(obj, BusinessMember):
            self.members.append(obj)
        elif isinstance(obj, Asset):
            self.assets.append(obj)
        elif isinstance(obj, OutboxEvent):
            self.outbox.append(obj)
        else:
            raise AssertionError(f"Unexpected model: {type(obj)}")

    async def commit(self) -> None:
        pass

    async def execute(self, _stmt: Any, _params: dict[str, Any] | None = None) -> None:
        return None

    async def scalars(self, stmt: Any) -> _Scalars:
        entity = stmt.column_descriptions[0]["entity"]
        rows: list[Any]
        if entity is User:
            rows = list(self.users)
        elif entity is BusinessMember:
            rows = list(self.members)
        elif entity is Asset:
            rows = list(self.assets)
        else:
            raise AssertionError(f"Unexpected entity: {entity}")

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


def test_rejects_renamed_exe_magic_bytes() -> None:
    exe_header = b"MZ\x90\x00\x03\x00\x00\x00\x04\x00\x00\x00"
    assert sniff_magic_mime(exe_header).ok is False
    assert verify_magic_bytes_match(exe_header, "video/mp4").reason == "executable_or_archive_rejected"
    assert verify_magic_bytes_match(exe_header, "image/jpeg").reason == "executable_or_archive_rejected"

    mp4_header = b"\x00\x00\x00\x20ftypisom\x00\x00\x02\x00"
    assert verify_magic_bytes_match(mp4_header, "video/mp4").ok is True
    assert verify_magic_bytes_match(mp4_header, "image/png").reason == "mime_mismatch"


def test_disk_guard_warn_and_reject(monkeypatch: pytest.MonkeyPatch) -> None:
    class _Usage:
        def __init__(self, used: int, total: int) -> None:
            self.used = used
            self.total = total

    s = Settings(
        app_env="test",
        database_url="postgresql+asyncpg://reelvani_app@127.0.0.1:5432/reelvani_test",
        disk_warn_pct=70.0,
        disk_reject_pct=85.0,
    )
    monkeypatch.setattr("app.services.storage.shutil.disk_usage", lambda _p: _Usage(75, 100))
    st_warn = check_disk_guard(s)
    assert st_warn.warning is True and st_warn.rejected is False

    monkeypatch.setattr("app.services.storage.shutil.disk_usage", lambda _p: _Usage(88, 100))
    st_rej = check_disk_guard(s)
    assert st_rej.rejected is True


def test_upload_resume_oversize_tenant_isolation_and_list_budget() -> None:
    db = _FakeDb()
    storage = _FakeStorage()
    now = datetime.now(UTC)

    user_a = User(id=uuid.uuid4(), phone_e164="+919800000010", language="gu", status="active", created_at=now, updated_at=now)
    user_b = User(id=uuid.uuid4(), phone_e164="+919800000020", language="hi", status="active", created_at=now, updated_at=now)
    biz_a = Business(id=uuid.uuid4(), owner_user_id=user_a.id, name="Shop A", created_at=now, updated_at=now)
    biz_b = Business(id=uuid.uuid4(), owner_user_id=user_b.id, name="Shop B", created_at=now, updated_at=now)
    db.add(user_a)
    db.add(user_b)
    db.add(biz_a)
    db.add(biz_b)
    db.add(BusinessMember(business_id=biz_a.id, user_id=user_a.id, role="owner", created_at=now, updated_at=now))
    db.add(BusinessMember(business_id=biz_b.id, user_id=user_b.id, role="owner", created_at=now, updated_at=now))

    headers_a = {"Authorization": f"Bearer {create_access_token(str(user_a.id))}", "X-Business-Id": str(biz_a.id)}
    headers_b = {"Authorization": f"Bearer {create_access_token(str(user_b.id))}", "X-Business-Id": str(biz_b.id)}

    async def _override_db():
        yield db

    app.dependency_overrides[get_async_db] = _override_db
    app.dependency_overrides[get_storage_client] = lambda: storage
    try:
        client = TestClient(app)

        # Reject oversize (> 500 MB) and over-duration (> 3 minutes)
        r_big = client.post(
            "/assets/uploads",
            headers=headers_a,
            json={"kind": "source_video", "mime": "video/mp4", "bytes": 500 * 1024 * 1024 + 1},
        )
        assert r_big.status_code == 422

        r_long = client.post(
            "/assets/uploads",
            headers=headers_a,
            json={"kind": "source_video", "mime": "video/mp4", "bytes": 10_000_000, "duration_ms": 181_000},
        )
        assert r_long.status_code == 422
        assert r_long.json()["code"] == "video_too_long"

        # Create multipart upload (2 parts -> simulates interrupted upload resumed by completing both parts)
        r_up = client.post(
            "/assets/uploads",
            headers=headers_a,
            json={"kind": "source_video", "mime": "video/mp4", "bytes": 18 * 1024 * 1024, "duration_ms": 45_000},
        )
        assert r_up.status_code == 201
        up = r_up.json()
        assert up["storage_key"].startswith(f"{biz_a.id}/{up['asset_id']}/original")
        assert len(up["parts"]) == 2
        assert up["expires_in_seconds"] <= 900

        # Resume & complete multipart upload -> queues worker verification outbox event
        r_comp = client.post(
            f"/assets/uploads/{up['asset_id']}/complete",
            headers=headers_a,
            json={
                "upload_id": up["upload_id"],
                "parts": [
                    {"part_number": 1, "etag": '"etag-1"'},
                    {"part_number": 2, "etag": '"etag-2"'},
                ],
                "width": 1080,
                "height": 1920,
            },
        )
        assert r_comp.status_code == 200
        assert r_comp.json()["verification_queued"] is True
        assert db.outbox[0].topic == "asset.verify_and_process"

        # Simulate worker marking asset ready and adding a thumbnail row
        db.assets[0].status = "ready"
        db.add(
            Asset(
                id=uuid.uuid4(),
                business_id=biz_a.id,
                kind="thumbnail",
                storage_key=f"{biz_a.id}/{up['asset_id']}/thumb.jpg",
                bytes=48_000,
                mime="image/jpeg",
                width=320,
                height=568,
                status="ready",
                created_at=now,
                updated_at=now,
            )
        )

        # List response returns only 320 variant and respects 150 KB image budget
        r_list = client.get("/assets", headers=headers_a)
        assert r_list.status_code == 200
        for item in r_list.json()["items"]:
            if item["thumbnail_320_bytes"] is not None:
                assert item["thumbnail_320_bytes"] <= 150 * 1024

        # Tenant A signs its own URL cleanly (<= 15 min)
        r_url_a = client.get(f"/assets/{up['asset_id']}/url", headers=headers_a)
        assert r_url_a.status_code == 200
        assert r_url_a.json()["expires_in_seconds"] <= 900

        # Tenant B CANNOT sign URL, complete, or delete Tenant A's asset (404)
        assert client.get(f"/assets/{up['asset_id']}/url", headers=headers_b).status_code == 404
        assert client.delete(f"/assets/{up['asset_id']}", headers=headers_b).status_code == 404

        # Soft delete by owner removes it from gallery list
        assert client.delete(f"/assets/{up['asset_id']}", headers=headers_a).status_code == 204
        remaining_ids = [i["id"] for i in client.get("/assets", headers=headers_a).json()["items"]]
        assert up["asset_id"] not in remaining_ids
    finally:
        app.dependency_overrides.clear()
