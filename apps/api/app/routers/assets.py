"""Step 5 media upload, signed GET, gallery list, and soft-delete endpoints.

Video bytes never pass through this API. All transfers use presigned S3-compatible URLs
(Garage on localhost in Phase 1, Cloudflare R2 later via env only).
"""
from __future__ import annotations

import time
import uuid
from datetime import UTC, datetime

from fastapi import APIRouter, Depends, Query, Request, Response
from fastapi.responses import RedirectResponse
from pydantic import BaseModel
from sqlalchemy import select

from app.core.config import get_settings
from app.core.errors import AppError
from app.core.urls import share_link_url
from app.db.compat import new_uuid7
from app.db.models.billing_ai_audit import AuditLog
from app.db.models.media import Asset
from app.deps.auth import BusinessContext, get_current_business
from app.schemas.assets import (
    AssetKind,
    AssetListResponse,
    SignedAssetUrlResponse,
    UploadCompleteBody,
    UploadCompleteResponse,
    UploadCreateBody,
    UploadCreateResponse,
)
from app.services.assets import (
    complete_multipart_upload,
    get_signed_asset_url,
    initiate_multipart_upload,
    list_assets,
    soft_delete_asset,
)
from app.services.storage import (
    IMMUTABLE_CACHE_CONTROL,
    StorageClient,
    build_storage_client,
    sign_local_token,
    verify_local_token,
)

router = APIRouter(prefix="/assets", tags=["assets"])


def get_storage_client() -> StorageClient:
    return build_storage_client()


@router.post(
    "/uploads",
    response_model=UploadCreateResponse,
    status_code=201,
    summary="Create multipart upload and return presigned part URLs",
)
async def post_asset_upload(
    body: UploadCreateBody,
    request: Request,
    response: Response,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
    storage: StorageClient = Depends(get_storage_client),  # noqa: B008
) -> UploadCreateResponse:
    from app.services.idempotency import (
        build_scope_key,
        check_idempotency,
        hash_request_body,
        store_idempotency,
    )

    idem_header = request.headers.get("Idempotency-Key", "").strip()
    if idem_header:
        scope_key = build_scope_key(str(ctx.business_id), "POST", "/assets/uploads", idem_header)
        req_hash = hash_request_body(body.model_dump(mode="json"))
        cached = await check_idempotency(ctx.db, scope_key=scope_key, request_hash=req_hash)
        if cached is not None:
            response.status_code = cached[0]
            return UploadCreateResponse.model_validate(cached[1])
    out = await initiate_multipart_upload(
        ctx.db,
        business_id=ctx.business_id,
        body=body,
        storage=storage,
    )
    if idem_header:
        await store_idempotency(
            ctx.db,
            scope_key=scope_key,
            request_hash=req_hash,
            status_code=201,
            response_json=out.model_dump(mode="json"),
        )
    return out


@router.post(
    "/uploads/{asset_id}/complete",
    response_model=UploadCompleteResponse,
    summary="Complete multipart upload and enqueue worker verification/proxy/variants",
)
async def post_asset_upload_complete(
    asset_id: uuid.UUID,
    body: UploadCompleteBody,
    request: Request,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
    storage: StorageClient = Depends(get_storage_client),  # noqa: B008
) -> UploadCompleteResponse:
    rid = getattr(request.state, "request_id", "-")
    asset = await complete_multipart_upload(
        ctx.db,
        business_id=ctx.business_id,
        asset_id=asset_id,
        body=body,
        storage=storage,
        request_id=rid,
    )
    return UploadCompleteResponse(
        asset_id=asset.id,
        status=asset.status,  # type: ignore[arg-type]
        verification_queued=True,
    )


@router.get(
    "",
    response_model=AssetListResponse,
    summary="List active business assets (returns 320 thumbnail variant only, ETag supported)",
)
async def get_assets(
    request: Request,
    response: Response,
    kind: AssetKind | None = Query(default=None),
    limit: int = Query(default=20, ge=1, le=50),
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
    storage: StorageClient = Depends(get_storage_client),  # noqa: B008
) -> AssetListResponse | Response:
    from app.core.http_cache import compute_etag, etag_matches

    items = await list_assets(
        ctx.db,
        business_id=ctx.business_id,
        kind=kind,
        limit=limit,
        storage=storage,
    )
    payload = AssetListResponse(items=items, next_cursor=None)
    etag = compute_etag(payload.model_dump_json().encode("utf-8"))
    if etag_matches(request.headers.get("If-None-Match"), etag):
        return Response(status_code=304, headers={"ETag": etag, "Cache-Control": "no-store"})
    response.headers["ETag"] = etag
    return payload


@router.get(
    "/{asset_id}/url",
    response_model=SignedAssetUrlResponse,
    summary="Get signed GET URL (expires in 15 minutes maximum, optional Content-Disposition)",
)
async def get_asset_url(
    asset_id: uuid.UUID,
    response: Response,
    download: bool = Query(default=False),
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
    storage: StorageClient = Depends(get_storage_client),  # noqa: B008
) -> SignedAssetUrlResponse:
    response.headers["Cache-Control"] = "no-store"
    aid, url, ttl = await get_signed_asset_url(
        ctx.db,
        business_id=ctx.business_id,
        asset_id=asset_id,
        storage=storage,
        download=download,
    )
    return SignedAssetUrlResponse(
        asset_id=aid,
        url=url,
        expires_in_seconds=ttl,
        cache_control=IMMUTABLE_CACHE_CONTROL,
    )


class ShareLinkResponse(BaseModel):
    asset_id: uuid.UUID
    share_url: str
    expires_in_seconds: int = 604_800
    reassurance: str = "Nothing posts without your approval. Easy undo anytime."


@router.post(
    "/{asset_id}/share-link",
    response_model=ShareLinkResponse,
    summary="Create a 7-day signed share link redirecting to a <=15-min storage URL",
)
async def post_asset_share_link(
    asset_id: uuid.UUID,
    request: Request,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> ShareLinkResponse:
    asset = (
        await ctx.db.scalars(
            select(Asset).where(
                Asset.id == asset_id,
                Asset.business_id == ctx.business_id,
                Asset.deleted_at.is_(None),
            )
        )
    ).first()
    if asset is None:
        raise AppError(404, "asset_not_found", "Asset not found.")

    s = get_settings()
    ttl_7d = 604_800
    tok = sign_local_token(
        action="share_redirect",
        key=asset.storage_key,
        expires_at=int(time.time()) + ttl_7d,
        secret=s.jwt_secret or "local-storage-dev-key",
    )
    ts = datetime.now(UTC)
    ctx.db.add(
        AuditLog(
            id=new_uuid7(),
            user_id=ctx.user.id,
            business_id=ctx.business_id,
            action="export.share_link_created",
            ip=request.client.host if request.client else None,
            ua=request.headers.get("user-agent"),
            created_at=ts,
            updated_at=ts,
        )
    )
    await ctx.db.commit()
    return ShareLinkResponse(
        asset_id=asset.id,
        share_url=share_link_url(tok),
        expires_in_seconds=ttl_7d,
    )


share_router = APIRouter(tags=["share"])


@share_router.get(
    "/share/{token}",
    summary="Resolve a 7-day share link into a fresh <=15-min signed storage URL",
    responses={307: {"description": "Redirect to short-lived signed media URL"}},
)
async def get_share_redirect(
    token: str,
    storage: StorageClient = Depends(get_storage_client),  # noqa: B008
) -> RedirectResponse:
    s = get_settings()
    data = verify_local_token(
        token,
        expected_action="share_redirect",
        secret=s.jwt_secret or "local-storage-dev-key",
    )
    ttl = min(s.signed_url_ttl_seconds, 900)
    signed = storage.presign_get_object(str(data["k"]), ttl)
    return RedirectResponse(url=signed, status_code=307, headers={"Cache-Control": "no-store"})


@router.delete(
    "/{asset_id}",
    status_code=204,
    summary="Soft-delete an asset",
)
async def delete_asset(
    asset_id: uuid.UUID,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> Response:
    await soft_delete_asset(ctx.db, business_id=ctx.business_id, asset_id=asset_id)
    return Response(status_code=204)
