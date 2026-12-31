"""Tests for Mobile API Readiness (points 1 through 8)."""
from __future__ import annotations

import uuid
from datetime import UTC, datetime, timedelta
from pathlib import Path
from typing import Any

import pytest
from fastapi.testclient import TestClient

from app.core.errors import AppError, ErrorCode
from app.core.http_cache import (
    compute_etag,
    decode_cursor,
    encode_cursor,
    etag_matches,
    is_version_below,
)
from app.core.security import create_access_token, hash_code
from app.db.models.billing_ai_audit import AuditLog
from app.db.models.jobs import OutboxEvent
from app.db.models.user import DevicePushToken, IdempotencyKey, OtpCode, RefreshToken, User
from app.db.session import get_async_db
from app.main import app
from app.services.idempotency import (
    build_scope_key,
    check_idempotency,
    hash_request_body,
    store_idempotency,
)


class _Scalars:
    def __init__(self, items: list[Any]) -> None:
        self._items = items

    def first(self) -> Any:
        return self._items[0] if self._items else None

    def all(self) -> list[Any]:
        return list(self._items)


class _FakeResult:
    def __init__(self, rowcount: int = 0) -> None:
        self.rowcount = rowcount


class _FakeMobileDb:
    def __init__(
        self,
        *,
        user: User,
        sessions: list[RefreshToken] | None = None,
        otps: list[OtpCode] | None = None,
    ) -> None:
        self.user = user
        self.sessions = list(sessions or [])
        self.otps = list(otps or [])
        self.push_tokens: list[DevicePushToken] = []
        self.idempotency: list[IdempotencyKey] = []
        self.outbox: list[OutboxEvent] = []
        self.audits: list[AuditLog] = []

    def add(self, obj: Any) -> None:
        if isinstance(obj, DevicePushToken):
            self.push_tokens.append(obj)
        elif isinstance(obj, IdempotencyKey):
            self.idempotency.append(obj)
        elif isinstance(obj, OutboxEvent):
            self.outbox.append(obj)
        elif isinstance(obj, AuditLog):
            self.audits.append(obj)

    async def commit(self) -> None:
        pass

    async def execute(self, stmt: Any) -> _FakeResult:
        sql = str(stmt).lower()
        if "update refresh_tokens" in sql:
            n = 0
            for s in self.sessions:
                if s.revoked_at is None:
                    s.revoked_at = datetime.now(UTC)
                    n += 1
            return _FakeResult(rowcount=n)
        if "delete from device_push_tokens" in sql:
            n = len(self.push_tokens)
            self.push_tokens.clear()
            return _FakeResult(rowcount=n)
        return _FakeResult(rowcount=0)

    async def scalars(self, stmt: Any) -> _Scalars:
        entity = stmt.column_descriptions[0]["entity"]
        if entity is User:
            return _Scalars([self.user])
        if entity is RefreshToken:
            active = [s for s in self.sessions if s.revoked_at is None]
            return _Scalars(active)
        if entity is DevicePushToken:
            return _Scalars(self.push_tokens)
        if entity is OtpCode:
            return _Scalars([o for o in self.otps if o.consumed_at is None])
        if entity is IdempotencyKey:
            params = stmt.compile().params
            key = next((v for v in params.values() if isinstance(v, str)), None)
            return _Scalars([k for k in self.idempotency if k.scope_key == key])
        return _Scalars([])


def test_app_config_and_version_gate_426(monkeypatch: pytest.MonkeyPatch) -> None:
    from app.core import config

    s = config.get_settings()
    monkeypatch.setattr(s, "min_app_version", "2.0.0")
    monkeypatch.setattr(s, "latest_app_version", "2.1.0")
    client = TestClient(app)

    cfg = client.get("/v1/app/config")
    assert cfg.status_code == 200
    assert cfg.json()["min_app_version"] == "2.0.0"
    assert cfg.json()["latest_app_version"] == "2.1.0"
    assert isinstance(cfg.json()["maintenance"], bool)

    blocked = client.get("/v1/me", headers={"X-App-Version": "1.9.9"})
    assert blocked.status_code == 426
    assert blocked.json()["code"] == "app_update_required"
    assert "request_id" in blocked.json()

    # Exempt endpoint /v1/app/config still returns 200 even on old app version.
    exempt = client.get("/v1/app/config", headers={"X-App-Version": "1.0.0"})
    assert exempt.status_code == 200
    assert is_version_below("1.9.9", "2.0.0") is True
    assert is_version_below("2.0.0", "2.0.0") is False


def test_sessions_revoked_401_push_tokens_and_logout_all() -> None:
    now = datetime.now(UTC)
    user = User(id=uuid.uuid4(), phone_e164="+919876500001", language="en", status="active", created_at=now, updated_at=now)
    fam_id = uuid.uuid4()
    sess = RefreshToken(
        id=uuid.uuid4(),
        user_id=user.id,
        family_id=fam_id,
        token_hash="h" * 64,
        expires_at=now + timedelta(days=30),
        revoked_at=None,
        device_id=uuid.uuid4(),
        platform="android",
        app_version="1.2.0",
        last_seen_at=now,
        created_at=now,
        updated_at=now,
    )
    db = _FakeMobileDb(user=user, sessions=[sess])

    async def _override_db():
        yield db

    app.dependency_overrides[get_async_db] = _override_db
    token = create_access_token(subject=str(user.id), session_id=str(fam_id))
    hdrs = {"Authorization": f"Bearer {token}"}
    try:
        client = TestClient(app)

        # List sessions
        r_list = client.get("/v1/me/sessions", headers=hdrs)
        assert r_list.status_code == 200
        assert len(r_list.json()["items"]) == 1
        assert r_list.json()["items"][0]["platform"] == "android"

        # Register push token
        r_push = client.post(
            "/v1/me/push-tokens",
            headers=hdrs,
            json={"platform": "android", "token": "fcm_device_token_1234567890"},
        )
        assert r_push.status_code == 200
        assert len(db.push_tokens) == 1

        # Logout-all revokes sessions and deletes push tokens
        r_all = client.post("/v1/auth/logout-all", headers=hdrs)
        assert r_all.status_code == 200
        assert r_all.json()["revoked_sessions"] == 1
        assert len(db.push_tokens) == 0

        # Subsequent request with revoked session JWT MUST return 401 session_revoked
        r_rev = client.get("/v1/me/sessions", headers=hdrs)
        assert r_rev.status_code == 401
        assert r_rev.json()["code"] == "session_revoked"
    finally:
        app.dependency_overrides.clear()


@pytest.mark.asyncio
async def test_idempotency_key_replay_and_422_mismatch() -> None:
    now = datetime.now(UTC)
    user = User(id=uuid.uuid4(), phone_e164="+919876500002", language="en", status="active", created_at=now, updated_at=now)
    db = _FakeMobileDb(user=user)
    scope = build_scope_key(str(user.id), "POST", "/projects", "idem-123")
    h1 = hash_request_body({"title": "Reel 1"})
    h2 = hash_request_body({"title": "Reel 2"})

    assert await check_idempotency(db, scope_key=scope, request_hash=h1, now=now) is None  # type: ignore[arg-type]
    await store_idempotency(
        db,  # type: ignore[arg-type]
        scope_key=scope,
        request_hash=h1,
        status_code=201,
        response_json={"project_id": "p1"},
        now=now,
    )
    replay = await check_idempotency(db, scope_key=scope, request_hash=h1, now=now)  # type: ignore[arg-type]
    assert replay == (201, {"project_id": "p1"})

    with pytest.raises(AppError) as err:
        await check_idempotency(db, scope_key=scope, request_hash=h2, now=now)  # type: ignore[arg-type]
    assert err.value.status == 422
    assert err.value.code == ErrorCode.IDEMPOTENCY_KEY_CONFLICT.value


def test_delete_v1_me_otp_reconfirm_grace_revoke_and_audit() -> None:
    now = datetime.now(UTC)
    user = User(id=uuid.uuid4(), phone_e164="+919876500003", language="en", status="active", created_at=now, updated_at=now)
    otp = OtpCode(
        id=uuid.uuid4(),
        phone_e164=user.phone_e164,
        code_hash=hash_code("654321"),
        expires_at=now + timedelta(minutes=5),
        attempts=0,
        consumed_at=None,
        created_at=now,
        updated_at=now,
    )
    sess = RefreshToken(
        id=uuid.uuid4(),
        user_id=user.id,
        family_id=uuid.uuid4(),
        token_hash="k" * 64,
        expires_at=now + timedelta(days=30),
        revoked_at=None,
        created_at=now,
        updated_at=now,
    )
    db = _FakeMobileDb(user=user, sessions=[sess], otps=[otp])

    async def _override_db():
        yield db

    app.dependency_overrides[get_async_db] = _override_db
    token = create_access_token(subject=str(user.id))
    try:
        client = TestClient(app)
        resp = client.request(
            "DELETE",
            "/v1/me",
            headers={"Authorization": f"Bearer {token}"},
            json={"otp_code": "654321"},
        )
        assert resp.status_code == 202
        assert resp.json()["status"] == "scheduled"
        assert resp.json()["revoked_sessions"] == 1
        assert user.status == "deleted"
        assert user.deletion_scheduled_for is not None
        assert any(o.topic == "account.purge" for o in db.outbox)
        assert any(a.action == "account.deletion_requested" for a in db.audits)
    finally:
        app.dependency_overrides.clear()


def test_etag_cursor_openapi_error_enum_and_ci_dart_job() -> None:
    etag = compute_etag(b'{"ok":true}')
    assert etag_matches(etag, etag) is True
    assert etag_matches('"other"', etag) is False

    now = datetime(2026, 12, 31, 10, 0, tzinfo=UTC)
    uid = uuid.uuid4()
    cur = encode_cursor(now, uid)
    assert decode_cursor(cur) == (now, uid)

    app.openapi_schema = None
    spec = app.openapi()
    schemas = spec["components"]["schemas"]
    assert "ErrorCode" in schemas
    assert "app_update_required" in schemas["ErrorCode"]["enum"]
    assert "session_revoked" in schemas["ErrorCode"]["enum"]
    assert "idempotency_key_conflict" in schemas["ErrorCode"]["enum"]
    assert "ApiErrorResponse" in schemas
    assert "/v1/app/config" in spec["paths"]
    assert "/v1/me/sessions" in spec["paths"]
    assert "/v1/me/push-tokens" in spec["paths"]
    assert "/v1/auth/logout-all" in spec["paths"]
    assert "/v1/me" in spec["paths"]

    ci_yml = (Path(__file__).resolve().parents[3] / ".github" / "workflows" / "ci.yml").read_text(encoding="utf-8")
    assert "git diff --exit-code packages/shared-contracts/openapi.json" in ci_yml
    assert "dart-client:" in ci_yml
    assert "dart-dio" in ci_yml
