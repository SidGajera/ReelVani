"""Step 12 worker tests: billing.webhook.process idempotency and subscription transitions."""
from __future__ import annotations

import uuid
from datetime import UTC, datetime, timedelta
from typing import Any

import pytest

from worker.job import JobEnvelope, JobState
from worker.queues import QUEUE_MEDIA, route_topic_to_queue
from worker.tasks.billing_webhook import handle_billing_webhook


def test_billing_webhook_routes_to_media_queue() -> None:
    assert route_topic_to_queue("billing.webhook.process") == QUEUE_MEDIA


@pytest.mark.asyncio
async def test_billing_webhook_handler_validates_and_is_idempotent() -> None:
    biz_id = str(uuid.uuid4())
    now = datetime(2026, 12, 15, 10, 0, tzinfo=UTC)
    processed_events: set[str] = set()
    subs: dict[str, str] = {}

    async def _fake_apply(normalized: dict[str, Any]) -> str:
        eid = str(normalized["event_id"])
        if eid in processed_events:
            return "duplicate"
        processed_events.add(eid)
        subs[str(normalized["business_id"])] = str(normalized["subscription_status"])
        return "processed"

    env = JobEnvelope(
        job_id="j-wh-1",
        tenant_id="-",
        task="billing.webhook.process",
        idempotency_key="wh-1",
        params={
            "event_id": "evt_1001",
            "business_id": biz_id,
            "plan_code": "studio",
            "subscription_status": "active",
            "period_start": now.isoformat(),
            "period_end": (now + timedelta(days=30)).isoformat(),
        },
    )

    first = await handle_billing_webhook(env, apply_fn=_fake_apply)
    assert first.state == JobState.DONE
    assert first.outputs["status"] == "processed"
    assert subs[biz_id] == "active"

    # Exact replay MUST report duplicate and not mutate state twice.
    replay = await handle_billing_webhook(env, apply_fn=_fake_apply)
    assert replay.state == JobState.DONE
    assert replay.outputs["status"] == "duplicate"
    assert subs[biz_id] == "active"

    # Invalid business_id fails cleanly.
    bad = await handle_billing_webhook(
        JobEnvelope(
            job_id="j-wh-bad",
            tenant_id="-",
            task="billing.webhook.process",
            idempotency_key="wh-bad",
            params={"event_id": "evt_bad", "business_id": "not-a-uuid", "subscription_status": "active"},
        ),
        apply_fn=_fake_apply,
    )
    assert bad.state == JobState.FAILED and bad.error_code == "invalid_business_id"
