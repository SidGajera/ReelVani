"""Step 12 tests: usage metering, quota edge cases (402 upgrade payload), Redis plan cache, Razorpay checkout & webhook replay."""
from __future__ import annotations

import hashlib
import hmac
import json
import uuid
from datetime import UTC, datetime, timedelta
from typing import Any

import fakeredis.aioredis
import pytest

from app.core.config import Settings
from app.core.errors import AppError
from app.db.models.billing_ai_audit import (
    AuditLog,
    BillingWebhookEvent,
    Plan,
    Subscription,
    UsageEvent,
)
from app.db.models.business import Business
from app.db.models.jobs import OutboxEvent, PolicyCheck, RenderJob, RenderOutput
from app.db.models.media import Project
from app.schemas.render import GenerateOptions
from app.services.billing import (
    PLANS_CACHE_KEY,
    get_usage_summary,
    ingest_billing_webhook,
    invalidate_plans_cache,
    list_plans_cached,
    start_subscription_checkout,
)
from app.services.payments import CreatedPaymentOrder, RazorpayProvider
from app.services.render import create_generate_job


class _Scalars:
    def __init__(self, items: list[Any]) -> None:
        self._items = items

    def first(self) -> Any:
        return self._items[0] if self._items else None

    def all(self) -> list[Any]:
        return list(self._items)


class _ExecuteResult:
    def __init__(self, rows: list[tuple[Any, ...]]) -> None:
        self._rows = rows

    def first(self) -> tuple[Any, ...] | None:
        return self._rows[0] if self._rows else None


class _FakeBillingDb:
    def __init__(
        self,
        *,
        business: Business,
        project: Project,
        plans: list[Plan],
        subscriptions: list[Subscription] | None = None,
        usage_events: list[UsageEvent] | None = None,
    ) -> None:
        self.business = business
        self.project = project
        self.plans = plans
        self.subscriptions = list(subscriptions or [])
        self.usage_events = list(usage_events or [])
        self.jobs: list[RenderJob] = []
        self.outputs: list[RenderOutput] = []
        self.webhooks: list[BillingWebhookEvent] = []
        self.outbox: list[OutboxEvent] = []
        self.audits: list[AuditLog] = []
        self.committed = 0

    def add(self, obj: Any) -> None:
        if isinstance(obj, RenderJob):
            self.jobs.append(obj)
        elif isinstance(obj, RenderOutput):
            self.outputs.append(obj)
        elif isinstance(obj, UsageEvent):
            self.usage_events.append(obj)
        elif isinstance(obj, BillingWebhookEvent):
            self.webhooks.append(obj)
        elif isinstance(obj, OutboxEvent):
            self.outbox.append(obj)
        elif isinstance(obj, AuditLog):
            self.audits.append(obj)

    async def flush(self) -> None:
        pass

    async def commit(self) -> None:
        self.committed += 1

    async def rollback(self) -> None:
        pass

    async def scalar(self, stmt: Any) -> Any:
        sql = str(stmt)
        if "usage_events" in sql:
            # Filter by period_start from bound params when present.
            params = stmt.compile().params
            cutoff = next((v for v in params.values() if isinstance(v, datetime)), None)
            total = 0
            for ev in self.usage_events:
                if ev.business_id == self.business.id and ev.kind == "render_video":
                    if cutoff is None or ev.created_at >= cutoff:
                        total += ev.units
            return total
        return 0

    async def scalars(self, stmt: Any) -> _Scalars:
        entity = stmt.column_descriptions[0]["entity"]
        if entity is Project:
            return _Scalars([self.project])
        if entity is Business or str(entity).endswith(".id"):
            return _Scalars([self.business.id])
        if entity is Plan:
            return _Scalars(self.plans)
        if entity is PolicyCheck:
            return _Scalars([])
        if entity is RenderJob:
            params = stmt.compile().params
            key = next((v for v in params.values() if isinstance(v, str)), None)
            matches = [j for j in self.jobs if j.idempotency_key == key]
            return _Scalars(matches)
        if entity is RenderOutput:
            return _Scalars(self.outputs)
        if entity is BillingWebhookEvent:
            params = stmt.compile().params
            eid = next((v for v in params.values() if isinstance(v, str)), None)
            return _Scalars([w for w in self.webhooks if w.event_id == eid])
        return _Scalars([])

    async def execute(self, stmt: Any) -> _ExecuteResult:
        _ = stmt
        active = [s for s in self.subscriptions if s.status in ("active", "trialing")]
        if not active:
            return _ExecuteResult([])
        sub = sorted(active, key=lambda x: x.period_end, reverse=True)[0]
        plan = next((p for p in self.plans if p.id == sub.plan_id), None)
        if plan is None:
            return _ExecuteResult([])
        return _ExecuteResult([(sub, plan)])


def _settings(**overrides: Any) -> Settings:
    base: dict[str, Any] = {
        "app_env": "test",
        "database_url": "postgresql+asyncpg://reelvani_app@127.0.0.1:5432/reelvani_test",
        "jwt_secret": "test-secret-key-at-least-32-chars-long-0001",
        "csrf_secret": "test-csrf-secret-at-least-32-chars-long-0001",
        "billing_enabled": False,
        "studio_price_paise_placeholder": 49900,
        "razorpay_key_id": "rzp_test_12345",
        "razorpay_key_secret": "rzp_secret_67890",
        "razorpay_webhook_secret": "whsec_test_secret_123456",
    }
    base.update(overrides)
    return Settings(**base)


def _setup_world(now: datetime) -> tuple[Business, Project, Plan, Plan]:
    biz_id = uuid.uuid4()
    biz = Business(id=biz_id, owner_user_id=uuid.uuid4(), name="Kisan Oil", created_at=now, updated_at=now)
    proj = Project(
        id=uuid.uuid4(),
        business_id=biz_id,
        title="Promo",
        status="draft",
        edl_json={},
        edl_version=1,
        created_at=now,
        updated_at=now,
    )
    free = Plan(id=uuid.uuid4(), code="free", monthly_videos=3, watermark_free=False, max_minutes_per_video=3, created_at=now, updated_at=now)
    studio = Plan(id=uuid.uuid4(), code="studio", monthly_videos=None, watermark_free=True, max_minutes_per_video=10, created_at=now, updated_at=now)
    return biz, proj, free, studio


@pytest.mark.asyncio
async def test_free_quota_edge_cases_402_upgrade_payload_and_studio_unlimited() -> None:
    now = datetime(2026, 12, 15, 10, 0, tzinfo=UTC)
    biz, proj, free, studio = _setup_world(now)
    # One event from previous month MUST NOT count against December Free quota.
    old_ev = UsageEvent(
        id=uuid.uuid4(),
        business_id=biz.id,
        kind="render_video",
        units=3,
        created_at=datetime(2026, 11, 20, 10, 0, tzinfo=UTC),
        updated_at=datetime(2026, 11, 20, 10, 0, tzinfo=UTC),
    )
    db = _FakeBillingDb(business=biz, project=proj, plans=[free, studio], usage_events=[old_ev])
    s = _settings(billing_enabled=False)

    # First 3 generates succeed and append usage_events atomically.
    for idx in range(1, 4):
        await create_generate_job(
            db,  # type: ignore[arg-type]
            business_id=biz.id,
            user_id=biz.owner_user_id,
            project_id=proj.id,
            idempotency_key=f"gen-key-{idx:04d}",
            options=GenerateOptions(),
            request_id=f"r-{idx}",
            settings=s,
            now=now,
        )

    summary = await get_usage_summary(db, business_id=biz.id, now=now)  # type: ignore[arg-type]
    assert summary["plan_code"] == "free"
    assert summary["used"] == 3
    assert summary["limit"] == 3
    assert summary["resets_on"] == datetime(2027, 1, 1, 0, 0, tzinfo=UTC)
    assert summary["watermark_free"] is False

    # Idempotent replay of 3rd generate key MUST NOT return 402 or double charge.
    _job, _outs, _vm, _pc, _wm, _qp, created = await create_generate_job(
        db,  # type: ignore[arg-type]
        business_id=biz.id,
        user_id=biz.owner_user_id,
        project_id=proj.id,
        idempotency_key="gen-key-0003",
        options=GenerateOptions(),
        request_id="r-3-replay",
        settings=s,
        now=now,
    )
    assert created is False
    assert sum(e.units for e in db.usage_events if e.created_at >= datetime(2026, 12, 1, tzinfo=UTC)) == 3

    # 4th distinct generate MUST return 402 with friendly upgrade payload.
    with pytest.raises(AppError) as exc_info:
        await create_generate_job(
            db,  # type: ignore[arg-type]
            business_id=biz.id,
            user_id=biz.owner_user_id,
            project_id=proj.id,
            idempotency_key="gen-key-0004",
            options=GenerateOptions(),
            request_id="r-4",
            settings=s,
            now=now,
        )
    assert exc_info.value.status == 402
    assert exc_info.value.code == "quota_exceeded"
    assert exc_info.value.extra["used"] == 3
    assert exc_info.value.extra["limit"] == 3
    assert exc_info.value.extra["upgrade_plan"] == "studio"
    assert exc_info.value.extra["billing_enabled"] is False
    assert exc_info.value.extra["watermark_free_on_upgrade"] is True

    # Upgrade to Studio -> unlimited watermark-free videos allowed.
    db.subscriptions.append(
        Subscription(
            id=uuid.uuid4(),
            business_id=biz.id,
            plan_id=studio.id,
            status="active",
            period_start=now,
            period_end=now + timedelta(days=30),
            created_at=now,
            updated_at=now,
        )
    )
    _j4, _o4, _v4, pc4, wm4, _q4, created4 = await create_generate_job(
        db,  # type: ignore[arg-type]
        business_id=biz.id,
        user_id=biz.owner_user_id,
        project_id=proj.id,
        idempotency_key="gen-key-0004",
        options=GenerateOptions(),
        request_id="r-4-studio",
        settings=s,
        now=now,
    )
    assert created4 is True and pc4 == "studio" and wm4 is True


@pytest.mark.asyncio
async def test_plans_cache_billing_flag_and_checkout_metrics() -> None:
    now = datetime(2026, 12, 15, 10, 0, tzinfo=UTC)
    biz, proj, free, studio = _setup_world(now)
    db = _FakeBillingDb(business=biz, project=proj, plans=[free, studio])
    redis_client = fakeredis.aioredis.FakeRedis(decode_responses=True)

    # First read populates Redis cache; invalidate removes it cleanly.
    items = await list_plans_cached(db, redis_client=redis_client, settings=_settings())  # type: ignore[arg-type]
    assert [i["code"] for i in items] == ["free", "studio"]
    assert await redis_client.get(PLANS_CACHE_KEY) is not None
    await invalidate_plans_cache(redis_client)
    assert await redis_client.get(PLANS_CACHE_KEY) is None

    # Feature flag off during pilot -> 503 billing_disabled.
    with pytest.raises(AppError) as off_err:
        await start_subscription_checkout(
            business_id=biz.id,
            user_id=biz.owner_user_id,
            plan_code="studio",
            amount_paise=49900,
            redis_client=redis_client,
            settings=_settings(billing_enabled=False),
        )
    assert off_err.value.status == 503 and off_err.value.code == "billing_disabled"

    class _FakePay:
        name = "razorpay"

        def __init__(self, fail: bool = False) -> None:
            self.fail = fail

        async def create_subscription_order(self, **kwargs: Any) -> CreatedPaymentOrder:
            if self.fail:
                raise RuntimeError("gateway_down")
            return CreatedPaymentOrder(
                provider="razorpay",
                order_id="sub_fake_123",
                key_id="rzp_test_12345",
                amount_paise=kwargs["amount_paise"],
                currency=kwargs["currency"],
            )

        def verify_webhook_signature(self, raw_body: bytes, signature: str) -> bool:
            _ = (raw_body, signature)
            return True

        def parse_webhook_event(self, payload: dict[str, Any], *, fallback_event_id: str = "") -> Any:
            _ = (payload, fallback_event_id)
            raise NotImplementedError

    # Success path tracks checkout started metric.
    order = await start_subscription_checkout(
        business_id=biz.id,
        user_id=biz.owner_user_id,
        plan_code="studio",
        amount_paise=49900,
        provider=_FakePay(fail=False),
        redis_client=redis_client,
        settings=_settings(billing_enabled=True),
    )
    assert order.order_id == "sub_fake_123"
    assert await redis_client.get("metrics:checkout:started") == "1"

    # Provider error returns 502 and increments failure metric.
    with pytest.raises(AppError) as fail_err:
        await start_subscription_checkout(
            business_id=biz.id,
            user_id=biz.owner_user_id,
            plan_code="studio",
            amount_paise=49900,
            provider=_FakePay(fail=True),
            redis_client=redis_client,
            settings=_settings(billing_enabled=True),
        )
    assert fail_err.value.status == 502
    assert await redis_client.get("metrics:checkout:failed") == "1"
    await redis_client.aclose()


@pytest.mark.asyncio
async def test_razorpay_webhook_signature_and_replay_idempotency() -> None:
    now = datetime(2026, 12, 15, 10, 0, tzinfo=UTC)
    biz, proj, free, studio = _setup_world(now)
    db = _FakeBillingDb(business=biz, project=proj, plans=[free, studio])
    s = _settings()
    provider = RazorpayProvider(s)

    payload = {
        "event_id": "evt_rzp_0001",
        "event": "subscription.activated",
        "created_at": int(now.timestamp()),
        "payload": {
            "subscription": {
                "entity": {
                    "id": "sub_rzp_999",
                    "current_start": int(now.timestamp()),
                    "current_end": int((now + timedelta(days=30)).timestamp()),
                    "notes": {"business_id": str(biz.id), "plan_code": "studio"},
                }
            }
        },
    }
    raw = json.dumps(payload).encode("utf-8")
    valid_sig = hmac.new(s.razorpay_webhook_secret.encode("utf-8"), raw, hashlib.sha256).hexdigest()

    # Bad signature -> 401, zero DB/outbox writes.
    with pytest.raises(AppError) as bad_sig:
        await ingest_billing_webhook(
            db,  # type: ignore[arg-type]
            raw_body=raw,
            signature="deadbeef",
            provider=provider,
            settings=s,
        )
    assert bad_sig.value.status == 401
    assert len(db.webhooks) == 0 and len(db.outbox) == 0

    # First valid delivery -> accepted + 1 outbox event.
    status1, eid1 = await ingest_billing_webhook(
        db,  # type: ignore[arg-type]
        raw_body=raw,
        signature=valid_sig,
        provider=provider,
        settings=s,
    )
    assert status1 == "accepted" and eid1 == "evt_rzp_0001"
    assert len(db.webhooks) == 1 and len(db.outbox) == 1
    assert db.outbox[0].topic == "billing.webhook.process"

    # Replay of exact same event -> duplicate, NO second outbox event.
    status2, eid2 = await ingest_billing_webhook(
        db,  # type: ignore[arg-type]
        raw_body=raw,
        signature=valid_sig,
        provider=provider,
        settings=s,
    )
    assert status2 == "duplicate" and eid2 == "evt_rzp_0001"
    assert len(db.webhooks) == 1 and len(db.outbox) == 1
