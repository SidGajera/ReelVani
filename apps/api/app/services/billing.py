"""Step 12 billing service: Redis plan cache, usage metering, short checkout, webhook ingest.

Design rules:
- NEVER call PaymentProvider inside an open DB transaction.
- Confirm subscriptions ONLY through signed webhooks processed in a worker via outbox.
- Cache plan catalog in Redis with explicit key `cache:plans:v1` and invalidation helper.
- Track checkout started/succeeded/failed aggregate counts in Redis (zero PII).
"""
from __future__ import annotations

import hashlib
import json
import uuid
from datetime import UTC, datetime
from typing import Any, Literal

from redis.asyncio import Redis
from sqlalchemy import func, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_settings
from app.core.errors import AppError
from app.db.compat import new_uuid7
from app.db.models.billing_ai_audit import BillingWebhookEvent, Plan, Subscription, UsageEvent
from app.db.models.jobs import OutboxEvent
from app.services.payments import CreatedPaymentOrder, PaymentProvider, RazorpayProvider

PLANS_CACHE_KEY = "cache:plans:v1"
_FREE_PLAN_CODE = "free"
_FREE_MONTHLY_VIDEOS = 3


def _utcnow() -> datetime:
    return datetime.now(UTC)


def next_month_start(dt: datetime) -> datetime:
    if dt.month == 12:
        return dt.replace(year=dt.year + 1, month=1, day=1, hour=0, minute=0, second=0, microsecond=0)
    return dt.replace(month=dt.month + 1, day=1, hour=0, minute=0, second=0, microsecond=0)


def _checkout_metric_key(outcome: Literal["started", "succeeded", "failed"]) -> str:
    return f"metrics:checkout:{outcome}"


async def record_checkout_metric(
    redis_client: Redis | None,
    outcome: Literal["started", "succeeded", "failed"],
) -> None:
    if redis_client is None:
        return
    await redis_client.incr(_checkout_metric_key(outcome))


async def invalidate_plans_cache(redis_client: Redis | None) -> None:
    if redis_client is None:
        return
    await redis_client.delete(PLANS_CACHE_KEY)


async def list_plans_cached(
    db: AsyncSession,
    *,
    redis_client: Redis | None = None,
    settings: Settings | None = None,
) -> list[dict[str, Any]]:
    """Return plan catalog from Redis cache, falling back to PostgreSQL on miss."""
    s = settings or get_settings()
    if redis_client is not None:
        cached = await redis_client.get(PLANS_CACHE_KEY)
        if cached:
            parsed = json.loads(cached if isinstance(cached, str) else cached.decode("utf-8"))
            if isinstance(parsed, list):
                return parsed

    rows = list((await db.scalars(select(Plan).order_by(Plan.code.asc()))).all())
    items = [
        {
            "code": str(p.code),
            "monthly_videos": p.monthly_videos,
            "watermark_free": bool(p.watermark_free),
            "max_minutes_per_video": int(p.max_minutes_per_video),
            "price_paise_placeholder": (
                s.studio_price_paise_placeholder if str(p.code) == "studio" else 0
            ),
            "currency": "INR",
        }
        for p in rows
    ]
    if redis_client is not None:
        await redis_client.set(
            PLANS_CACHE_KEY,
            json.dumps(items),
            ex=s.billing_cache_ttl_seconds,
        )
    return items


async def get_usage_summary(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    now: datetime | None = None,
) -> dict[str, Any]:
    """Return active plan, used videos this period, limit (None=unlimited), and resets_on."""
    ts = now or _utcnow()
    row = (
        await db.execute(
            select(Subscription, Plan)
            .join(Plan, Plan.id == Subscription.plan_id)
            .where(
                Subscription.business_id == business_id,
                Subscription.status.in_(("active", "trialing")),
            )
            .order_by(Subscription.period_end.desc())
            .limit(1)
        )
    ).first()
    if row is not None:
        sub, plan = row
        plan_code = str(plan.code)
        limit: int | None = plan.monthly_videos
        watermark_free = bool(plan.watermark_free)
        max_minutes = int(plan.max_minutes_per_video)
        period_start = sub.period_start
        resets_on = sub.period_end
    else:
        plan_code = _FREE_PLAN_CODE
        limit = _FREE_MONTHLY_VIDEOS
        watermark_free = False
        max_minutes = 3
        period_start = ts.replace(day=1, hour=0, minute=0, second=0, microsecond=0)
        resets_on = next_month_start(ts)

    used = int(
        (
            await db.scalar(
                select(func.coalesce(func.sum(UsageEvent.units), 0)).where(
                    UsageEvent.business_id == business_id,
                    UsageEvent.kind == "render_video",
                    UsageEvent.created_at >= period_start,
                )
            )
        )
        or 0
    )
    return {
        "business_id": business_id,
        "plan_code": plan_code,
        "used": used,
        "limit": limit,
        "resets_on": resets_on,
        "watermark_free": watermark_free,
        "max_minutes_per_video": max_minutes,
    }


async def start_subscription_checkout(
    *,
    business_id: uuid.UUID,
    user_id: uuid.UUID,
    plan_code: str,
    amount_paise: int,
    currency: str = "INR",
    provider: PaymentProvider | None = None,
    redis_client: Redis | None = None,
    settings: Settings | None = None,
) -> CreatedPaymentOrder:
    """Short checkout path: NEVER opens a DB transaction around the provider HTTP call."""
    s = settings or get_settings()
    if not s.billing_enabled:
        raise AppError(
            503,
            "billing_disabled",
            "Upgrades are turned off during the pilot. Nothing was charged.",
        )
    if plan_code != "studio":
        raise AppError(400, "invalid_plan", "Only the Studio plan is available for upgrade.")

    active_provider = provider or RazorpayProvider(s)
    await record_checkout_metric(redis_client, "started")
    receipt = f"rv_{business_id.hex[:12]}_{uuid.uuid4().hex[:12]}"
    try:
        return await active_provider.create_subscription_order(
            plan_code=plan_code,
            business_id=business_id,
            user_id=user_id,
            amount_paise=amount_paise,
            currency=currency,
            receipt=receipt,
        )
    except Exception as exc:
        await record_checkout_metric(redis_client, "failed")
        raise AppError(
            502,
            "payment_provider_unavailable",
            "Payment service could not start checkout right now. Nothing was charged.",
        ) from exc


async def ingest_billing_webhook(
    db: AsyncSession,
    *,
    raw_body: bytes,
    signature: str,
    header_event_id: str = "",
    provider: PaymentProvider | None = None,
    settings: Settings | None = None,
    now: datetime | None = None,
) -> tuple[str, str]:
    """Verify HMAC signature, deduplicate by event_id, and enqueue worker processing via outbox."""
    s = settings or get_settings()
    ts = now or _utcnow()
    active_provider = provider or RazorpayProvider(s)
    if not active_provider.verify_webhook_signature(raw_body, signature):
        raise AppError(401, "invalid_webhook_signature", "Webhook signature verification failed.")

    try:
        payload = json.loads(raw_body.decode("utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError) as exc:
        raise AppError(400, "invalid_webhook_payload", "Webhook body must be valid JSON.") from exc
    if not isinstance(payload, dict):
        raise AppError(400, "invalid_webhook_payload", "Webhook body must be a JSON object.")

    fallback_id = header_event_id.strip() or hashlib.sha256(raw_body).hexdigest()[:32]
    event = active_provider.parse_webhook_event(payload, fallback_event_id=fallback_id)
    if not event.event_id:
        raise AppError(400, "missing_event_id", "Webhook event id is missing.")

    existing = (
        await db.scalars(
            select(BillingWebhookEvent).where(BillingWebhookEvent.event_id == event.event_id)
        )
    ).first()
    if existing is not None:
        return "duplicate", event.event_id

    initial_status = "received" if event.subscription_status is not None else "ignored"
    rec = BillingWebhookEvent(
        id=new_uuid7(),
        provider=event.provider,
        event_id=event.event_id,
        event_type=event.event_type or "unknown",
        payload_json=payload,
        status=initial_status,
        created_at=ts,
        updated_at=ts,
    )
    db.add(rec)
    if initial_status == "received":
        db.add(
            OutboxEvent(
                id=new_uuid7(),
                business_id=None,  # Pre-RLS system outbox event (policy 0007 permits INSERT)
                topic="billing.webhook.process",
                payload_json={
                    "webhook_event_id": str(rec.id),
                    "event_id": event.event_id,
                    "provider": event.provider,
                    "event_type": event.event_type,
                    "business_id": str(event.business_id) if event.business_id else None,
                    "provider_subscription_id": event.provider_subscription_id,
                    "plan_code": event.plan_code,
                    "subscription_status": event.subscription_status,
                    "period_start": event.period_start.isoformat() if event.period_start else None,
                    "period_end": event.period_end.isoformat() if event.period_end else None,
                },
                status="pending",
                created_at=ts,
                updated_at=ts,
            )
        )
    try:
        await db.commit()
    except IntegrityError:
        await db.rollback()
        return "duplicate", event.event_id
    return ("accepted" if initial_status == "received" else "ignored"), event.event_id
