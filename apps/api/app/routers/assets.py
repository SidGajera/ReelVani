"""Step 5 media upload, signed GET, gallery list, and soft-delete endpoints.

Video bytes never pass through this API. All transfers use presigned S3-compatible URLs
(Garage on localhost in Phase 1, Cloudflare R2 later via env only).
"""
from __future__ import annotations

import uuid

from fastapi import APIRouter, Depends, Query, Request, Response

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
from app.services.storage import IMMUTABLE_CACHE_CONTROL, StorageClient, build_storage_client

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
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
    storage: StorageClient = Depends(get_storage_client),  # noqa: B008
) -> UploadCreateResponse:
    return await initiate_multipart_upload(
        ctx.db,
        business_id=ctx.business_id,
        body=body,
        storage=storage,
    )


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
    summary="List active business assets (returns 320 thumbnail variant only)",
)
async def get_assets(
    kind: AssetKind | None = Query(default=None),
    limit: int = Query(default=24, ge=1, le=50),
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
    storage: StorageClient = Depends(get_storage_client),  # noqa: B008
) -> AssetListResponse:
    items = await list_assets(
        ctx.db,
        business_id=ctx.business_id,
        kind=kind,
        limit=limit,
        storage=storage,
    )
    return AssetListResponse(items=items, next_cursor=None)


@router.get(
    "/{asset_id}/url",
    response_model=SignedAssetUrlResponse,
    summary="Get signed GET URL (expires in 15 minutes maximum)",
)
async def get_asset_url(
    asset_id: uuid.UUID,
    response: Response,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
    storage: StorageClient = Depends(get_storage_client),  # noqa: B008
) -> SignedAssetUrlResponse:
    response.headers["Cache-Control"] = "no-store"
    aid, url, ttl = await get_signed_asset_url(
        ctx.db,
        business_id=ctx.business_id,
        asset_id=asset_id,
        storage=storage,
    )
    return SignedAssetUrlResponse(
        asset_id=aid,
        url=url,
        expires_in_seconds=ttl,
        cache_control=IMMUTABLE_CACHE_CONTROL,
    )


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
