"""Comprehensive Step 3 auth tests (uses an in-memory async session test double).

Covers: OTP request outbox queueing, 30s cooldown, phone/IP rate limits, wrong code,
expired code, brute force lockout (5 attempts), user-only creation on first verify,
refresh rotation, reuse revoking token family, logout + audit logs, GET /me,
get_current_business (404 non-member + set_config('app.business_id', ..., true)),
SMS timeout/retry/fallback, and auth metrics.
"""
from __future__ import annotations

import uuid
from datetime import UTC, datetime, timedelta
from typing import Any

import httpx
import pytest
from fastapi import Depends
from fastapi.testclient import TestClient

from app.core.config import Settings
from app.core.errors import AppError
from app.core.security import decode_access_token, hash_code, hash_token
from app.db.models.billing_ai_audit import AuditLog
from app.db.models.business import Business, BusinessMember
from app.db.models.jobs import OutboxEvent
from app.db.models.user import OtpCode, RefreshToken, User
from app.db.session import get_async_db
from app.deps.auth import BusinessContext, get_current_business, get_rate_limiter
from app.main import app
from app.services.auth import request_otp, rotate_refresh_token, verify_otp
from app.services.auth_metrics import get_auth_metrics_snapshot, reset_auth_metrics
from app.services.sms import ConsoleSmsSender, send_sms_with_fallback


class _ScalarResult:
    def __init__(self, items: list[Any]) -> None:
        self._items = items

    def first(self) -> Any:
        return self._items[0] if self._items else None

    def all(self) -> list[Any]:
        return list(self._items)


class _ExecuteResult:
    def __init__(self, rows: list[Any]) -> None:
        self._rows = rows

    def all(self) -> list[Any]:
        return list(self._rows)


class FakeAsyncSession:
    """Minimal async session double for testing auth logic in memory."""

    def __init__(self) -> None:
        self.otp_codes: list[OtpCode] = []
        self.users: list[User] = []
        self.businesses: list[Business] = []
        self.members: list[BusinessMember] = []
        self.refresh_tokens: list[RefreshToken] = []
        self.outbox_events: list[OutboxEvent] = []
        self.audit_logs: list[AuditLog] = []
        self.set_config_calls: list[tuple[str, str]] = []
        self.commits = 0

    def add(self, obj: Any) -> None:
        if isinstance(obj, OtpCode):
            self.otp_codes.append(obj)
        elif isinstance(obj, User):
            self.users.append(obj)
        elif isinstance(obj, Business):
            self.businesses.append(obj)
        elif isinstance(obj, BusinessMember):
            self.members.append(obj)
        elif isinstance(obj, RefreshToken):
            self.refresh_tokens.append(obj)
        elif isinstance(obj, OutboxEvent):
            self.outbox_events.append(obj)
        elif isinstance(obj, AuditLog):
            self.audit_logs.append(obj)
        else:
            raise AssertionError(f"Unsupported model in FakeAsyncSession: {type(obj)}")

    async def flush(self) -> None:
        pass

    async def commit(self) -> None:
        self.commits += 1

    def _extract_eq_and_is_none(self, stmt: Any) -> tuple[dict[str, Any], set[str]]:
        eq: dict[str, Any] = {}
        is_none: set[str] = set()
        for crit in getattr(stmt, "_where_criteria", ()):
            op_name = getattr(getattr(crit, "operator", None), "__name__", "")
            left = getattr(crit, "left", None)
            right = getattr(crit, "right", None)
            col_name = getattr(left, "name", None)
            if not col_name:
                continue
            if op_name == "eq" and hasattr(right, "value"):
                eq[col_name] = right.value
            elif op_name == "is_" and getattr(right, "value", "SENTINEL") is None:
                is_none.add(col_name)
        return eq, is_none

    def _table_rows(self, model: Any) -> list[Any]:
        if model is OtpCode:
            return list(self.otp_codes)
        if model is User:
            return list(self.users)
        if model is RefreshToken:
            return list(self.refresh_tokens)
        if model is BusinessMember:
            return list(self.members)
        if model is Business:
            return list(self.businesses)
        raise AssertionError(f"Unsupported select target: {model}")

    async def scalars(self, stmt: Any) -> _ScalarResult:
        model = stmt.column_descriptions[0]["entity"]
        rows = self._table_rows(model)
        eq, is_none = self._extract_eq_and_is_none(stmt)
        matched = [
            row
            for row in rows
            if all(getattr(row, k) == v for k, v in eq.items())
            and all(getattr(row, k) is None for k in is_none)
        ]
        if model is OtpCode:
            matched.sort(key=lambda r: r.created_at, reverse=True)
        return _ScalarResult(matched)

    async def execute(self, stmt: Any, params: dict[str, Any] | None = None) -> _ExecuteResult:
        raw_sql = str(stmt)
        if "set_config" in raw_sql and params:
            self.set_config_calls.append((params["key"], params["val"]))
            return _ExecuteResult([])

        if raw_sql.upper().startswith("UPDATE"):
            model = stmt.table
            if model.name == "refresh_tokens":
                eq, is_none = self._extract_eq_and_is_none(stmt)
                values = {col.name: val.value for col, val in stmt._values.items()}
                for tok in self.refresh_tokens:
                    if all(getattr(tok, k) == v for k, v in eq.items()) and all(
                        getattr(tok, k) is None for k in is_none
                    ):
                        for vk, vv in values.items():
                            setattr(tok, vk, vv)
            return _ExecuteResult([])

        # list_user_businesses join query
        eq, _ = self._extract_eq_and_is_none(stmt)
        user_id = eq.get("user_id")
        biz_map = {b.id: b for b in self.businesses if b.deleted_at is None}
        rows = [
            (m.business_id, biz_map[m.business_id].name, m.role)
            for m in self.members
            if m.user_id == user_id and m.business_id in biz_map
        ]
        return _ExecuteResult(rows)


class FakeRateLimiter:
    def __init__(self) -> None:
        self.counts: dict[str, int] = {}

    async def check_and_increment(self, bucket: str, limit: int, window_seconds: int) -> None:
        self.counts[bucket] = self.counts.get(bucket, 0) + 1
        if self.counts[bucket] > limit:
            raise AppError(429, "rate_limited", "Too many requests", retry_after_seconds=window_seconds)


def _test_settings() -> Settings:
    return Settings(
        app_env="test",
        database_url="postgresql+asyncpg://reelvani_app@127.0.0.1:5432/reelvani_test",
        jwt_secret="test-secret-key-at-least-32-chars-long-0001",
        csrf_secret="test-csrf-secret-at-least-32-chars-long-0001",
        otp_ttl_seconds=300,
        otp_max_attempts=5,
        otp_resend_cooldown_seconds=30,
        otp_phone_limit_per_hour=5,
        otp_ip_limit_per_hour=20,
    )


@pytest.fixture(autouse=True)
def _reset_metrics() -> None:
    reset_auth_metrics()


@pytest.fixture
def fake_db() -> FakeAsyncSession:
    return FakeAsyncSession()


@pytest.fixture
def fake_limiter() -> FakeRateLimiter:
    return FakeRateLimiter()


@pytest.fixture
def client(fake_db: FakeAsyncSession, fake_limiter: FakeRateLimiter):
    async def _override_db():
        yield fake_db

    app.dependency_overrides[get_async_db] = _override_db
    app.dependency_overrides[get_rate_limiter] = lambda: fake_limiter
    try:
        yield TestClient(app)
    finally:
        app.dependency_overrides.clear()


def test_otp_request_queues_outbox_and_enforces_cooldown(
    client: TestClient,
    fake_db: FakeAsyncSession,
) -> None:
    res = client.post("/auth/otp/request", json={"phone_e164": "+919876543210"})
    assert res.status_code == 202
    assert res.headers["cache-control"] == "no-store"
    assert res.json()["status"] == "queued"
    assert len(fake_db.otp_codes) == 1
    assert len(fake_db.outbox_events) == 1
    event = fake_db.outbox_events[0]
    assert event.topic == "otp.sms.send"
    assert event.business_id is None
    assert "code" in event.payload_json and len(event.payload_json["code"]) == 6
    assert event.payload_json["request_id"] != ""
    assert [a.action for a in fake_db.audit_logs] == ["auth.otp.request"]

    # Immediate repeat hits 30s resend cooldown.
    res2 = client.post("/auth/otp/request", json={"phone_e164": "+919876543210"})
    assert res2.status_code == 429
    assert res2.json()["code"] == "otp_cooldown"
    assert int(res2.headers["retry-after"]) >= 1


@pytest.mark.asyncio
async def test_otp_rate_limit_per_phone_and_ip(fake_db: FakeAsyncSession) -> None:
    s = _test_settings()
    limiter = FakeRateLimiter()
    base = datetime(2026, 12, 30, 12, 0, tzinfo=UTC)
    for i in range(5):
        await request_otp(
            fake_db,
            phone_e164="+919800000001",
            ip="203.0.113.10",
            user_agent="pytest",
            request_id=f"rid-{i}",
            rate_limiter=limiter,
            settings=s,
            now=base + timedelta(minutes=i + 1),
        )
    with pytest.raises(AppError) as exc_info:
        await request_otp(
            fake_db,
            phone_e164="+919800000001",
            ip="203.0.113.10",
            user_agent="pytest",
            request_id="rid-limit",
            rate_limiter=limiter,
            settings=s,
            now=base + timedelta(minutes=10),
        )
    assert exc_info.value.status == 429
    assert exc_info.value.code == "rate_limited"


@pytest.mark.asyncio
async def test_wrong_code_and_brute_force_lockout(fake_db: FakeAsyncSession) -> None:
    s = _test_settings()
    now = datetime(2026, 12, 30, 12, 0, tzinfo=UTC)
    await request_otp(
        fake_db,
        phone_e164="+919811111111",
        ip="203.0.113.2",
        user_agent="pytest",
        request_id="rid-lock",
        settings=s,
        now=now,
    )
    real_code = fake_db.outbox_events[0].payload_json["code"]
    wrong_code = "000000" if real_code != "000000" else "999999"

    for attempt in range(1, 5):
        with pytest.raises(AppError) as exc_info:
            await verify_otp(
                fake_db,
                phone_e164="+919811111111",
                code=wrong_code,
                device="android",
                ip="203.0.113.2",
                user_agent="pytest",
                request_id=f"bad-{attempt}",
                settings=s,
                now=now + timedelta(seconds=10),
            )
        assert exc_info.value.status == 401
        assert exc_info.value.code == "otp_invalid"

    # 5th wrong attempt triggers lockout (429).
    with pytest.raises(AppError) as lock_exc:
        await verify_otp(
            fake_db,
            phone_e164="+919811111111",
            code=wrong_code,
            device="android",
            ip="203.0.113.2",
            user_agent="pytest",
            request_id="bad-5",
            settings=s,
            now=now + timedelta(seconds=12),
        )
    assert lock_exc.value.status == 429
    assert lock_exc.value.code == "otp_locked"

    # Even the correct code is rejected once locked.
    with pytest.raises(AppError) as locked_exc:
        await verify_otp(
            fake_db,
            phone_e164="+919811111111",
            code=real_code,
            device="android",
            ip="203.0.113.2",
            user_agent="pytest",
            request_id="real-after-lock",
            settings=s,
            now=now + timedelta(seconds=15),
        )
    assert locked_exc.value.status == 429
    assert locked_exc.value.code == "otp_locked"


@pytest.mark.asyncio
async def test_expired_otp_rejected(fake_db: FakeAsyncSession) -> None:
    s = _test_settings()
    now = datetime(2026, 12, 30, 12, 0, tzinfo=UTC)
    await request_otp(
        fake_db,
        phone_e164="+919822222222",
        ip="203.0.113.3",
        user_agent="pytest",
        request_id="rid-exp",
        settings=s,
        now=now,
    )
    code = fake_db.outbox_events[0].payload_json["code"]
    with pytest.raises(AppError) as exc_info:
        await verify_otp(
            fake_db,
            phone_e164="+919822222222",
            code=code,
            device="ios",
            ip="203.0.113.3",
            user_agent="pytest",
            request_id="rid-exp-verify",
            settings=s,
            now=now + timedelta(minutes=6),
        )
    assert exc_info.value.status == 401
    assert exc_info.value.code == "otp_expired"


def test_first_verify_creates_only_user_then_me_and_logout(
    client: TestClient,
    fake_db: FakeAsyncSession,
) -> None:
    req = client.post("/auth/otp/request", json={"phone_e164": "+919833333333"})
    assert req.status_code == 202
    code = fake_db.outbox_events[0].payload_json["code"]

    ver = client.post(
        "/auth/otp/verify",
        json={"phone_e164": "+919833333333", "code": code, "device": "pixel-7"},
    )
    assert ver.status_code == 200
    body = ver.json()
    assert body["is_new_user"] is True
    assert body["expires_in_seconds"] == 900
    assert len(fake_db.users) == 1
    assert len(fake_db.businesses) == 0  # user only on first verify

    claims = decode_access_token(body["access_token"])
    assert claims["typ"] == "access"
    assert claims["sub"] == str(fake_db.users[0].id)

    me = client.get("/me", headers={"Authorization": f"Bearer {body['access_token']}"})
    assert me.status_code == 200
    assert me.json()["phone_e164"] == "+919833333333"
    assert me.json()["businesses"] == []

    out = client.post("/auth/logout", json={"refresh_token": body["refresh_token"]})
    assert out.status_code == 200
    assert fake_db.refresh_tokens[0].revoked_at is not None
    actions = [a.action for a in fake_db.audit_logs]
    assert actions == ["auth.otp.request", "auth.otp.verify", "auth.logout"]

    snap = get_auth_metrics_snapshot()
    assert snap.login_attempts == 1
    assert snap.login_successes == 1
    assert snap.login_success_rate == 1.0


@pytest.mark.asyncio
async def test_refresh_rotation_and_reuse_revokes_entire_family(fake_db: FakeAsyncSession) -> None:
    s = _test_settings()
    now = datetime(2026, 12, 30, 12, 0, tzinfo=UTC)
    await request_otp(
        fake_db,
        phone_e164="+919844444444",
        ip="203.0.113.4",
        user_agent="pytest",
        request_id="rid-fam",
        settings=s,
        now=now,
    )
    code = fake_db.outbox_events[0].payload_json["code"]
    t1 = await verify_otp(
        fake_db,
        phone_e164="+919844444444",
        code=code,
        device="phone-a",
        ip="203.0.113.4",
        user_agent="pytest",
        request_id="rid-fam-v",
        settings=s,
        now=now + timedelta(seconds=5),
    )

    # Normal rotation produces token 2 in the same family and revokes token 1.
    t2 = await rotate_refresh_token(
        fake_db,
        refresh_token=t1.refresh_token,
        device="phone-a",
        ip="203.0.113.4",
        user_agent="pytest",
        settings=s,
        now=now + timedelta(minutes=10),
    )
    assert t2.refresh_token != t1.refresh_token
    assert fake_db.refresh_tokens[0].family_id == fake_db.refresh_tokens[1].family_id
    assert fake_db.refresh_tokens[0].revoked_at is not None
    assert fake_db.refresh_tokens[1].revoked_at is None

    # Reuse of old token 1 revokes token 2 (entire family) and audits reuse.
    with pytest.raises(AppError) as reuse_exc:
        await rotate_refresh_token(
            fake_db,
            refresh_token=t1.refresh_token,
            device="attacker",
            ip="198.51.100.9",
            user_agent="curl",
            settings=s,
            now=now + timedelta(minutes=11),
        )
    assert reuse_exc.value.status == 401
    assert reuse_exc.value.code == "refresh_token_reused"
    assert all(tok.revoked_at is not None for tok in fake_db.refresh_tokens)
    assert any(a.action == "auth.refresh.reuse_detected" for a in fake_db.audit_logs)

    # Token 2 can no longer be used either.
    with pytest.raises(AppError) as t2_exc:
        await rotate_refresh_token(
            fake_db,
            refresh_token=t2.refresh_token,
            device="phone-a",
            ip="203.0.113.4",
            user_agent="pytest",
            settings=s,
            now=now + timedelta(minutes=12),
        )
    assert t2_exc.value.status == 401


@pytest.mark.asyncio
async def test_suspended_user_rejected_on_refresh_and_revokes_family(fake_db: FakeAsyncSession) -> None:
    now = datetime(2026, 12, 30, 12, 0, tzinfo=UTC)
    user = User(id=uuid.uuid4(), phone_e164="+919855555555", language="gu", status="suspended", created_at=now, updated_at=now)
    fake_db.add(user)
    raw = "suspended-user-token-0123456789abcdefghijklmnopqrstuvwxyz"
    fake_db.add(
        RefreshToken(
            id=uuid.uuid4(),
            user_id=user.id,
            family_id=uuid.uuid4(),
            token_hash=hash_token(raw),
            expires_at=now + timedelta(days=5),
            revoked_at=None,
            created_at=now,
            updated_at=now,
        )
    )
    with pytest.raises(AppError) as exc_info:
        await rotate_refresh_token(fake_db, refresh_token=raw, device="web", ip=None, user_agent=None, now=now)
    assert exc_info.value.status == 401
    assert fake_db.refresh_tokens[0].revoked_at is not None


def test_get_current_business_checks_membership_and_sets_rls(
    client: TestClient,
    fake_db: FakeAsyncSession,
) -> None:
    route_path = "/_test/business-check"
    if not any(getattr(r, "path", None) == route_path for r in app.routes):
        @app.get(route_path)
        async def _biz_check(ctx: BusinessContext = Depends(get_current_business)) -> dict[str, str]:  # noqa: B008
            return {"business_id": str(ctx.business_id), "role": ctx.role}

    # Create user + OTP verify via HTTP.
    now = datetime.now(UTC)
    fake_db.add(
        OtpCode(
            id=uuid.uuid4(),
            phone_e164="+919866666666",
            code_hash=hash_code("123456"),
            expires_at=now + timedelta(minutes=5),
            attempts=0,
            consumed_at=None,
            created_at=now,
            updated_at=now,
        )
    )
    ver = client.post("/auth/otp/verify", json={"phone_e164": "+919866666666", "code": "123456"})
    token = ver.json()["access_token"]
    user_id = fake_db.users[0].id

    biz_a = Business(id=uuid.uuid4(), owner_user_id=user_id, name="Shop A", created_at=now, updated_at=now)
    biz_b = Business(id=uuid.uuid4(), owner_user_id=uuid.uuid4(), name="Shop B", created_at=now, updated_at=now)
    fake_db.add(biz_a)
    fake_db.add(biz_b)
    fake_db.add(BusinessMember(business_id=biz_a.id, user_id=user_id, role="owner", created_at=now, updated_at=now))

    # Missing header -> 400
    r_missing = client.get(route_path, headers={"Authorization": f"Bearer {token}"})
    assert r_missing.status_code == 400

    # Non-member business -> 404 (never leaks existence)
    r_denied = client.get(
        route_path,
        headers={"Authorization": f"Bearer {token}", "X-Business-Id": str(biz_b.id)},
    )
    assert r_denied.status_code == 404

    # Member business -> 200 and sets app.business_id via set_config
    r_ok = client.get(
        route_path,
        headers={"Authorization": f"Bearer {token}", "X-Business-Id": str(biz_a.id)},
    )
    assert r_ok.status_code == 200
    assert r_ok.json() == {"business_id": str(biz_a.id), "role": "owner"}
    assert ("app.business_id", str(biz_a.id)) in fake_db.set_config_calls


@pytest.mark.asyncio
async def test_sms_retry_and_fallback_and_console_prod_guard() -> None:
    class FailingSender:
        name = "primary"

        def __init__(self) -> None:
            self.calls = 0

        async def send_otp(self, phone_e164: str, code: str, *, request_id: str = "-") -> None:
            self.calls += 1
            raise httpx.ReadTimeout("timed out")

    class OkFallback:
        name = "fallback"

        def __init__(self) -> None:
            self.calls = 0

        async def send_otp(self, phone_e164: str, code: str, *, request_id: str = "-") -> None:
            self.calls += 1

    primary = FailingSender()
    fallback = OkFallback()
    result = await send_sms_with_fallback(
        "+919877777777",
        "123456",
        primary=primary,
        fallback=fallback,
        request_id="rid-sms",
    )
    assert primary.calls == 2  # initial try + 1 retry
    assert fallback.calls == 1
    assert result.delivered is True
    assert result.used_fallback is True
    assert result.provider == "fallback"

    snap = get_auth_metrics_snapshot()
    assert snap.otp_deliveries_ok == 1
    assert snap.otp_delivery_last_ms >= 0

    with pytest.raises(RuntimeError, match="forbidden in production"):
        await ConsoleSmsSender(app_env="production").send_otp("+919877777777", "123456")
