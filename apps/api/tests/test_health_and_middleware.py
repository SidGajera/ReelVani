import json
import logging

from fastapi import APIRouter
from fastapi.testclient import TestClient

from app.core.config import Settings
from app.core.http_client import build_timeout, create_async_http_client
from app.core.logging import JsonFormatter, reset_request_id, set_request_id
from app.main import app
from app.routers import health as health_router
from app.schemas.health import DependencyStatus


def test_liveness_health_and_headers() -> None:
    client = TestClient(app)
    res = client.get("/health", headers={"X-Request-ID": "rid-health-1"})
    assert res.status_code == 200
    assert res.json() == {"status": "ok"}
    assert res.headers["x-request-id"] == "rid-health-1"
    assert res.headers["cache-control"] == "no-store"
    assert res.headers["x-content-type-options"] == "nosniff"
    assert res.headers["referrer-policy"] == "no-referrer"
    assert "x-response-time-ms" in res.headers


def test_ready_ok_when_dependencies_healthy(monkeypatch) -> None:
    async def ok() -> DependencyStatus:
        return DependencyStatus(status="ok", detail="ok")

    monkeypatch.setattr(health_router, "_check_postgres", ok)
    monkeypatch.setattr(health_router, "_check_redis", ok)
    monkeypatch.setattr(health_router, "_check_storage", ok)

    res = TestClient(app).get("/ready")
    assert res.status_code == 200
    body = res.json()
    assert body["status"] == "ok"
    assert body["checks"] == {
        "postgres": {"status": "ok", "detail": "ok"},
        "redis": {"status": "ok", "detail": "ok"},
        "storage": {"status": "ok", "detail": "ok"},
    }


def test_ready_returns_503_when_dependency_fails(monkeypatch) -> None:
    async def ok() -> DependencyStatus:
        return DependencyStatus(status="ok", detail="ok")

    async def down() -> DependencyStatus:
        return DependencyStatus(status="error", detail="unreachable")

    monkeypatch.setattr(health_router, "_check_postgres", ok)
    monkeypatch.setattr(health_router, "_check_redis", down)
    monkeypatch.setattr(health_router, "_check_storage", ok)

    res = TestClient(app).get("/ready")
    assert res.status_code == 503
    body = res.json()
    assert body["status"] == "degraded"
    assert body["checks"]["redis"]["status"] == "error"


def test_json_formatter_emits_request_id() -> None:
    token = set_request_id("req-abc-123")
    try:
        formatter = JsonFormatter()
        record = logging.LogRecord(
            name="reelvani.test",
            level=logging.INFO,
            pathname=__file__,
            lineno=1,
            msg="hello",
            args=(),
            exc_info=None,
        )
        parsed = json.loads(formatter.format(record))
        assert parsed["request_id"] == "req-abc-123"
        assert parsed["message"] == "hello"
        assert parsed["level"] == "INFO"
        assert "timestamp" in parsed
    finally:
        reset_request_id(token)


def test_slow_request_logged_as_warning(caplog, monkeypatch) -> None:
    monkeypatch.setattr(
        "app.core.middleware.get_settings",
        lambda: Settings(app_env="test", slow_request_threshold_ms=50),
    )
    probe_router = APIRouter()

    @probe_router.get("/__test_slow_probe")
    async def slow_probe() -> dict[str, str]:
        import asyncio

        await asyncio.sleep(0.07)
        return {"ok": "yes"}

    if not any(getattr(r, "path", None) == "/__test_slow_probe" for r in app.routes):
        app.include_router(probe_router)

    with caplog.at_level(logging.WARNING, logger="reelvani.access"):
        res = TestClient(app).get("/__test_slow_probe")
    assert res.status_code == 200
    assert any(rec.message == "slow request" for rec in caplog.records)


def test_compression_middleware_supports_gzip_and_brotli() -> None:
    probe_router = APIRouter()

    @probe_router.get("/__test_large_json")
    async def large_json() -> dict[str, str]:
        return {"payload": "reelvani " * 200}

    if not any(getattr(r, "path", None) == "/__test_large_json" for r in app.routes):
        app.include_router(probe_router)

    client = TestClient(app)
    res_br = client.get("/__test_large_json", headers={"Accept-Encoding": "br"})
    assert res_br.status_code == 200
    assert res_br.headers.get("content-encoding") == "br"

    res_gz = client.get("/__test_large_json", headers={"Accept-Encoding": "gzip"})
    assert res_gz.status_code == 200
    assert res_gz.headers.get("content-encoding") == "gzip"


async def test_http_client_enforces_timeouts() -> None:
    timeout = build_timeout(7.5)
    assert timeout.read == 7.5
    assert timeout.connect == 5.0
    async with create_async_http_client(4.0) as client:
        assert client.timeout.read == 4.0
        assert client.timeout.connect == 4.0


def test_postgres_url_conversions() -> None:
    s = Settings(
        app_env="test",
        database_url="postgresql://reelvani_app:p@localhost:5432/reelvani",
        migration_database_url="postgresql+asyncpg://reelvani_owner:p@localhost:5432/reelvani",
    )
    assert s.async_database_url == "postgresql+asyncpg://reelvani_app:p@localhost:5432/reelvani"
    assert s.sync_database_url == "postgresql+psycopg://reelvani_app:p@localhost:5432/reelvani"
    assert s.migration_sync_database_url == "postgresql+psycopg://reelvani_owner:p@localhost:5432/reelvani"


async def test_ready_logs_redacted_exception_details(caplog, monkeypatch) -> None:
    async def boom_pg() -> None:
        raise RuntimeError("connect failed postgresql+asyncpg://reelvani:topsecret@localhost:5432/db password=xyz")

    class _FakeSession:
        async def __aenter__(self):
            return self

        async def __aexit__(self, *_args):
            return None

        async def execute(self, _stmt):
            await boom_pg()

    monkeypatch.setattr(health_router, "AsyncSessionLocal", lambda: _FakeSession())
    with caplog.at_level(logging.WARNING, logger="reelvani.health"):
        res = await health_router._check_postgres()
    assert res.status == "error"
    assert res.detail == "unreachable"
    text = " ".join(r.getMessage() for r in caplog.records)
    assert "RuntimeError" in text
    assert "topsecret" not in text
    assert "xyz" not in text
    assert "***" in text
