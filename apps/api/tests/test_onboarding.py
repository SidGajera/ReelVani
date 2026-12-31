"""Tests for Step 4 onboarding: profile, businesses CRUD, logo contract, brand tint, brand memory."""
from __future__ import annotations

import uuid
from datetime import UTC, datetime
from typing import Any

from fastapi.testclient import TestClient

from app.core.security import create_access_token
from app.db.models.business import BrandMemory, Business, BusinessMember
from app.db.models.jobs import OutboxEvent
from app.db.models.media import Asset
from app.db.models.user import User
from app.db.session import get_async_db
from app.main import app
from app.routers.assets import get_storage_client
from app.services.brand_tint import (
    contrast_ratio,
    default_brand_memory_rows,
    pick_wcag_aa_brand_tint,
)


class _Scalars:
    def __init__(self, items: list[Any]) -> None:
        self._items = items

    def first(self) -> Any:
        return self._items[0] if self._items else None

    def all(self) -> list[Any]:
        return list(self._items)


class _Rows:
    def __init__(self, rows: list[Any]) -> None:
        self._rows = rows

    def all(self) -> list[Any]:
        return list(self._rows)


class FakeOnboardingSession:
    """In-memory async session test double."""

    def __init__(self) -> None:
        self.users: list[User] = []
        self.businesses: list[Business] = []
        self.members: list[BusinessMember] = []
        self.memory: list[BrandMemory] = []
        self.assets: list[Asset] = []
        self.outbox: list[OutboxEvent] = []
        self.set_config_calls: list[tuple[str, str]] = []

    def add(self, obj: Any) -> None:
        if isinstance(obj, User):
            self.users.append(obj)
        elif isinstance(obj, Business):
            self.businesses.append(obj)
        elif isinstance(obj, BusinessMember):
            self.members.append(obj)
        elif isinstance(obj, BrandMemory):
            self.memory.append(obj)
        elif isinstance(obj, Asset):
            self.assets.append(obj)
        elif isinstance(obj, OutboxEvent):
            self.outbox.append(obj)
        else:
            raise AssertionError(f"Unexpected model: {type(obj)}")

    async def flush(self) -> None:
        pass

    async def commit(self) -> None:
        pass

    async def execute(self, stmt: Any, params: dict[str, Any] | None = None) -> _Rows:
        if "set_config" in str(stmt) and params:
            self.set_config_calls.append((params["key"], params["val"]))
            return _Rows([])
        # list_businesses_for_user join query
        user_id = None
        for crit in getattr(stmt, "_where_criteria", ()):
            left = getattr(crit, "left", None)
            right = getattr(crit, "right", None)
            if getattr(left, "name", None) == "user_id" and hasattr(right, "value"):
                user_id = right.value
        biz_map = {b.id: b for b in self.businesses if b.deleted_at is None}
        return _Rows([
            (biz_map[m.business_id], m.role)
            for m in self.members
            if m.user_id == user_id and m.business_id in biz_map
        ])

    async def scalars(self, stmt: Any) -> _Scalars:
        entity = stmt.column_descriptions[0]["entity"]
        rows: list[Any]
        if entity is User:
            rows = list(self.users)
        elif entity is Business:
            rows = list(self.businesses)
        elif entity is BusinessMember:
            rows = list(self.members)
        elif entity is BrandMemory:
            rows = list(self.memory)
        else:
            raise AssertionError(f"Unexpected entity: {entity}")

        for crit in getattr(stmt, "_where_criteria", ()):
            op_name = getattr(getattr(crit, "operator", None), "__name__", "")
            left = getattr(crit, "left", None)
            right = getattr(crit, "right", None)
            col = getattr(left, "name", None)
            if col == "lower":
                target = str(getattr(right, "value", "")).lower()
                rows = [r for r in rows if (getattr(r, "email", None) or "").lower() == target]
                continue
            if not col:
                continue
            if op_name == "eq" and hasattr(right, "value"):
                rows = [r for r in rows if getattr(r, col) == right.value]
            elif op_name == "ne" and hasattr(right, "value"):
                rows = [r for r in rows if getattr(r, col) != right.value]
            elif op_name == "is_" and getattr(right, "value", "SENTINEL") is None:
                rows = [r for r in rows if getattr(r, col) is None]

        if entity is BrandMemory:
            rows.sort(key=lambda r: r.key)
        return _Scalars(rows)


def test_brand_tint_wcag_aa_and_category_defaults() -> None:
    light_yellow = "#FEF08A"
    safe = pick_wcag_aa_brand_tint(light_yellow)
    assert contrast_ratio(safe, "#FFFFFF") >= 4.5
    assert pick_wcag_aa_brand_tint("#111827") == "#111827"
    assert pick_wcag_aa_brand_tint("invalid") == "#059669"

    seeded = default_brand_memory_rows("Farm fresh")
    keys = {k: (val, locked) for k, val, locked in seeded}
    assert "tone" in keys
    assert "caption_style" in keys
    assert keys["rule_never_blame_customers"][0]["text"] == "Never blame customers"
    assert keys["rule_never_blame_customers"][1] is True


def test_onboarding_profile_business_crud_brand_memory_and_logo_contract() -> None:
    db = FakeOnboardingSession()
    now = datetime.now(UTC)
    user = User(
        id=uuid.uuid4(),
        phone_e164="+919876543210",
        language="gu",
        status="active",
        created_at=now,
        updated_at=now,
    )
    db.add(user)
    token = create_access_token(subject=str(user.id))
    auth_headers = {"Authorization": f"Bearer {token}"}

    class _FakeStorage:
        def presign_put_object(self, key: str, _ct: str, _ttl: int) -> str:
            return f"https://storage.local/{key}?sig=test"

    async def _override_db():
        yield db

    app.dependency_overrides[get_async_db] = _override_db
    app.dependency_overrides[get_storage_client] = lambda: _FakeStorage()
    try:
        client = TestClient(app)

        # Personal profile read & update (email change queues verification link outbox event)
        p0 = client.get("/me/profile", headers=auth_headers)
        assert p0.status_code == 200
        assert p0.json()["phone_verified"] is True
        assert p0.json()["email_verified"] is False

        p1 = client.put(
            "/me/profile",
            headers=auth_headers,
            json={"first_name": "Rajesh", "last_name": "Patel", "email": "Rajesh@Shop.IN", "language": "gu"},
        )
        assert p1.status_code == 200
        assert p1.json()["first_name"] == "Rajesh"
        assert p1.json()["email"] == "rajesh@shop.in"
        assert any(e.topic == "auth.email.verify" for e in db.outbox)

        # Create business -> seeds category default brand memory + locked rule
        b_create = client.post(
            "/businesses",
            headers=auth_headers,
            json={
                "name": "Patel Farm Fresh",
                "category": "Farm fresh",
                "language_default": "gu",
                "address_line1": "12 Ring Road",
                "city": "Surat",
                "state": "Gujarat",
                "pincode": "395007",
                "description": "Fresh vegetables sourced every morning.",
                "brand_tint_hex": "#FEF08A",
            },
        )
        assert b_create.status_code == 201
        biz = b_create.json()
        biz_id = biz["id"]
        assert contrast_ratio(biz["brand_tint_hex"], "#FFFFFF") >= 4.5

        # Brand memory scoped by X-Business-Id
        mem = client.get("/brand-memory", headers={**auth_headers, "X-Business-Id": biz_id})
        assert mem.status_code == 200
        items = {i["key"]: i for i in mem.json()["items"]}
        assert items["rule_never_blame_customers"]["locked"] is True
        assert ("app.business_id", biz_id) in db.set_config_calls

        # Cross-business access denied with 404
        other_id = str(uuid.uuid4())
        denied = client.get("/brand-memory", headers={**auth_headers, "X-Business-Id": other_id})
        assert denied.status_code == 404

        # Update brand memory
        mem_put = client.put(
            "/brand-memory",
            headers={**auth_headers, "X-Business-Id": biz_id},
            json={
                "items": [
                    {"key": "tone", "value_json": {"value": "friendly"}, "locked": False, "source": "user"},
                ]
            },
        )
        assert mem_put.status_code == 200
        assert {i["key"]: i for i in mem_put.json()["items"]}["tone"]["value_json"]["value"] == "friendly"

        # Update business
        b_upd = client.put(
            f"/businesses/{biz_id}",
            headers=auth_headers,
            json={"city": "Vadodara"},
        )
        assert b_upd.status_code == 200
        assert b_upd.json()["city"] == "Vadodara"

        # Logo endpoint is now wired to Step 5 presigned PUT + WCAG AA brand tint
        logo = client.post(
            f"/businesses/{biz_id}/logo",
            headers=auth_headers,
            json={"mime": "image/png", "bytes": 12000, "sha256": "a" * 64, "dominant_hex": "#FEF08A"},
        )
        assert logo.status_code == 200
        logo_body = logo.json()
        assert logo_body["upload_url"].startswith("https://storage.local/")
        assert logo_body["expires_in_seconds"] <= 900
        assert contrast_ratio(logo_body["brand_tint_hex"], "#FFFFFF") >= 4.5
        assert len(db.assets) == 1 and db.assets[0].kind == "logo"

        # Archive (soft delete)
        b_del = client.delete(f"/businesses/{biz_id}", headers=auth_headers)
        assert b_del.status_code == 204
        b_list = client.get("/businesses", headers=auth_headers)
        assert b_list.status_code == 200
        assert b_list.json()["items"] == []
    finally:
        app.dependency_overrides.clear()
