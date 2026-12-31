"""Step 13 security pass tests: strict schemas, rate limits, headers, CORS, signed URLs, cross-tenant 404."""
from __future__ import annotations

import ast
import time
import uuid
from datetime import UTC, datetime
from pathlib import Path
from typing import Any

import fakeredis.aioredis
import pytest
from fastapi.testclient import TestClient

from app.core.config import Settings
from app.core.errors import AppError
from app.core.security import create_access_token
from app.db.models.business import BusinessMember
from app.db.models.user import User
from app.db.session import get_async_db
from app.main import app
from app.services.rate_limit import RedisRateLimiter, enforce_request_rate_limits
from app.services.storage import (
    LocalStorageClient,
    safe_local_path,
    sign_local_token,
    verify_local_token,
)


def test_every_request_body_model_forbids_extra_fields() -> None:
    root = Path(__file__).resolve().parents[1] / "app"
    missing: list[str] = []
    for folder in (root / "schemas", root / "routers"):
        for path in sorted(folder.glob("*.py")):
            src = path.read_text(encoding="utf-8")
            tree = ast.parse(src)
            for node in tree.body:
                if isinstance(node, ast.ClassDef) and node.name.endswith("Body") and "Response" not in node.name:
                    seg = ast.get_source_segment(src, node) or ""
                    if "forbid" not in seg:
                        missing.append(f"{path.name}:{node.name}")
    assert missing == [], f"Request models missing extra='forbid': {missing}"


@pytest.mark.asyncio
async def test_redis_rate_limits_per_ip_user_and_endpoint() -> None:
    fake_redis = fakeredis.aioredis.FakeRedis(decode_responses=True)
    limiter = RedisRateLimiter(fake_redis)

    for _ in range(20):
        await enforce_request_rate_limits(
            limiter,
            method="POST",
            path="/v1/projects/abc/generate",
            ip="203.0.113.10",
            user_id="user-1",
        )
    with pytest.raises(AppError) as exc:
        await enforce_request_rate_limits(
            limiter,
            method="POST",
            path="/v1/projects/abc/generate",
            ip="203.0.113.10",
            user_id="user-1",
        )
    assert exc.value.status == 429
    assert exc.value.code == "rate_limited"
    assert exc.value.retry_after_seconds is not None and exc.value.retry_after_seconds > 0

    # Different IP and different user are unaffected.
    await enforce_request_rate_limits(
        limiter,
        method="POST",
        path="/v1/projects/abc/generate",
        ip="203.0.113.11",
        user_id="user-2",
    )
    await fake_redis.aclose()


def test_security_headers_cors_locked_and_hsts_on_prod(monkeypatch: pytest.MonkeyPatch) -> None:
    from app.core import config

    s = config.get_settings()
    client = TestClient(app)
    resp = client.get("/health")
    assert resp.headers["x-content-type-options"] == "nosniff"
    assert resp.headers["x-frame-options"] == "DENY"
    assert "frame-ancestors 'none'" in resp.headers["content-security-policy"]
    assert resp.headers["referrer-policy"] == "no-referrer"

    # Untrusted origin MUST NOT receive Access-Control-Allow-Origin.
    bad_cors = client.options(
        "/v1/app/config",
        headers={
            "Origin": "https://evil.example",
            "Access-Control-Request-Method": "GET",
        },
    )
    assert "access-control-allow-origin" not in bad_cors.headers

    monkeypatch.setattr(s, "app_env", "production")
    prod_resp = client.get("/health")
    assert "max-age=31536000" in prod_resp.headers["strict-transport-security"]


def test_signed_url_scope_expiry_and_no_traversal(tmp_path: Path) -> None:
    s = Settings(
        app_env="test",
        database_url="postgresql+asyncpg://reelvani_app@127.0.0.1:5432/reelvani_test",
        jwt_secret="test-secret-key-at-least-32-chars-long-0001",
        csrf_secret="test-csrf-secret-at-least-32-chars-long-0001",
        storage_driver="local",
        media_root=str(tmp_path),
        signed_url_ttl_seconds=900,
    )
    store = LocalStorageClient(s)
    # Signed URLs clamp expiry at <= 15 minutes (900 s).
    now_check = int(time.time())
    signed_url = store.presign_get_object("biz-a/asset-1/original", expires_in=9999)
    assert "/local-storage/download/" in signed_url
    embedded_tok = signed_url.rsplit("/local-storage/download/", 1)[1]
    embedded_data = verify_local_token(embedded_tok, expected_action="get_object", secret=s.jwt_secret)
    assert embedded_data["e"] <= now_check + 901

    # Path traversal rejected strictly.
    with pytest.raises(AppError) as trav_err:
        safe_local_path(tmp_path, "../etc/passwd")
    assert trav_err.value.status == 400

    secret = "test-secret-key-at-least-32-chars-long-0001"
    now_i = int(time.time())
    valid_tok = sign_local_token(action="get", key="biz-a/asset-1/original", expires_at=now_i + 60, secret=secret)
    data = verify_local_token(valid_tok, expected_action="get", secret=secret)
    assert data["k"] == "biz-a/asset-1/original"
    # Wrong scope rejected.
    with pytest.raises(AppError) as scope_err:
        verify_local_token(valid_tok, expected_action="put", secret=secret)
    assert scope_err.value.status == 403
    # Expired token rejected.
    exp_tok = sign_local_token(action="get", key="biz-a/asset-1/original", expires_at=now_i - 10, secret=secret)
    with pytest.raises(AppError) as exp_err:
        verify_local_token(exp_tok, expected_action="get", secret=secret)
    assert exp_err.value.status == 403 and exp_err.value.code == "signed_url_expired"
    # Tampered token rejected.
    with pytest.raises(AppError) as tamp_err:
        verify_local_token(valid_tok + "x", expected_action="get", secret=secret)
    assert tamp_err.value.status == 403


def test_cross_tenant_user_b_gets_404_on_user_a_business_resources() -> None:
    now = datetime.now(UTC)
    user_b = User(id=uuid.uuid4(), phone_e164="+919876599999", language="en", status="active", created_at=now, updated_at=now)
    biz_a_id = uuid.uuid4()
    proj_a_id = uuid.uuid4()
    asset_a_id = uuid.uuid4()
    job_a_id = uuid.uuid4()

    class _Scalars:
        def __init__(self, items: list[Any]) -> None:
            self._items = items

        def first(self) -> Any:
            return self._items[0] if self._items else None

        def all(self) -> list[Any]:
            return list(self._items)

    class _NoMembershipDb:
        async def execute(self, _stmt: Any, *_args: Any) -> Any:
            return None

        async def scalars(self, stmt: Any) -> _Scalars:
            entity = stmt.column_descriptions[0]["entity"]
            if entity is User:
                return _Scalars([user_b])
            if entity is BusinessMember:
                return _Scalars([])  # User B is NOT a member of Business A
            return _Scalars([])

    async def _override_db():
        yield _NoMembershipDb()

    app.dependency_overrides[get_async_db] = _override_db
    token_b = create_access_token(subject=str(user_b.id))
    hdrs = {"Authorization": f"Bearer {token_b}", "X-Business-Id": str(biz_a_id)}
    try:
        client = TestClient(app)
        for method, path in (
            ("GET", "/v1/brand-memory"),
            ("GET", "/v1/projects"),
            ("GET", f"/v1/projects/{proj_a_id}/edl"),
            ("GET", "/v1/assets"),
            ("GET", f"/v1/assets/{asset_a_id}/url"),
            ("GET", f"/v1/jobs/{job_a_id}"),
        ):
            r = client.request(method, path, headers=hdrs)
            assert r.status_code == 404, f"{method} {path} returned {r.status_code} instead of 404"
            assert r.json()["code"] == "business_not_found"
    finally:
        app.dependency_overrides.clear()


def test_data_export_endpoint_and_ci_security_jobs() -> None:
    now = datetime.now(UTC)
    user = User(id=uuid.uuid4(), phone_e164="+919876588888", first_name="Asha", language="gu", status="active", created_at=now, updated_at=now)

    class _Scalars:
        def __init__(self, items: list[Any]) -> None:
            self._items = items

        def first(self) -> Any:
            return self._items[0] if self._items else None

        def all(self) -> list[Any]:
            return list(self._items)

    class _ExportDb:
        def __init__(self) -> None:
            self.audits: list[Any] = []

        def add(self, obj: Any) -> None:
            self.audits.append(obj)

        async def commit(self) -> None:
            pass

        async def scalars(self, stmt: Any) -> _Scalars:
            entity = stmt.column_descriptions[0]["entity"]
            if entity is User:
                return _Scalars([user])
            return _Scalars([])

    db = _ExportDb()

    async def _override_db():
        yield db

    app.dependency_overrides[get_async_db] = _override_db
    token = create_access_token(subject=str(user.id))
    try:
        client = TestClient(app)
        resp = client.get("/v1/me/export", headers={"Authorization": f"Bearer {token}"})
        assert resp.status_code == 200
        assert "attachment" in resp.headers["content-disposition"]
        assert resp.json()["user"]["first_name"] == "Asha"
        assert len(db.audits) == 1
    finally:
        app.dependency_overrides.clear()

    ci_yml = (Path(__file__).resolve().parents[3] / ".github" / "workflows" / "ci.yml").read_text(encoding="utf-8")
    assert "pip-audit" in ci_yml
    assert "npm audit --audit-level=high" in ci_yml
    assert "gitleaks/gitleaks-action@v2" in ci_yml
