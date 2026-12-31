"""Asset upload, complete, signed GET, gallery list, and soft-delete service."""
from __future__ import annotations

import math
import uuid
from datetime import UTC, datetime

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_settings
from app.core.errors import AppError
from app.core.storage_key import build_asset_key
from app.db.compat import new_uuid7
from app.db.models.jobs import OutboxEvent
from app.db.models.media import Asset
from app.schemas.assets import (
    AssetListItem,
    PresignedPartSchema,
    UploadCompleteBody,
    UploadCreateBody,
    UploadCreateResponse,
)
from app.services.storage import (
    CompletedPart,
    StorageClient,
    enforce_disk_guard,
)
from app.services.upload_validation import validate_declared_upload


def _utcnow() -> datetime:
    return datetime.now(UTC)


async def initiate_multipart_upload(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    body: UploadCreateBody,
    storage: StorageClient,
    settings: Settings | None = None,
    now: datetime | None = None,
) -> UploadCreateResponse:
    s = settings or get_settings()
    ts = now or _utcnow()

    enforce_disk_guard(s)
    validate_declared_upload(
        kind=body.kind,
        mime=body.mime,
        byte_size=body.bytes,
        duration_ms=body.duration_ms,
    )

    asset_id = new_uuid7()
    key = build_asset_key(business_id, asset_id, "original")
    part_size = body.part_size_bytes or s.upload_part_size_bytes
    part_count = max(1, math.ceil(body.bytes / part_size))
    ttl = min(s.signed_url_ttl_seconds, 900)

    upload_id = storage.create_multipart_upload(key, body.mime.strip().lower())
    parts = [
        PresignedPartSchema(
            part_number=n,
            url=storage.presign_upload_part(key, upload_id, n, ttl),
        )
        for n in range(1, part_count + 1)
    ]

    asset = Asset(
        id=asset_id,
        business_id=business_id,
        kind=body.kind,
        storage_key=key,
        bytes=body.bytes,
        mime=body.mime.strip().lower(),
        duration_ms=body.duration_ms,
        status="uploading",
        sha256=body.sha256,
        created_at=ts,
        updated_at=ts,
    )
    db.add(asset)
    await db.commit()

    return UploadCreateResponse(
        asset_id=asset_id,
        storage_key=key,
        upload_id=upload_id,
        part_size_bytes=part_size,
        parts=parts,
        expires_in_seconds=ttl,
    )


async def complete_multipart_upload(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    asset_id: uuid.UUID,
    body: UploadCompleteBody,
    storage: StorageClient,
    request_id: str,
    now: datetime | None = None,
) -> Asset:
    ts = now or _utcnow()
    asset = (
        await db.scalars(
            select(Asset).where(
                Asset.id == asset_id,
                Asset.business_id == business_id,
                Asset.deleted_at.is_(None),
            )
        )
    ).first()
    if asset is None:
        raise AppError(404, "asset_not_found", "Asset not found.")

    if asset.status == "rejected":
        raise AppError(422, "asset_rejected", "This file did not pass media checks.")

    storage.complete_multipart_upload(
        asset.storage_key,
        body.upload_id,
        [CompletedPart(part_number=p.part_number, etag=p.etag) for p in body.parts],
    )
    if body.width is not None:
        asset.width = body.width
    if body.height is not None:
        asset.height = body.height
    if body.duration_ms is not None:
        asset.duration_ms = body.duration_ms
    asset.updated_at = ts

    # Transactional outbox: worker verifies magic bytes, size, ffprobe metadata,
    # sets status ready/rejected, and enqueues thumbnail + waveform + proxy + image variants.
    db.add(
        OutboxEvent(
            id=new_uuid7(),
            business_id=business_id,
            topic="asset.verify_and_process",
            payload_json={
                "asset_id": str(asset.id),
                "business_id": str(business_id),
                "storage_key": asset.storage_key,
                "kind": asset.kind,
                "declared_mime": asset.mime,
                "declared_bytes": asset.bytes,
                "request_id": request_id,
            },
            status="pending",
            created_at=ts,
            updated_at=ts,
        )
    )
    await db.commit()
    return asset


async def list_assets(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    kind: str | None = None,
    limit: int = 24,
    storage: StorageClient | None = None,
    settings: Settings | None = None,
) -> list[AssetListItem]:
    s = settings or get_settings()
    capped = max(1, min(limit, 50))
    stmt = select(Asset).where(Asset.business_id == business_id, Asset.deleted_at.is_(None))
    if kind:
        stmt = stmt.where(Asset.kind == kind)
    stmt = stmt.order_by(Asset.created_at.desc()).limit(capped)
    rows = list((await db.scalars(stmt)).all())

    ttl = min(s.signed_url_ttl_seconds, 900)
    items: list[AssetListItem] = []
    for row in rows:
        # List responses reference ONLY the 320 variant (never full originals).
        thumb_url: str | None = None
        thumb_bytes: int | None = None
        if storage is not None and row.status == "ready":
            thumb_key = build_asset_key(business_id, row.id, "thumb.jpg")
            thumb_url = storage.presign_get_object(thumb_key, ttl)
            thumb_bytes = min(row.bytes, s.list_image_max_bytes) if row.kind == "thumbnail" else None
        items.append(
            AssetListItem(
                id=row.id,
                kind=row.kind,  # type: ignore[arg-type]
                status=row.status,  # type: ignore[arg-type]
                mime=row.mime,
                bytes=row.bytes,
                duration_ms=row.duration_ms,
                width=row.width,
                height=row.height,
                thumbnail_320_url=thumb_url,
                thumbnail_320_bytes=thumb_bytes,
                blur_placeholder=None,
                created_at=row.created_at,
            )
        )
    return items


async def get_signed_asset_url(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    asset_id: uuid.UUID,
    storage: StorageClient,
    download: bool = False,
    settings: Settings | None = None,
) -> tuple[uuid.UUID, str, int]:
    s = settings or get_settings()
    asset = (
        await db.scalars(
            select(Asset).where(
                Asset.id == asset_id,
                Asset.business_id == business_id,
                Asset.deleted_at.is_(None),
            )
        )
    ).first()
    if asset is None:
        raise AppError(404, "asset_not_found", "Asset not found.")
    ttl = min(s.signed_url_ttl_seconds, 900)
    filename: str | None = None
    if download:
        ext = _ext_for_mime(asset.mime)
        filename = f"reelvani-{str(asset.id)[:8]}{ext}"
    url = storage.presign_get_object(asset.storage_key, ttl, download_filename=filename)
    return asset.id, url, ttl


def _ext_for_mime(mime: str) -> str:
    return {
        "video/mp4": ".mp4",
        "video/quicktime": ".mov",
        "video/webm": ".webm",
        "image/jpeg": ".jpg",
        "image/png": ".png",
        "image/webp": ".webp",
        "audio/mpeg": ".mp3",
        "text/plain": ".srt",
        "text/plain; charset=utf-8": ".srt",
        "application/zip": ".zip",
    }.get(mime.strip().lower(), ".bin")


async def soft_delete_asset(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    asset_id: uuid.UUID,
    now: datetime | None = None,
) -> None:
    ts = now or _utcnow()
    asset = (
        await db.scalars(
            select(Asset).where(
                Asset.id == asset_id,
                Asset.business_id == business_id,
                Asset.deleted_at.is_(None),
            )
        )
    ).first()
    if asset is None:
        raise AppError(404, "asset_not_found", "Asset not found.")
    asset.deleted_at = ts
    asset.updated_at = ts
    await db.commit()
