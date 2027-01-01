"""Storage adapters for render worker (local scratch-compatible FS and S3/Garage/R2)."""
from __future__ import annotations

import asyncio
import os
import shutil
from pathlib import Path
from typing import Any

from worker.env import load_worker_env, resolved_media_root


class LocalRenderStorage:
    """Local object storage adapter matching API STORAGE_DRIVER=local."""

    def __init__(self, root: Path | None = None) -> None:
        self.root = (root or resolved_media_root()).resolve()

    def _safe_path(self, storage_key: str) -> Path:
        clean = storage_key.lstrip("/").replace("\\", "/")
        candidate = (self.root / clean).resolve()
        if not candidate.is_relative_to(self.root):
            raise ValueError(f"Unsafe storage key escaping root: {storage_key}")
        return candidate

    async def download_to_path(self, storage_key: str, dest: Path) -> None:
        src = self._safe_path(storage_key)
        if not src.exists():
            raise FileNotFoundError(f"Source object missing in local storage: {storage_key}")
        dest.parent.mkdir(parents=True, exist_ok=True)
        await asyncio.to_thread(shutil.copy2, src, dest)

    async def upload_from_path(self, src: Path, storage_key: str, content_type: str) -> int:
        _ = content_type
        dest = self._safe_path(storage_key)
        dest.parent.mkdir(parents=True, exist_ok=True)
        await asyncio.to_thread(shutil.copy2, src, dest)
        return dest.stat().st_size

    async def delete_object(self, storage_key: str) -> None:
        target = self._safe_path(storage_key)
        if target.exists():
            await asyncio.to_thread(target.unlink)


class S3RenderStorage:
    """S3-compatible object storage adapter (Garage on VPS, Cloudflare R2 later)."""

    def __init__(
        self,
        *,
        bucket: str,
        endpoint_url: str,
        region: str,
        access_key_id: str,
        secret_access_key: str,
    ) -> None:
        import boto3

        self.bucket = bucket
        self._client: Any = boto3.client(
            "s3",
            endpoint_url=endpoint_url or None,
            region_name=region or "auto",
            aws_access_key_id=access_key_id,
            aws_secret_access_key=secret_access_key,
        )

    async def download_to_path(self, storage_key: str, dest: Path) -> None:
        dest.parent.mkdir(parents=True, exist_ok=True)
        await asyncio.to_thread(self._client.download_file, self.bucket, storage_key, str(dest))

    async def upload_from_path(self, src: Path, storage_key: str, content_type: str) -> int:
        await asyncio.to_thread(
            self._client.upload_file,
            str(src),
            self.bucket,
            storage_key,
            ExtraArgs={"ContentType": content_type},
        )
        return src.stat().st_size

    async def delete_object(self, storage_key: str) -> None:
        await asyncio.to_thread(
            self._client.delete_object,
            Bucket=self.bucket,
            Key=storage_key,
        )


def build_storage_from_env() -> LocalRenderStorage | S3RenderStorage:
    load_worker_env()
    driver = os.environ.get("STORAGE_DRIVER", "local").strip().lower()
    if driver == "s3":
        bucket = os.environ.get("S3_BUCKET", "")
        if not bucket:
            raise ValueError("S3_BUCKET is required when STORAGE_DRIVER=s3")
        return S3RenderStorage(
            bucket=bucket,
            endpoint_url=os.environ.get("S3_ENDPOINT_URL", ""),
            region=os.environ.get("S3_REGION", "garage"),
            access_key_id=os.environ.get("S3_ACCESS_KEY_ID", os.environ.get("AWS_ACCESS_KEY_ID", "")),
            secret_access_key=os.environ.get(
                "S3_SECRET_ACCESS_KEY", os.environ.get("AWS_SECRET_ACCESS_KEY", "")
            ),
        )
    return LocalRenderStorage()
