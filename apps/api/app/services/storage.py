"""S3-compatible object storage adapter (Garage on VPS in Phase 1, Cloudflare R2 later).

Video/image bytes NEVER pass through the API. Upload and download use presigned URLs
expiring in at most 15 minutes (900 seconds). Includes disk usage guard (70% warn, 85% reject).
"""
from __future__ import annotations

import logging
import shutil
from dataclasses import dataclass
from typing import Any, Protocol

from app.core.config import Settings, get_settings
from app.core.errors import AppError

log = logging.getLogger("reelvani.storage")

IMMUTABLE_CACHE_CONTROL = "public, max-age=31536000, immutable"
IMAGE_VARIANT_WIDTHS: tuple[int, ...] = (64, 128, 256, 320, 640, 1080)
IMAGE_VARIANT_FORMATS: tuple[str, ...] = ("webp", "avif", "jpg")


@dataclass(frozen=True)
class PresignedPart:
    part_number: int
    url: str


@dataclass(frozen=True)
class CompletedPart:
    part_number: int
    etag: str


@dataclass(frozen=True)
class DiskStatus:
    used_pct: float
    warning: bool
    rejected: bool


class StorageClient(Protocol):
    def create_multipart_upload(self, key: str, content_type: str) -> str: ...
    def presign_upload_part(self, key: str, upload_id: str, part_number: int, expires_in: int) -> str: ...
    def complete_multipart_upload(self, key: str, upload_id: str, parts: list[CompletedPart]) -> None: ...
    def presign_put_object(self, key: str, content_type: str, expires_in: int) -> str: ...
    def presign_get_object(self, key: str, expires_in: int) -> str: ...
    def head_object_bytes(self, key: str) -> int: ...


def check_disk_guard(settings: Settings | None = None) -> DiskStatus:
    """Refuse new uploads above 85% disk use; emit warning alert at 70%."""
    s = settings or get_settings()
    target = s.resolved_media_root if s.resolved_media_root.exists() else s.resolved_media_root.parent
    usage = shutil.disk_usage(target)
    used_pct = round((usage.used / usage.total) * 100.0, 2) if usage.total > 0 else 0.0
    warning = used_pct >= s.disk_warn_pct
    rejected = used_pct >= s.disk_reject_pct
    if rejected:
        log.error(
            "storage disk guard REJECTING uploads used_pct=%.2f threshold=%.2f",
            used_pct,
            s.disk_reject_pct,
            extra={"event": "storage.disk.reject"},
        )
    elif warning:
        log.warning(
            "storage disk guard WARNING used_pct=%.2f threshold=%.2f",
            used_pct,
            s.disk_warn_pct,
            extra={"event": "storage.disk.warn"},
        )
    return DiskStatus(used_pct=used_pct, warning=warning, rejected=rejected)


def enforce_disk_guard(settings: Settings | None = None) -> None:
    status = check_disk_guard(settings)
    if status.rejected:
        raise AppError(
            503,
            "storage_disk_full",
            "Storage is nearly full right now. New uploads are paused briefly.",
        )


def _clamp_ttl(expires_in: int | None, settings: Settings) -> int:
    ttl = expires_in if expires_in is not None else settings.signed_url_ttl_seconds
    return max(60, min(ttl, 900))  # hard 15-minute ceiling per AGENTS.md


class Boto3S3Storage:
    """S3-compatible client using endpoint from env (Garage localhost first, R2 later)."""

    def __init__(self, settings: Settings | None = None) -> None:
        self._settings = settings or get_settings()
        self._client: Any = None

    def _get_client(self) -> Any:
        if self._client is None:
            import boto3
            from botocore.config import Config

            s = self._settings
            if not s.s3_bucket:
                raise AppError(503, "storage_not_configured", "Object storage bucket is not configured.")
            kwargs: dict[str, Any] = {
                "region_name": s.s3_region,
                "config": Config(
                    signature_version="s3v4",
                    connect_timeout=5,
                    read_timeout=10,
                    retries={"max_attempts": 2},
                ),
            }
            if s.s3_endpoint_url:
                kwargs["endpoint_url"] = s.s3_endpoint_url
            if s.s3_access_key_id and s.s3_secret_access_key:
                kwargs["aws_access_key_id"] = s.s3_access_key_id
                kwargs["aws_secret_access_key"] = s.s3_secret_access_key
            self._client = boto3.client("s3", **kwargs)
        return self._client

    def create_multipart_upload(self, key: str, content_type: str) -> str:
        resp = self._get_client().create_multipart_upload(
            Bucket=self._settings.s3_bucket,
            Key=key,
            ContentType=content_type,
        )
        return str(resp["UploadId"])

    def presign_upload_part(self, key: str, upload_id: str, part_number: int, expires_in: int) -> str:
        ttl = _clamp_ttl(expires_in, self._settings)
        return str(
            self._get_client().generate_presigned_url(
                ClientMethod="upload_part",
                Params={
                    "Bucket": self._settings.s3_bucket,
                    "Key": key,
                    "UploadId": upload_id,
                    "PartNumber": part_number,
                },
                ExpiresIn=ttl,
            )
        )

    def complete_multipart_upload(self, key: str, upload_id: str, parts: list[CompletedPart]) -> None:
        ordered = sorted(parts, key=lambda p: p.part_number)
        self._get_client().complete_multipart_upload(
            Bucket=self._settings.s3_bucket,
            Key=key,
            UploadId=upload_id,
            MultipartUpload={
                "Parts": [{"PartNumber": p.part_number, "ETag": p.etag} for p in ordered],
            },
        )

    def presign_put_object(self, key: str, content_type: str, expires_in: int) -> str:
        ttl = _clamp_ttl(expires_in, self._settings)
        return str(
            self._get_client().generate_presigned_url(
                ClientMethod="put_object",
                Params={
                    "Bucket": self._settings.s3_bucket,
                    "Key": key,
                    "ContentType": content_type,
                },
                ExpiresIn=ttl,
            )
        )

    def presign_get_object(self, key: str, expires_in: int) -> str:
        ttl = _clamp_ttl(expires_in, self._settings)
        return str(
            self._get_client().generate_presigned_url(
                ClientMethod="get_object",
                Params={"Bucket": self._settings.s3_bucket, "Key": key},
                ExpiresIn=ttl,
            )
        )

    def head_object_bytes(self, key: str) -> int:
        resp = self._get_client().head_object(Bucket=self._settings.s3_bucket, Key=key)
        return int(resp["ContentLength"])


def build_storage_client(settings: Settings | None = None) -> StorageClient:
    return Boto3S3Storage(settings)
