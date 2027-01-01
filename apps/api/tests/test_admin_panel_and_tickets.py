"""Tests for separate /admin-api (TOTP, 5-try lockout, RBAC, expiry, CSRF, audit) and customer /v1/tickets."""
from __future__ import annotations

import os
import uuid
from datetime import UTC, datetime, timedelta
from typing import Any

import pyotp
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, text
from sqlalchemy.exc import ProgrammingError

from app.core.security import create_access_token, hash_password, hash_token
from app.db.models.admin_support import (
    AdminAuditLog,
    AdminSession,
    FeatureFlag,
    Ticket,
    TicketMessage,
    TicketSection,
)
from app.db.models.business import Business
from app.db.models.user import AdminUser, User
from app.db.session import get_admin_async_db, get_async_db
from app.main import app
from app.routers.admin_api import ADMIN_CSRF_COOKIE, ADMIN_SESSION_COOKIE
from app.services.admin_audit import mask_phone_e164


class _Scalars:
    def __init__(self, items: list[Any]) -> None:
        self._items = items

    def first(self) -> Any:
        return self._items[0] if self._items else None

    def all(self) -> list[Any]:
        return list(self._items)


class _AdminTicketDb:
    def __init__(
        self,
        *,
        admins: list[AdminUser] | None = None,
        users: list[User] | None = None,
        businesses: list[Business] | None = None,
        sessions: list[AdminSession] | None = None,
        sections: list[TicketSection] | None = None,
        tickets: list[Ticket] | None = None,
        messages: list[TicketMessage] | None = None,
    ) -> None:
        self.admins = list(admins or [])
        self.users = list(users or [])
        self.businesses = list(businesses or [])
        self.sessions = list(sessions or [])
        self.sections = list(sections or [])
        self.tickets = list(tickets or [])
        self.messages = list(messages or [])
        self.audits: list[AdminAuditLog] = []
        self.flags: list[FeatureFlag] = []

    def add(self, obj: Any) -> None:
        if isinstance(obj, AdminSession):
            self.sessions.append(obj)
        elif isinstance(obj, AdminAuditLog):
            self.audits.append(obj)
        elif isinstance(obj, FeatureFlag):
            self.flags.append(obj)
        elif isinstance(obj, Ticket):
            self.tickets.append(obj)
        elif isinstance(obj, TicketMessage):
            self.messages.append(obj)

    async def flush(self) -> None:
        pass

    async def commit(self) -> None:
        pass

    async def scalar(self, _stmt: Any) -> int:
        return 0

    async def scalars(self, stmt: Any) -> _Scalars:
        entity = stmt.column_descriptions[0]["entity"]
        sql = str(stmt)
        if entity is AdminUser:
            return _Scalars(self.admins)
        if entity is AdminSession:
            active = [s for s in self.sessions if s.revoked_at is None]
            return _Scalars(active)
        if entity is User:
            params = stmt.compile().params
            uid = next((v for v in params.values() if isinstance(v, uuid.UUID)), None)
            if uid is not None:
                return _Scalars([u for u in self.users if u.id == uid])
            return _Scalars(self.users)
        if entity is Business:
            return _Scalars(self.businesses)
        if entity is TicketSection:
            return _Scalars(self.sections)
        if entity is Ticket:
            params = stmt.compile().params
            tid = None
            uid = None
            for k, v in params.items():
                if isinstance(v, uuid.UUID):
                    if "user_id" in k:
                        uid = v
                    elif "id_1" in k or k == "id":
                        tid = v
            rows = list(self.tickets)
            if tid is not None:
                rows = [t for t in rows if t.id == tid]
            if uid is not None:
                rows = [t for t in rows if t.user_id == uid]
            return _Scalars(rows)
        if entity is TicketMessage:
            rows = list(self.messages)
            if "is_internal IS false" in sql or "is_internal = false" in sql:
                rows = [m for m in rows if not m.is_internal]
            return _Scalars(rows)
        if entity is AdminAuditLog:
            return _Scalars(self.audits)
        if entity is FeatureFlag:
            return _Scalars(self.flags)
        return _Scalars([])


def _make_admin_session(admin: AdminUser, csrf: str = "csrf-tok-1") -> tuple[AdminSession, str]:
    now = datetime.now(UTC)
    raw = f"admin-sess-{uuid.uuid4().hex}"
    sess = AdminSession(
        id=uuid.uuid4(),
        admin_user_id=admin.id,
        token_hash=hash_token(raw),
        csrf_token=csrf,
        mfa_verified=True,
        expires_at=now + timedelta(hours=4),
        revoked_at=None,
        created_at=now,
        updated_at=now,
    )
    return sess, raw


def test_admin_login_totp_and_5_try_lockout() -> None:
    now = datetime.now(UTC)
    secret = pyotp.random_base32()
    admin = AdminUser(
        id=uuid.uuid4(),
        user_id=uuid.uuid4(),
        role="super_admin",
        mfa_enabled=True,
        email="ops@reelvani.example",
        password_hash=hash_password("StrongAdminPass!2026"),
        totp_secret=secret,
        failed_login_attempts=0,
        locked_until=None,
        created_at=now,
        updated_at=now,
    )
    db = _AdminTicketDb(admins=[admin])

    async def _override_db():
        yield db

    app.dependency_overrides[get_async_db] = _override_db
    app.dependency_overrides[get_admin_async_db] = _override_db
    try:
        client = TestClient(app)
        # 4 wrong tries -> 401
        for _ in range(4):
            r = client.post(
                "/admin-api/auth/login",
                json={"email": "ops@reelvani.example", "password": "wrong-password", "totp_code": "000000"},
            )
            assert r.status_code == 401
        # 5th wrong try locks account for 15 minutes -> 423
        r5 = client.post(
            "/admin-api/auth/login",
            json={"email": "ops@reelvani.example", "password": "wrong-password", "totp_code": "000000"},
        )
        assert r5.status_code == 423
        assert r5.json()["code"] == "admin_account_locked"
        assert admin.locked_until is not None and admin.locked_until > now

        # Clear lockout and log in with valid password + valid TOTP
        admin.locked_until = None
        admin.failed_login_attempts = 0
        valid_totp = pyotp.TOTP(secret).now()
        ok = client.post(
            "/admin-api/auth/login",
            json={"email": "ops@reelvani.example", "password": "StrongAdminPass!2026", "totp_code": valid_totp},
        )
        assert ok.status_code == 200
        assert ok.json()["role"] == "super_admin"
        assert ADMIN_SESSION_COOKIE in ok.cookies
        assert ADMIN_CSRF_COOKIE in ok.cookies
    finally:
        app.dependency_overrides.clear()


def test_rbac_engineer_support_expiry_csrf_phone_mask_and_audit() -> None:
    now = datetime.now(UTC)
    assert mask_phone_e164("+919876543210") == "+91 ***** 3210"

    user_a = User(
        id=uuid.uuid4(),
        phone_e164="+919876543210",
        first_name="Asha",
        language="gu",
        status="active",
        created_at=now,
        updated_at=now,
    )
    eng = AdminUser(
        id=uuid.uuid4(),
        user_id=uuid.uuid4(),
        role="engineer",
        mfa_enabled=True,
        created_at=now,
        updated_at=now,
    )
    sup_expired = AdminUser(
        id=uuid.uuid4(),
        user_id=uuid.uuid4(),
        role="support",
        mfa_enabled=True,
        support_business_id=uuid.uuid4(),
        support_access_expires_at=now - timedelta(minutes=5),
        created_at=now,
        updated_at=now,
    )
    sup_admin = AdminUser(
        id=uuid.uuid4(),
        user_id=uuid.uuid4(),
        role="super_admin",
        mfa_enabled=True,
        created_at=now,
        updated_at=now,
    )

    # 1. Engineer can read /jobs, /audit-log, /system-health, gets 403 on customer /users & /tickets.
    eng_sess, eng_tok = _make_admin_session(eng)
    db_eng = _AdminTicketDb(admins=[eng], users=[user_a], sessions=[eng_sess])

    async def _ov_eng():
        yield db_eng

    app.dependency_overrides[get_async_db] = _ov_eng
    app.dependency_overrides[get_admin_async_db] = _ov_eng
    try:
        c = TestClient(app)
        c.cookies.set(ADMIN_SESSION_COOKIE, eng_tok)
        assert c.get("/admin-api/system-health").status_code == 200
        assert c.get("/admin-api/audit-log").status_code == 200
        assert c.get("/admin-api/jobs").status_code == 200
        assert c.get("/admin-api/users").status_code == 403
        assert c.get("/admin-api/tickets").status_code == 403
    finally:
        app.dependency_overrides.clear()

    # 2. Expired support admin gets 403 support_access_expired.
    exp_sess, exp_tok = _make_admin_session(sup_expired)
    db_exp = _AdminTicketDb(admins=[sup_expired], sessions=[exp_sess])

    async def _ov_exp():
        yield db_exp

    app.dependency_overrides[get_async_db] = _ov_exp
    app.dependency_overrides[get_admin_async_db] = _ov_exp
    try:
        c = TestClient(app)
        c.cookies.set(ADMIN_SESSION_COOKIE, exp_tok)
        r = c.get("/admin-api/users")
        assert r.status_code == 403 and r.json()["code"] == "support_access_expired"
    finally:
        app.dependency_overrides.clear()

    # 3. Super admin: masked phone in list, full phone on profile + audit row, CSRF & reason required on risky writes.
    sa_sess, sa_tok = _make_admin_session(sup_admin, csrf="valid-csrf-xyz")
    db_sa = _AdminTicketDb(admins=[sup_admin], users=[user_a], sessions=[sa_sess])

    async def _ov_sa():
        yield db_sa

    app.dependency_overrides[get_async_db] = _ov_sa
    app.dependency_overrides[get_admin_async_db] = _ov_sa
    try:
        c = TestClient(app)
        c.cookies.set(ADMIN_SESSION_COOKIE, sa_tok)
        c.cookies.set(ADMIN_CSRF_COOKIE, "valid-csrf-xyz")

        r_list = c.get("/admin-api/users")
        assert r_list.status_code == 200
        assert r_list.json()["items"][0]["phone_masked"] == "+91 ***** 3210"
        assert "phone_e164" not in r_list.json()["items"][0]

        r_prof = c.get(f"/admin-api/users/{user_a.id}")
        assert r_prof.status_code == 200
        assert r_prof.json()["phone_e164"] == "+919876543210"
        assert any(a.action == "user.phone_viewed" for a in db_sa.audits)

        # Missing CSRF -> 403
        assert c.post("/admin-api/ai/global", json={"enabled": False, "reason": "Test"}).status_code == 403

        # Risky action (turning off AI) without reason -> 422
        r_noreason = c.post(
            "/admin-api/ai/global",
            headers={"X-CSRF-Token": "valid-csrf-xyz"},
            json={"enabled": False},
        )
        assert r_noreason.status_code == 422

        # With CSRF + reason -> 200 + audit row
        r_ok = c.post(
            "/admin-api/ai/global",
            headers={"X-CSRF-Token": "valid-csrf-xyz"},
            json={"enabled": False, "reason": "Provider outage drill"},
        )
        assert r_ok.status_code == 200
        assert any(a.action == "ai.global.toggle" and a.reason == "Provider outage drill" for a in db_sa.audits)

        # AI control never exposes raw keys
        r_ai = c.get("/admin-api/ai")
        assert r_ai.status_code == 200
        assert all("api_key" not in p for p in r_ai.json()["providers"])
    finally:
        app.dependency_overrides.clear()


def test_tickets_isolation_internal_notes_hidden_status_transitions_and_rating() -> None:
    now = datetime.now(UTC)
    user_a = User(id=uuid.uuid4(), phone_e164="+919876501111", language="en", status="active", created_at=now, updated_at=now)
    user_b = User(id=uuid.uuid4(), phone_e164="+919876502222", language="en", status="active", created_at=now, updated_at=now)
    admin = AdminUser(id=uuid.uuid4(), user_id=uuid.uuid4(), role="super_admin", mfa_enabled=True, created_at=now, updated_at=now)
    sec = TicketSection(code="export", label="Export", first_reply_goal_minutes=120, active=True, created_at=now, updated_at=now)
    a_sess, a_tok = _make_admin_session(admin, csrf="tk-csrf")
    db = _AdminTicketDb(admins=[admin], users=[user_a, user_b], sections=[sec], sessions=[a_sess])

    async def _ov_db():
        yield db

    app.dependency_overrides[get_async_db] = _ov_db
    app.dependency_overrides[get_admin_async_db] = _ov_db
    tok_a = create_access_token(subject=str(user_a.id))
    tok_b = create_access_token(subject=str(user_b.id))
    try:
        c = TestClient(app)
        # User A creates ticket -> first_reply_due_at ~ +120m
        r_new = c.post(
            "/v1/tickets",
            headers={"Authorization": f"Bearer {tok_a}"},
            json={
                "section_code": "export",
                "subject": "Audio low on MP4",
                "message": "My exported reel sounds quiet.",
                "context": {"app_version": "1.0.0", "device": "Android 14", "last_job_id": "j-1"},
            },
        )
        assert r_new.status_code == 201
        tid = r_new.json()["id"]
        assert r_new.json()["status"] == "open"

        # User B gets 404 on User A's ticket
        assert c.get(f"/v1/tickets/{tid}", headers={"Authorization": f"Bearer {tok_b}"}).status_code == 404

        # Admin adds INTERNAL note + public reply
        c.cookies.set(ADMIN_SESSION_COOKIE, a_tok)
        c.cookies.set(ADMIN_CSRF_COOKIE, "tk-csrf")
        r_int = c.post(
            f"/admin-api/tickets/{tid}/replies",
            headers={"X-CSRF-Token": "tk-csrf"},
            json={"body": "SECRET INTERNAL NOTE DO NOT SHOW", "is_internal": True},
        )
        assert r_int.status_code == 201
        r_pub = c.post(
            f"/admin-api/tickets/{tid}/replies",
            headers={"X-CSRF-Token": "tk-csrf"},
            json={"body": "Please try re-exporting with voice clarity EQ.", "is_internal": False},
        )
        assert r_pub.status_code == 201
        assert r_pub.json()["status"] == "waiting_on_user"

        # Customer NEVER receives internal note
        r_cust = c.get(f"/v1/tickets/{tid}", headers={"Authorization": f"Bearer {tok_a}"})
        assert r_cust.status_code == 200
        assert "SECRET INTERNAL NOTE" not in r_cust.text
        assert any("voice clarity EQ" in m["body"] for m in r_cust.json()["messages"])

        # Customer reply moves waiting_on_user back to open
        r_reply = c.post(
            f"/v1/tickets/{tid}/replies",
            headers={"Authorization": f"Bearer {tok_a}"},
            json={"body": "Thanks, trying now."},
        )
        assert r_reply.status_code == 201
        assert db.tickets[0].status == "open"

        # Admin resolves, customer submits 1 to 5 rating
        assert c.post(f"/admin-api/tickets/{tid}/resolve", headers={"X-CSRF-Token": "tk-csrf"}).status_code == 200
        r_rate = c.post(
            f"/v1/tickets/{tid}/rate",
            headers={"Authorization": f"Bearer {tok_a}"},
            json={"rating": 5, "comment": "Very helpful"},
        )
        assert r_rate.status_code == 200 and r_rate.json()["rating"] == 5
    finally:
        app.dependency_overrides.clear()


def test_admin_audit_log_is_append_only_in_postgres() -> None:
    app_url = os.getenv("TEST_DATABASE_URL", "")
    if not app_url.startswith(("postgresql://", "postgresql+", "postgres://")):
        pytest.skip("requires real PostgreSQL TEST_DATABASE_URL")
    sync_url = app_url.replace("postgresql+asyncpg://", "postgresql+psycopg://", 1)
    eng = create_engine(sync_url)
    try:
        with eng.connect() as conn:
            with pytest.raises(ProgrammingError):
                conn.execute(text("UPDATE admin_audit_log SET action = 'tampered'"))
            conn.rollback()
            with pytest.raises(ProgrammingError):
                conn.execute(text("DELETE FROM admin_audit_log"))
            conn.rollback()
    finally:
        eng.dispose()
