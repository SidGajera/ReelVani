"""Step 4 onboarding endpoints: profile, businesses, logo contract, and brand memory."""
from __future__ import annotations

import time
import uuid
from datetime import UTC, datetime

from fastapi import APIRouter, Depends, Request, Response
from pydantic import BaseModel
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.storage_key import build_asset_key, validate_storage_key
from app.core.urls import share_link_url
from app.db.compat import new_uuid7
from app.db.models.billing_ai_audit import AuditLog
from app.db.models.business import Business
from app.db.models.jobs import OutboxEvent
from app.db.models.media import Asset
from app.db.models.user import User
from app.db.session import get_async_db
from app.deps.auth import BusinessContext, get_current_business, get_current_user
from app.routers.assets import get_storage_client
from app.schemas.onboarding import (
    BrandMemoryItem,
    BrandMemoryListResponse,
    BrandMemoryPutBody,
    BusinessCreateBody,
    BusinessListResponse,
    BusinessResponse,
    BusinessUpdateBody,
    LogoUploadContractBody,
    LogoUploadContractResponse,
    ProfileResponse,
    ProfileUpdateBody,
)
from app.services.brand_tint import pick_wcag_aa_brand_tint
from app.services.onboarding import (
    archive_business,
    create_business,
    get_owned_business,
    list_brand_memory,
    list_businesses_for_user,
    update_business,
    update_profile,
    upsert_brand_memory,
)
from app.services.storage import StorageClient, enforce_disk_guard, sign_local_token

router = APIRouter(tags=["onboarding"])


def _to_profile(user: User) -> ProfileResponse:
    return ProfileResponse(
        id=user.id,
        first_name=user.first_name,
        last_name=user.last_name,
        email=user.email,
        email_verified=user.email_verified_at is not None,
        phone_e164=user.phone_e164,
        phone_verified=True,
        language=user.language,  # type: ignore[arg-type]
    )


def _to_business(b: Business, role: str) -> BusinessResponse:
    return BusinessResponse(
        id=b.id,
        name=b.name,
        role=role,
        category=b.category,
        language_default=b.language_default,  # type: ignore[arg-type]
        address_line1=b.address_line1,
        address_line2=b.address_line2,
        city=b.city,
        state=b.state,
        pincode=b.pincode,
        country=b.country,
        phone_e164=b.phone_e164,
        description=b.description,
        logo_asset_id=b.logo_asset_id,
        brand_tint_hex=b.brand_tint_hex,
        ai_assist_enabled=b.ai_assist_enabled,
        created_at=b.created_at,
    )


@router.get("/me/profile", response_model=ProfileResponse, summary="Get personal profile")
async def get_my_profile(
    user: User = Depends(get_current_user),  # noqa: B008
) -> ProfileResponse:
    return _to_profile(user)


@router.put("/me/profile", response_model=ProfileResponse, summary="Update personal profile")
async def put_my_profile(
    body: ProfileUpdateBody,
    request: Request,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> ProfileResponse:
    rid = getattr(request.state, "request_id", "-")
    updated = await update_profile(db, user=user, body=body, request_id=rid)
    return _to_profile(updated)


@router.get("/businesses", response_model=BusinessListResponse, summary="List accessible businesses (ETag supported)")
async def get_businesses(
    request: Request,
    response: Response,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> BusinessListResponse | Response:
    from app.core.http_cache import compute_etag, etag_matches

    rows = await list_businesses_for_user(db, user_id=user.id)
    payload = BusinessListResponse(items=[_to_business(b, role) for b, role in rows])
    etag = compute_etag(payload.model_dump_json().encode("utf-8"))
    if etag_matches(request.headers.get("If-None-Match"), etag):
        return Response(status_code=304, headers={"ETag": etag, "Cache-Control": "no-store"})
    response.headers["ETag"] = etag
    return payload


@router.post(
    "/businesses",
    response_model=BusinessResponse,
    status_code=201,
    summary="Create a business and seed category default brand memory",
)
async def post_business(
    body: BusinessCreateBody,
    request: Request,
    response: Response,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> BusinessResponse:
    from app.services.idempotency import (
        build_scope_key,
        check_idempotency,
        hash_request_body,
        store_idempotency,
    )

    idem_header = request.headers.get("Idempotency-Key", "").strip()
    if idem_header:
        scope_key = build_scope_key(str(user.id), "POST", "/businesses", idem_header)
        req_hash = hash_request_body(body.model_dump(mode="json"))
        cached = await check_idempotency(db, scope_key=scope_key, request_hash=req_hash)
        if cached is not None:
            response.status_code = cached[0]
            return BusinessResponse.model_validate(cached[1])
    business = await create_business(db, user=user, body=body)
    out = _to_business(business, "owner")
    if idem_header:
        await store_idempotency(
            db,
            scope_key=scope_key,
            request_hash=req_hash,
            status_code=201,
            response_json=out.model_dump(mode="json"),
        )
    return out


@router.put(
    "/businesses/{business_id}",
    response_model=BusinessResponse,
    summary="Update business details",
)
async def put_business(
    business_id: uuid.UUID,
    body: BusinessUpdateBody,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> BusinessResponse:
    business, role = await update_business(db, user_id=user.id, business_id=business_id, body=body)
    return _to_business(business, role)


@router.delete(
    "/businesses/{business_id}",
    status_code=204,
    summary="Archive (soft-delete) a business",
)
async def delete_business(
    business_id: uuid.UUID,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> Response:
    await archive_business(db, user_id=user.id, business_id=business_id)
    return Response(status_code=204)


@router.post(
    "/businesses/{business_id}/logo",
    response_model=LogoUploadContractResponse,
    summary="Create presigned logo upload URL and save WCAG AA brand tint",
)
async def post_business_logo_contract(
    business_id: uuid.UUID,
    body: LogoUploadContractBody,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
    storage: StorageClient = Depends(get_storage_client),  # noqa: B008
) -> LogoUploadContractResponse:
    s = get_settings()
    enforce_disk_guard(s)
    business, _role = await get_owned_business(db, user_id=user.id, business_id=business_id)
    asset_id = new_uuid7()
    key = build_asset_key(business.id, asset_id, "original")
    ttl = min(s.signed_url_ttl_seconds, 900)
    upload_url = storage.presign_put_object(key, body.mime, ttl)
    tint = pick_wcag_aa_brand_tint(body.dominant_hex or business.brand_tint_hex or "#059669")
    business.brand_tint_hex = tint
    business.logo_asset_id = asset_id
    db.add(
        Asset(
            id=asset_id,
            business_id=business.id,
            kind="logo",
            storage_key=key,
            bytes=body.bytes,
            mime=body.mime,
            status="uploading",
            sha256=body.sha256,
        )
    )
    await db.commit()
    return LogoUploadContractResponse(
        asset_id=asset_id,
        upload_url=upload_url,
        expires_in_seconds=ttl,
        brand_tint_hex=tint,
    )


@router.get(
    "/brand-memory",
    response_model=BrandMemoryListResponse,
    summary="Get brand memory for the active business (X-Business-Id)",
)
async def get_brand_memory(
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> BrandMemoryListResponse:
    rows = await list_brand_memory(ctx.db, business_id=ctx.business_id)
    return BrandMemoryListResponse(
        business_id=ctx.business_id,
        items=[
            BrandMemoryItem(
                key=r.key,
                value_json=r.value_json,
                locked=r.locked,
                source=r.source,  # type: ignore[arg-type]
            )
            for r in rows
        ],
    )


@router.put(
    "/brand-memory",
    response_model=BrandMemoryListResponse,
    summary="Upsert brand memory entries for the active business (X-Business-Id)",
)
async def put_brand_memory(
    body: BrandMemoryPutBody,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> BrandMemoryListResponse:
    rows = await upsert_brand_memory(ctx.db, business_id=ctx.business_id, items=body.items)
    return BrandMemoryListResponse(
        business_id=ctx.business_id,
        items=[
            BrandMemoryItem(
                key=r.key,
                value_json=r.value_json,
                locked=r.locked,
                source=r.source,  # type: ignore[arg-type]
            )
            for r in rows
        ],
    )


class BusinessExportResponse(BaseModel):
    export_id: uuid.UUID
    business_id: uuid.UUID
    state: str
    storage_key: str
    download_url: str
    expires_in_seconds: int
    reassurance: str = "Nothing posts without your approval. Easy undo anytime."


@router.post(
    "/businesses/{business_id}/export",
    response_model=BusinessExportResponse,
    status_code=202,
    summary="Queue a full portable ZIP export for one business (7-day signed download URL)",
)
async def post_business_export(
    business_id: uuid.UUID,
    request: Request,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> BusinessExportResponse:
    business, _role = await get_owned_business(db, user_id=user.id, business_id=business_id)
    s = get_settings()
    export_id = new_uuid7()
    storage_key = validate_storage_key(f"{business.id}/exports/{export_id}.zip")
    ttl_7d = 604_800
    tok = sign_local_token(
        action="share_redirect",
        key=storage_key,
        expires_at=int(time.time()) + ttl_7d,
        secret=s.jwt_secret or "local-storage-dev-key",
    )
    ts = datetime.now(UTC)
    rid = getattr(request.state, "request_id", "-")
    db.add(
        OutboxEvent(
            id=new_uuid7(),
            business_id=business.id,
            topic="business.export",
            payload_json={
                "business_id": str(business.id),
                "export_id": str(export_id),
                "storage_key": storage_key,
                "requested_by_user_id": str(user.id),
                "request_id": rid,
            },
            status="pending",
            created_at=ts,
            updated_at=ts,
        )
    )
    db.add(
        AuditLog(
            id=new_uuid7(),
            user_id=user.id,
            business_id=business.id,
            action="business.export_requested",
            ip=request.client.host if request.client else None,
            ua=request.headers.get("user-agent"),
            created_at=ts,
            updated_at=ts,
        )
    )
    await db.commit()
    return BusinessExportResponse(
        export_id=export_id,
        business_id=business.id,
        state="queued",
        storage_key=storage_key,
        download_url=share_link_url(tok),
        expires_in_seconds=ttl_7d,
    )
