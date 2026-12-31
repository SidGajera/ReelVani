"""PaymentProvider interface and Razorpay adapter (hosted checkout only, zero card data).

Never call any provider inside a DB transaction. Confirm subscriptions ONLY by signed webhook.
"""
from __future__ import annotations

import hashlib
import hmac
import uuid
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from typing import Any, Protocol

import httpx

from app.core.config import Settings, get_settings


@dataclass(frozen=True)
class CreatedPaymentOrder:
    provider: str
    order_id: str
    key_id: str
    amount_paise: int
    currency: str


@dataclass(frozen=True)
class NormalizedWebhookEvent:
    provider: str
    event_id: str
    event_type: str
    business_id: uuid.UUID | None
    provider_subscription_id: str | None
    plan_code: str
    subscription_status: str | None  # active, trialing, past_due, cancelled, or None
    period_start: datetime | None
    period_end: datetime | None


class PaymentProvider(Protocol):
    name: str

    async def create_subscription_order(
        self,
        *,
        plan_code: str,
        business_id: uuid.UUID,
        user_id: uuid.UUID,
        amount_paise: int,
        currency: str,
        receipt: str,
    ) -> CreatedPaymentOrder: ...

    def verify_webhook_signature(self, raw_body: bytes, signature: str) -> bool: ...

    def parse_webhook_event(
        self,
        payload: dict[str, Any],
        *,
        fallback_event_id: str = "",
    ) -> NormalizedWebhookEvent: ...


def verify_hmac_sha256_signature(raw_body: bytes, signature: str, secret: str) -> bool:
    """Constant-time HMAC-SHA256 verification matching Razorpay's webhook spec."""
    if not secret or not signature:
        return False
    expected = hmac.new(secret.encode("utf-8"), raw_body, hashlib.sha256).hexdigest()
    return hmac.compare_digest(expected, signature.strip().lower())


def _ts_from_epoch(raw: Any) -> datetime | None:
    if isinstance(raw, (int, float)) and raw > 0:
        return datetime.fromtimestamp(float(raw), tz=UTC)
    return None


def _parse_uuid_safe(raw: Any) -> uuid.UUID | None:
    if not raw:
        return None
    try:
        return uuid.UUID(str(raw))
    except (TypeError, ValueError):
        return None


_RAZORPAY_EVENT_STATUS_MAP: dict[str, str] = {
    "subscription.activated": "active",
    "subscription.charged": "active",
    "subscription.resumed": "active",
    "payment.captured": "active",
    "subscription.pending": "past_due",
    "subscription.halted": "past_due",
    "subscription.cancelled": "cancelled",
    "subscription.completed": "cancelled",
}


class RazorpayProvider:
    """Razorpay REST adapter using async httpx with strict timeouts."""

    name = "razorpay"

    def __init__(self, settings: Settings | None = None) -> None:
        self._s = settings or get_settings()

    async def create_subscription_order(
        self,
        *,
        plan_code: str,
        business_id: uuid.UUID,
        user_id: uuid.UUID,
        amount_paise: int,
        currency: str,
        receipt: str,
    ) -> CreatedPaymentOrder:
        if not self._s.razorpay_key_id or not self._s.razorpay_key_secret:
            raise RuntimeError("Razorpay credentials are not configured.")
        base = self._s.razorpay_api_base_url.rstrip("/")
        auth = (self._s.razorpay_key_id, self._s.razorpay_key_secret)
        notes = {
            "business_id": str(business_id),
            "user_id": str(user_id),
            "plan_code": plan_code,
        }
        async with httpx.AsyncClient(timeout=self._s.http_timeout_seconds) as client:
            if self._s.razorpay_plan_studio_id:
                resp = await client.post(
                    f"{base}/subscriptions",
                    auth=auth,
                    json={
                        "plan_id": self._s.razorpay_plan_studio_id,
                        "total_count": 12,
                        "quantity": 1,
                        "notes": notes,
                    },
                )
            else:
                resp = await client.post(
                    f"{base}/orders",
                    auth=auth,
                    json={
                        "amount": amount_paise,
                        "currency": currency,
                        "receipt": receipt[:40],
                        "notes": notes,
                    },
                )
            resp.raise_for_status()
            data = resp.json()
        order_id = str(data.get("id") or "")
        if not order_id:
            raise RuntimeError("Razorpay returned empty order/subscription id.")
        return CreatedPaymentOrder(
            provider=self.name,
            order_id=order_id,
            key_id=self._s.razorpay_key_id,
            amount_paise=amount_paise,
            currency=currency,
        )

    def verify_webhook_signature(self, raw_body: bytes, signature: str) -> bool:
        return verify_hmac_sha256_signature(raw_body, signature, self._s.razorpay_webhook_secret)

    def parse_webhook_event(
        self,
        payload: dict[str, Any],
        *,
        fallback_event_id: str = "",
    ) -> NormalizedWebhookEvent:
        event_type = str(payload.get("event") or "").strip()
        raw_event_id = str(payload.get("event_id") or payload.get("id") or fallback_event_id).strip()
        raw_pl = payload.get("payload")
        raw_payload: dict[str, Any] = raw_pl if isinstance(raw_pl, dict) else {}

        raw_sub = raw_payload.get("subscription")
        sub_entity: dict[str, Any] = (
            raw_sub.get("entity", {}) if isinstance(raw_sub, dict) and isinstance(raw_sub.get("entity"), dict) else {}
        )
        raw_pay = raw_payload.get("payment")
        pay_entity: dict[str, Any] = (
            raw_pay.get("entity", {}) if isinstance(raw_pay, dict) and isinstance(raw_pay.get("entity"), dict) else {}
        )
        entity: dict[str, Any] = sub_entity or pay_entity
        raw_notes = entity.get("notes")
        notes: dict[str, Any] = raw_notes if isinstance(raw_notes, dict) else {}

        biz_id = _parse_uuid_safe(notes.get("business_id"))
        plan_code = str(notes.get("plan_code") or "studio").strip().lower()
        provider_sub_id = str(sub_entity.get("id") or pay_entity.get("subscription_id") or pay_entity.get("order_id") or "").strip() or None

        period_start = _ts_from_epoch(sub_entity.get("current_start")) or _ts_from_epoch(payload.get("created_at"))
        period_end = _ts_from_epoch(sub_entity.get("current_end"))
        if period_start is not None and period_end is None:
            period_end = period_start + timedelta(days=30)

        return NormalizedWebhookEvent(
            provider=self.name,
            event_id=raw_event_id,
            event_type=event_type,
            business_id=biz_id,
            provider_subscription_id=provider_sub_id,
            plan_code=plan_code,
            subscription_status=_RAZORPAY_EVENT_STATUS_MAP.get(event_type),
            period_start=period_start,
            period_end=period_end,
        )
