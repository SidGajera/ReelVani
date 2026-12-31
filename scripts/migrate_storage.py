#!/usr/bin/env python3
"""Migrate objects from one S3-compatible bucket/provider to another with SHA-256 verification.

Example (Garage -> Cloudflare R2):
  SRC_S3_ENDPOINT_URL=... SRC_AWS_ACCESS_KEY_ID=... SRC_AWS_SECRET_ACCESS_KEY=... \
  DST_S3_ENDPOINT_URL=... DST_AWS_ACCESS_KEY_ID=... DST_AWS_SECRET_ACCESS_KEY=... \
  python scripts/migrate_storage.py --src-bucket reelvani-prod --dst-bucket reelvani-r2 --dry-run

Never prints secret keys. Exits non-zero on any checksum mismatch or transfer failure.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import tempfile
from pathlib import Path
from typing import Any


def _sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def _make_s3_client(prefix: str, endpoint_override: str, region_override: str) -> Any:
    import boto3

    endpoint = endpoint_override or os.environ.get(f"{prefix}_S3_ENDPOINT_URL", "") or None
    region = region_override or os.environ.get(f"{prefix}_S3_REGION", "") or None
    access_key = os.environ.get(f"{prefix}_AWS_ACCESS_KEY_ID") or os.environ.get("AWS_ACCESS_KEY_ID")
    secret_key = os.environ.get(f"{prefix}_AWS_SECRET_ACCESS_KEY") or os.environ.get("AWS_SECRET_ACCESS_KEY")
    kwargs: dict[str, Any] = {}
    if endpoint:
        kwargs["endpoint_url"] = endpoint
    if region:
        kwargs["region_name"] = region
    if access_key and secret_key:
        kwargs["aws_access_key_id"] = access_key
        kwargs["aws_secret_access_key"] = secret_key
    return boto3.client("s3", **kwargs)


def migrate_bucket(
    src_client: Any,
    dst_client: Any,
    *,
    src_bucket: str,
    dst_bucket: str,
    prefix: str = "",
    dry_run: bool = False,
    skip_existing: bool = True,
) -> dict[str, Any]:
    """Copy all objects matching prefix and verify SHA-256 checksums."""
    copied = 0
    skipped = 0
    verified = 0
    failed: list[str] = []

    paginator = src_client.get_paginator("list_objects_v2")
    pages = paginator.paginate(Bucket=src_bucket, Prefix=prefix)

    with tempfile.TemporaryDirectory(prefix="reelvani-migrate-s3-") as tmp_dir:
        tmp_path = Path(tmp_dir)
        for page in pages:
            for obj in page.get("Contents", []):
                key = str(obj["Key"])
                size = int(obj.get("Size", 0))
                if dry_run:
                    print(f"[dry-run] would copy s3://{src_bucket}/{key} -> s3://{dst_bucket}/{key} ({size} bytes)")
                    copied += 1
                    continue

                if skip_existing:
                    exists_same = False
                    try:
                        head = dst_client.head_object(Bucket=dst_bucket, Key=key)
                        exists_same = int(head.get("ContentLength", -1)) == size
                    except Exception:  # noqa: BLE001
                        exists_same = False
                    if exists_same:
                        skipped += 1
                        continue

                src_file = tmp_path / "src_obj"
                dst_check = tmp_path / "dst_obj"
                try:
                    head_src = src_client.head_object(Bucket=src_bucket, Key=key)
                    content_type = str(head_src.get("ContentType") or "application/octet-stream")
                    src_client.download_file(src_bucket, key, str(src_file))
                    src_sha = _sha256_file(src_file)

                    dst_client.upload_file(
                        str(src_file),
                        dst_bucket,
                        key,
                        ExtraArgs={"ContentType": content_type, "Metadata": {"sha256": src_sha}},
                    )
                    dst_client.download_file(dst_bucket, key, str(dst_check))
                    dst_sha = _sha256_file(dst_check)
                    if src_sha != dst_sha:
                        failed.append(f"{key}: sha256 mismatch src={src_sha} dst={dst_sha}")
                    else:
                        copied += 1
                        verified += 1
                except Exception as exc:  # noqa: BLE001
                    failed.append(f"{key}: {type(exc).__name__}: {exc}")
                finally:
                    src_file.unlink(missing_ok=True)
                    dst_check.unlink(missing_ok=True)

    return {
        "dry_run": dry_run,
        "src_bucket": src_bucket,
        "dst_bucket": dst_bucket,
        "prefix": prefix,
        "copied": copied,
        "skipped": skipped,
        "verified": verified,
        "failed": failed,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Copy S3-compatible bucket with SHA-256 verification")
    parser.add_argument("--src-bucket", required=True)
    parser.add_argument("--dst-bucket", required=True)
    parser.add_argument("--src-endpoint-url", default="")
    parser.add_argument("--dst-endpoint-url", default="")
    parser.add_argument("--src-region", default="")
    parser.add_argument("--dst-region", default="")
    parser.add_argument("--prefix", default="")
    parser.add_argument("--no-skip-existing", action="store_true")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args(argv)

    src_client = _make_s3_client("SRC", args.src_endpoint_url, args.src_region)
    dst_client = _make_s3_client("DST", args.dst_endpoint_url, args.dst_region)
    report = migrate_bucket(
        src_client,
        dst_client,
        src_bucket=args.src_bucket,
        dst_bucket=args.dst_bucket,
        prefix=args.prefix,
        dry_run=args.dry_run,
        skip_existing=not args.no_skip_existing,
    )
    print(json.dumps(report, indent=2))
    return 1 if report["failed"] else 0


if __name__ == "__main__":
    raise SystemExit(main())
