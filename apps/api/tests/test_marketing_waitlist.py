"""Tests for POST /v1/waitlist (honeypot, consent, validation, dedupe, rate limit) and /v1/analytics/event."""
from __future__ import annotations

from typing import Any

from fastapi.testclient import TestClient

from app.core.redis import get_redis
from app.db.session import get_admin_async_db, get_async_db
from app.main import app


class _ScalarResult:
    def __init__(self, row: Any) -> None:
        self._row = row

    def first(self) -> Any:
        return self._row


class _FakeDb:
    def __init__(self) -> None:
        self.rows: list[Any] = []
        self.by_hash: dict[str, Any] = {}

    async def scalars(self, stmt: Any) -> _ScalarResult:
        params = stmt.compile().params
        for val in params.values():
            if val in self.by_hash:
                return _ScalarResult(self.by_hash[val])
        return _ScalarResult(None)

    def add(self, obj: Any) -> None:
        self.rows.append(obj)
        ch = getattr(obj, "contact_hash", None)
        if ch:
            self.by_hash[ch] = obj

    async def commit(self) -> None:
        pass


class _FakeRedis:
    def __init__(self) -> None:
        self.counts: dict[str, int] = {}

    async def incr(self, key: str) -> int:
        self.counts[key] = self.counts.get(key, 0) + 1
        return self.counts[key]

    async def expire(self, _key: str, _ttl: int) -> None:
        pass


def test_waitlist_honeypot_consent_dedupe_and_analytics() -> None:
    fake_db = _FakeDb()
    fake_redis = _FakeRedis()

    async def _db():
        yield fake_db

    async def _redis():
        return fake_redis

    app.dependency_overrides[get_async_db] = _db
    app.dependency_overrides[get_admin_async_db] = _db
    app.dependency_overrides[get_redis] = _redis
    try:
        client = TestClient(app)

        # 1. Honeypot silently succeeds without writing
        hp = client.post(
            "/v1/waitlist",
            json={"phone_or_email": "bot@example.com", "consent": True, "website": "https://spam.example"},
        )
        assert hp.status_code == 201
        assert len(fake_db.rows) == 0

        # 2. Missing consent rejected
        noconsent = client.post(
            "/v1/waitlist",
            json={"phone_or_email": "owner@example.com", "consent": False},
        )
        assert noconsent.status_code == 422
        assert noconsent.json()["code"] == "consent_required"

        # 3. Valid join stores normalized entry
        r1 = client.post(
            "/v1/waitlist",
            json={"phone_or_email": "OWNER@Example.com", "business_name": "Kisan Flour Mill", "consent": True},
        )
        assert r1.status_code == 201, r1.text
        assert r1.json()["status"] == "joined"
        assert r1.json()["deduplicated"] is False
        assert len(fake_db.rows) == 1
        assert fake_db.rows[0].contact_value == "owner@example.com"

        # 4. Duplicate email deduplicates cleanly with 200
        r2 = client.post(
            "/v1/waitlist",
            json={"phone_or_email": "owner@example.com", "consent": True},
        )
        assert r2.status_code == 200
        assert r2.json()["status"] == "already_joined"
        assert r2.json()["deduplicated"] is True
        assert len(fake_db.rows) == 1

        # 5. Cookie-free first-party analytics event
        ev = client.post(
            "/v1/analytics/event",
            json={"event_name": "cta_click", "path": "/", "label": "hero_waitlist"},
        )
        assert ev.status_code == 202
        assert ev.json()["status"] == "recorded"
        assert len(fake_db.rows) == 2

        # 6. Rate limit trips after 5 non-honeypot calls from same IP
        for i in range(4):
            client.post("/v1/waitlist", json={"phone_or_email": f"u{i}@example.com", "consent": True})
        rl = client.post("/v1/waitlist", json={"phone_or_email": "over@example.com", "consent": True})
        assert rl.status_code == 429
    finally:
        app.dependency_overrides.clear()
