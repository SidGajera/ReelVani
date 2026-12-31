"""Step 12 billing, plans, usage metering, checkout, and signed Razorpay webhook endpoints."""
from __future__ import annotations

from fastapi import APIRouter, Depends, Request, Response
from redis.asyncio import Redis
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.redis import get_redis
from app.db.session import get_async_db
from app.deps.auth import BusinessContext, get_current_business
from app.schemas.billing import (
    CheckoutRequestBody,
    CheckoutResponse,
    PlanItemResponse,
    PlansListResponse,
    UsageResponse,
    WebhookAckResponse,
)
from app.services.billing import (
    get_usage_summary,
    ingest_billing_webhook,
    list_plans_cached,
    start_subscription_checkout,
)

router = APIRouter(tags=["billing"])


@router.get(
    "/plans",
    response_model=PlansListResponse,
    summary="List plans (Redis-cached catalog with placeholder prices from env)",
)
async def get_plans(
    response: Response,
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
    redis_client: Redis = Depends(get_redis),  # noqa: B008
) -> PlansListResponse:
    s = get_settings()
    items = await list_plans_cached(db, redis_client=redis_client, settings=s)
    response.headers["Cache-Control"] = f"public, max-age={s.billing_cache_ttl_seconds}"
    return PlansListResponse(
        billing_enabled=s.billing_enabled,
        items=[PlanItemResponse.model_validate(i) for i in items],
    )


@router.get(
    "/usage",
    response_model=UsageResponse,
    summary="Return current billing period usage (used, limit, resets_on) for active business",
)
async def get_usage(
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> UsageResponse:
    s = get_settings()
    summary = await get_usage_summary(ctx.db, business_id=ctx.business_id)
    return UsageResponse(**summary, billing_enabled=s.billing_enabled)


@router.post(
    "/billing/checkout",
    response_model=CheckoutResponse,
    status_code=201,
    summary="Create hosted payment order in one short request (no DB tx around provider, no card data)",
)
async def post_billing_checkout(
    body: CheckoutRequestBody,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
    redis_client: Redis = Depends(get_redis),  # noqa: B008
) -> CheckoutResponse:
    s = get_settings()
    plans = await list_plans_cached(ctx.db, redis_client=redis_client, settings=s)
    target = next((p for p in plans if p["code"] == body.plan_code), None)
    amount_paise = int(target["price_paise_placeholder"]) if target else s.studio_price_paise_placeholder
    # Release DB transaction BEFORE calling the external payment provider.
    await ctx.db.rollback()
    order = await start_subscription_checkout(
        business_id=ctx.business_id,
        user_id=ctx.user.id,
        plan_code=body.plan_code,
        amount_paise=amount_paise,
        redis_client=redis_client,
        settings=s,
    )
    return CheckoutResponse(
        provider=order.provider,
        order_id=order.order_id,
        key_id=order.key_id,
        plan_code=body.plan_code,
        amount_paise=order.amount_paise,
        currency=order.currency,
        business_id=ctx.business_id,
    )


@router.post(
    "/webhooks/razorpay",
    response_model=WebhookAckResponse,
    summary="Verify Razorpay webhook HMAC signature, deduplicate, and enqueue worker processing",
)
async def post_razorpay_webhook(
    request: Request,
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> WebhookAckResponse:
    raw_body = await request.body()
    signature = request.headers.get("X-Razorpay-Signature", "")
    header_event_id = request.headers.get("X-Razorpay-Event-Id", "")
    status, event_id = await ingest_billing_webhook(
        db,
        raw_body=raw_body,
        signature=signature,
        header_event_id=header_event_id,
        settings=get_settings(),
    )
    return WebhookAckResponse(
        status=status,  # type: ignore[arg-type]
        event_id=event_id,
        provider="razorpay",
    )
