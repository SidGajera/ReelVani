"""Worker handler for idempotent `billing.webhook.process` events."""
from __future__ import annotations

import uuid
from collections.abc import Awaitable, Callable
from datetime import UTC, datetime, timedelta
from typing import Any

from worker.job import JobEnvelope, JobOutcome, JobState

ApplySubscriptionFn = Callable[
    [dict[str, Any]],
    Awaitable[str],  # returns "processed", "duplicate", or "ignored"
]


def _parse_iso(raw: Any) -> datetime | None:
    if not raw:
        return None
    try:
        dt = datetime.fromisoformat(str(raw).replace("Z", "+00:00"))
        return dt if dt.tzinfo is not None else dt.replace(tzinfo=UTC)
    except ValueError:
        return None


async def handle_billing_webhook(
    envelope: JobEnvelope,
    *,
    apply_fn: ApplySubscriptionFn | None = None,
) -> JobOutcome:
    """Process one verified payment webhook idempotently via `apply_fn`."""
    params = envelope.params
    event_id = str(params.get("event_id") or "").strip()
    business_id = str(params.get("business_id") or "").strip()
    sub_status = str(params.get("subscription_status") or "").strip()
    if not event_id:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="missing_event_id",
            error_message="Billing webhook payload is missing event_id.",
        )
    if not business_id or not sub_status:
        return JobOutcome(
            state=JobState.DONE,
            outputs={"status": "ignored", "event_id": event_id},
        )
    try:
        uuid.UUID(business_id)
    except ValueError:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="invalid_business_id",
            error_message="Billing webhook contains invalid business_id.",
        )

    now = datetime.now(UTC)
    period_start = _parse_iso(params.get("period_start")) or now
    period_end = _parse_iso(params.get("period_end")) or (period_start + timedelta(days=30))
    normalized = {
        "webhook_event_id": str(params.get("webhook_event_id") or ""),
        "event_id": event_id,
        "provider": str(params.get("provider") or "razorpay"),
        "business_id": business_id,
        "provider_subscription_id": params.get("provider_subscription_id"),
        "plan_code": str(params.get("plan_code") or "studio"),
        "subscription_status": sub_status,
        "period_start": period_start,
        "period_end": period_end,
    }
    if apply_fn is None:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="webhook_store_not_configured",
            error_message="No database callback configured for billing webhook processing.",
        )
    result_status = await apply_fn(normalized)
    return JobOutcome(
        state=JobState.DONE,
        outputs={
            "status": result_status,
            "event_id": event_id,
            "business_id": business_id,
            "subscription_status": sub_status,
        },
    )
