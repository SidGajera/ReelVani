"""Step 9 render generation and partial-retry (P1-21) endpoints."""
from __future__ import annotations

import uuid

from fastapi import APIRouter, Depends, Request, Response

from app.db.retry import run_with_db_retry
from app.deps.auth import BusinessContext, get_current_business
from app.schemas.render import (
    GenerateRequestBody,
    GenerateResponse,
    RenderOutputResponse,
    RetryFailedResponse,
)
from app.services.render import create_generate_job, retry_failed_outputs

router = APIRouter(tags=["render"])


@router.post(
    "/projects/{project_id}/generate",
    response_model=GenerateResponse,
    status_code=202,
    summary="Create render job + per-option outputs (Policy Shield + atomic quota checked first)",
)
async def post_generate(
    project_id: uuid.UUID,
    body: GenerateRequestBody,
    request: Request,
    response: Response,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> GenerateResponse:
    rid = getattr(request.state, "request_id", "-")
    ip = request.client.host if request.client else None
    ua = request.headers.get("user-agent")
    idem_header = request.headers.get("Idempotency-Key", "").strip()
    effective_key = idem_header or body.idempotency_key
    from app.services.idempotency import (
        build_scope_key,
        check_idempotency,
        hash_request_body,
        store_idempotency,
    )

    req_hash = hash_request_body(body.model_dump(mode="json")) if idem_header else ""
    scope_key = (
        build_scope_key(str(ctx.business_id), "POST", f"/projects/{project_id}/generate", idem_header)
        if idem_header
        else ""
    )
    if idem_header:
        cached = await check_idempotency(ctx.db, scope_key=scope_key, request_hash=req_hash)
        if cached is not None:
            response.status_code = cached[0]
            return GenerateResponse.model_validate(cached[1])
    job, outputs, variant_map, plan_code, watermark_free, queue_pos, created = (
        await run_with_db_retry(
            ctx.db,
            lambda: create_generate_job(
                ctx.db,
                business_id=ctx.business_id,
                user_id=ctx.user.id,
                project_id=project_id,
                idempotency_key=effective_key,
                options=body.options,
                request_id=rid,
                ip=ip,
                ua=ua,
            ),
            operation="generate_quota_reserve",
        )
    )
    if not created:
        response.status_code = 200
    out = GenerateResponse(
        job_id=job.id,
        business_id=job.business_id,
        project_id=job.project_id,
        state=job.state,  # type: ignore[arg-type]
        progress_pct=job.progress_pct,
        stage=job.stage,
        watermark_free=watermark_free,
        plan_code=plan_code,
        queue_position=queue_pos,
        queue_message=(
            f"You are number {queue_pos} in line. We will notify you as soon as your reel is ready."
            if queue_pos is not None
            else None
        ),
        outputs=[
            RenderOutputResponse(
                id=o.id,
                kind=o.kind,  # type: ignore[arg-type]
                variant=variant_map.get(str(o.id)),
                state=o.state,  # type: ignore[arg-type]
                asset_id=o.asset_id,
                error_code=o.error_code,
            )
            for o in outputs
        ],
        created_at=job.created_at,
    )
    if idem_header:
        await store_idempotency(
            ctx.db,
            scope_key=scope_key,
            request_hash=req_hash,
            status_code=response.status_code,
            response_json=out.model_dump(mode="json"),
        )
    return out


@router.post(
    "/jobs/{job_id}/retry-failed",
    response_model=RetryFailedResponse,
    status_code=202,
    summary="P1-21 partial retry: re-queue only failed render outputs, keeping done ones",
)
async def post_retry_failed_outputs(
    job_id: uuid.UUID,
    request: Request,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> RetryFailedResponse:
    rid = getattr(request.state, "request_id", "-")
    ip = request.client.host if request.client else None
    ua = request.headers.get("user-agent")
    job, retried_ids, kept_done = await retry_failed_outputs(
        ctx.db,
        business_id=ctx.business_id,
        user_id=ctx.user.id,
        job_id=job_id,
        request_id=rid,
        ip=ip,
        ua=ua,
    )
    return RetryFailedResponse(
        job_id=job.id,
        state=job.state,  # type: ignore[arg-type]
        retried_output_ids=retried_ids,
        kept_done_count=kept_done,
    )
