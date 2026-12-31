#!/usr/bin/env python3
"""Import a per-business portable ZIP archive into PostgreSQL and object storage.

Used for staging copies, customer migrations, and round-trip backup verification.
Validates ZIP paths against path traversal and verifies SHA-256 checksums for every
media file BEFORE writing to PostgreSQL or storage.

Usage:
  python scripts/import_business.py --zip path/to/export.zip \
    --target-db-url postgresql://reelvani_owner:pw@127.0.0.1:5432/reelvani \
    [--target-storage-dir ./media-storage] \
    [--target-s3-bucket reelvani-prod --target-s3-endpoint-url http://127.0.0.1:3900] \
    [--owner-user-id <uuid>] [--dry-run]
"""
from __future__ import annotations

import argparse
import hashlib
import json
import tempfile
import zipfile
from pathlib import Path, PurePosixPath
from typing import Any


def _clean_psycopg_url(url: str) -> str:
    for prefix in ("postgresql+psycopg://", "postgresql+asyncpg://", "postgres://"):
        if url.startswith(prefix):
            return "postgresql://" + url[len(prefix) :]
    return url


def _safe_zip_member(name: str) -> PurePosixPath:
    p = PurePosixPath(name)
    if p.is_absolute() or ".." in p.parts:
        raise ValueError(f"Unsafe ZIP member path rejected: {name}")
    return p


def _sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def _json_param(value: Any) -> str:
    return json.dumps(value if value is not None else {}, ensure_ascii=False)


def _read_json(zf: zipfile.ZipFile, name: str, default: Any) -> Any:
    if name not in zf.namelist():
        return default
    return json.loads(zf.read(name).decode("utf-8"))


def import_business_zip(
    zip_path: Path,
    *,
    target_db_url: str,
    target_storage_dir: Path | None = None,
    target_s3_bucket: str = "",
    target_s3_endpoint_url: str = "",
    target_s3_region: str = "garage",
    owner_user_id: str | None = None,
    dry_run: bool = False,
) -> dict[str, Any]:
    """Validate and import a business export ZIP. Returns a summary report."""
    import psycopg

    if not zip_path.is_file():
        raise FileNotFoundError(f"ZIP file not found: {zip_path}")

    with zipfile.ZipFile(zip_path, "r") as zf:
        for member in zf.namelist():
            _safe_zip_member(member)

        manifest = _read_json(zf, "manifest.json", None)
        if not isinstance(manifest, dict):
            raise TypeError("ZIP is missing valid manifest.json")

        business = _read_json(zf, "business.json", None)
        if not isinstance(business, dict):
            raise TypeError("ZIP is missing valid business.json")

        business_id = str(business["id"])
        members: list[dict[str, Any]] = _read_json(zf, "business_members.json", [])
        brand_memory: list[dict[str, Any]] = _read_json(zf, "brand_memory.json", [])
        assets: list[dict[str, Any]] = _read_json(zf, "assets.json", [])
        projects: list[dict[str, Any]] = _read_json(zf, "projects.json", [])
        project_assets: list[dict[str, Any]] = _read_json(zf, "project_assets.json", [])
        render_jobs: list[dict[str, Any]] = _read_json(zf, "render_jobs.json", [])
        render_outputs: list[dict[str, Any]] = _read_json(zf, "render_outputs.json", [])
        policy_checks: list[dict[str, Any]] = _read_json(zf, "policy_checks.json", [])
        usage_events: list[dict[str, Any]] = _read_json(zf, "usage.json", [])
        files_manifest: dict[str, dict[str, Any]] = manifest.get("files", {})

        # Verify every listed file checksum before modifying DB or storage.
        verified_files: dict[str, str] = {}
        with tempfile.TemporaryDirectory(prefix="reelvani-import-") as tmp_dir:
            tmp_path = Path(tmp_dir)
            for arc_name, meta in files_manifest.items():
                _safe_zip_member(arc_name)
                if arc_name not in zf.namelist():
                    raise ValueError(f"ZIP missing file listed in manifest: {arc_name}")
                local_file = tmp_path / Path(arc_name).name
                with zf.open(arc_name) as src, local_file.open("wb") as dst:
                    while True:
                        chunk = src.read(1024 * 1024)
                        if not chunk:
                            break
                        dst.write(chunk)
                actual_sha = _sha256_file(local_file)
                expected_sha = str(meta.get("sha256") or "")
                if expected_sha and actual_sha != expected_sha:
                    raise ValueError(
                        f"Checksum mismatch for {arc_name}: expected={expected_sha} actual={actual_sha}"
                    )
                verified_files[arc_name] = actual_sha
                local_file.unlink(missing_ok=True)

            if dry_run:
                return {
                    "dry_run": True,
                    "business_id": business_id,
                    "row_counts": manifest.get("row_counts", {}),
                    "verified_files": len(verified_files),
                }

            # 1. Restore media files to target storage (local dir or S3).
            s3_client: Any = None
            if target_s3_bucket:
                import boto3

                s3_client = boto3.client(
                    "s3",
                    endpoint_url=target_s3_endpoint_url or None,
                    region_name=target_s3_region or None,
                )

            files_restored = 0
            for arc_name, meta in files_manifest.items():
                storage_key = str(meta["storage_key"])
                if target_storage_dir is not None:
                    dest = (target_storage_dir / storage_key).resolve()
                    if not str(dest).startswith(str(target_storage_dir.resolve())):
                        raise ValueError(f"Unsafe storage_key rejected: {storage_key}")
                    dest.parent.mkdir(parents=True, exist_ok=True)
                    with zf.open(arc_name) as src, dest.open("wb") as dst:
                        while True:
                            chunk = src.read(1024 * 1024)
                            if not chunk:
                                break
                            dst.write(chunk)
                    if _sha256_file(dest) != verified_files[arc_name]:
                        raise RuntimeError(f"Post-write checksum mismatch for {storage_key}")
                    files_restored += 1
                elif s3_client is not None:
                    tmp_up = tmp_path / f"up_{Path(arc_name).name}"
                    with zf.open(arc_name) as src, tmp_up.open("wb") as dst:
                        while True:
                            chunk = src.read(1024 * 1024)
                            if not chunk:
                                break
                            dst.write(chunk)
                    s3_client.upload_file(str(tmp_up), target_s3_bucket, storage_key)
                    tmp_up.unlink(missing_ok=True)
                    files_restored += 1

    # 2. Restore PostgreSQL rows in strict FK order inside one transaction.
    dsn = _clean_psycopg_url(target_db_url)
    effective_owner = owner_user_id or str(business["owner_user_id"])
    logo_asset_id = business.get("logo_asset_id")

    with psycopg.connect(dsn) as conn, conn.transaction(), conn.cursor() as cur:
                cur.execute("SELECT set_config('app.business_id', %s, true)", (business_id,))

                cur.execute(
                    """
                    INSERT INTO businesses (
                        id, owner_user_id, name, address_line1, address_line2, city, state,
                        pincode, country, phone_e164, description, category, language_default,
                        logo_asset_id, brand_tint_hex, ai_assist_enabled, created_at, updated_at, deleted_at
                    ) VALUES (
                        %s, %s, %s, %s, %s, %s, %s,
                        %s, %s, %s, %s, %s, %s,
                        NULL, %s, %s, %s, %s, %s
                    )
                    """,
                    (
                        business_id,
                        effective_owner,
                        business["name"],
                        business.get("address_line1"),
                        business.get("address_line2"),
                        business.get("city"),
                        business.get("state"),
                        business.get("pincode"),
                        business.get("country", "IN"),
                        business.get("phone_e164"),
                        business.get("description"),
                        business.get("category"),
                        business.get("language_default", "gu"),
                        business.get("brand_tint_hex"),
                        bool(business.get("ai_assist_enabled", True)),
                        business["created_at"],
                        business["updated_at"],
                        business.get("deleted_at"),
                    ),
                )

                for m in members:
                    uid = effective_owner if (owner_user_id and m.get("role") == "owner") else m["user_id"]
                    cur.execute(
                        """
                        INSERT INTO business_members (business_id, user_id, role, created_at, updated_at)
                        VALUES (%s, %s, %s, %s, %s)
                        """,
                        (business_id, uid, m["role"], m["created_at"], m["updated_at"]),
                    )

                for a in assets:
                    cur.execute(
                        """
                        INSERT INTO assets (
                            id, business_id, kind, storage_key, bytes, mime, duration_ms,
                            width, height, status, sha256, created_at, updated_at, deleted_at
                        ) VALUES (
                            %s, %s, %s, %s, %s, %s, %s,
                            %s, %s, %s, %s, %s, %s, %s
                        )
                        """,
                        (
                            a["id"],
                            business_id,
                            a["kind"],
                            a["storage_key"],
                            a["bytes"],
                            a["mime"],
                            a.get("duration_ms"),
                            a.get("width"),
                            a.get("height"),
                            a["status"],
                            a.get("sha256"),
                            a["created_at"],
                            a["updated_at"],
                            a.get("deleted_at"),
                        ),
                    )

                if logo_asset_id:
                    cur.execute(
                        "UPDATE businesses SET logo_asset_id = %s WHERE id = %s",
                        (logo_asset_id, business_id),
                    )

                for bm in brand_memory:
                    cur.execute(
                        """
                        INSERT INTO brand_memory (
                            id, business_id, key, value_json, locked, source, created_at, updated_at
                        ) VALUES (%s, %s, %s, %s::jsonb, %s, %s, %s, %s)
                        """,
                        (
                            bm["id"],
                            business_id,
                            bm["key"],
                            _json_param(bm.get("value_json")),
                            bool(bm.get("locked", False)),
                            bm.get("source", "user"),
                            bm["created_at"],
                            bm["updated_at"],
                        ),
                    )

                for p in projects:
                    cur.execute(
                        """
                        INSERT INTO projects (
                            id, business_id, title, status, edl_json, edl_version,
                            cover_asset_id, created_at, updated_at, deleted_at
                        ) VALUES (%s, %s, %s, %s, %s::jsonb, %s, %s, %s, %s, %s)
                        """,
                        (
                            p["id"],
                            business_id,
                            p["title"],
                            p["status"],
                            _json_param(p.get("edl_json")),
                            int(p.get("edl_version", 1)),
                            p.get("cover_asset_id"),
                            p["created_at"],
                            p["updated_at"],
                            p.get("deleted_at"),
                        ),
                    )

                for pa in project_assets:
                    cur.execute(
                        """
                        INSERT INTO project_assets (
                            business_id, project_id, asset_id, position, created_at, updated_at
                        ) VALUES (%s, %s, %s, %s, %s, %s)
                        """,
                        (
                            business_id,
                            pa["project_id"],
                            pa["asset_id"],
                            int(pa.get("position", 0)),
                            pa["created_at"],
                            pa["updated_at"],
                        ),
                    )

                for rj in render_jobs:
                    cur.execute(
                        """
                        INSERT INTO render_jobs (
                            id, business_id, project_id, state, progress_pct, stage, options_json,
                            idempotency_key, attempt, error_code, started_at, finished_at,
                            created_at, updated_at
                        ) VALUES (%s, %s, %s, %s, %s, %s, %s::jsonb, %s, %s, %s, %s, %s, %s, %s)
                        """,
                        (
                            rj["id"],
                            business_id,
                            rj["project_id"],
                            rj["state"],
                            int(rj.get("progress_pct", 0)),
                            rj.get("stage", "queued"),
                            _json_param(rj.get("options_json")),
                            rj["idempotency_key"],
                            int(rj.get("attempt", 0)),
                            rj.get("error_code"),
                            rj.get("started_at"),
                            rj.get("finished_at"),
                            rj["created_at"],
                            rj["updated_at"],
                        ),
                    )

                for ro in render_outputs:
                    cur.execute(
                        """
                        INSERT INTO render_outputs (
                            id, business_id, render_job_id, kind, asset_id, state,
                            error_code, created_at, updated_at
                        ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
                        """,
                        (
                            ro["id"],
                            business_id,
                            ro["render_job_id"],
                            ro["kind"],
                            ro.get("asset_id"),
                            ro["state"],
                            ro.get("error_code"),
                            ro["created_at"],
                            ro["updated_at"],
                        ),
                    )

                for pc in policy_checks:
                    cur.execute(
                        """
                        INSERT INTO policy_checks (
                            id, business_id, project_id, result, findings_json, created_at, updated_at
                        ) VALUES (%s, %s, %s, %s, %s::jsonb, %s, %s)
                        """,
                        (
                            pc["id"],
                            business_id,
                            pc["project_id"],
                            pc["result"],
                            _json_param(pc.get("findings_json")),
                            pc["created_at"],
                            pc["updated_at"],
                        ),
                    )

                for u in usage_events:
                    cur.execute(
                        """
                        INSERT INTO usage_events (id, business_id, kind, units, created_at, updated_at)
                        VALUES (%s, %s, %s, %s, %s, %s)
                        """,
                        (
                            u["id"],
                            business_id,
                            u["kind"],
                            int(u["units"]),
                            u["created_at"],
                            u["updated_at"],
                        ),
                    )

    return {
        "dry_run": False,
        "business_id": business_id,
        "files_restored": files_restored,
        "row_counts": {
            "businesses": 1,
            "business_members": len(members),
            "brand_memory": len(brand_memory),
            "assets": len(assets),
            "projects": len(projects),
            "project_assets": len(project_assets),
            "render_jobs": len(render_jobs),
            "render_outputs": len(render_outputs),
            "policy_checks": len(policy_checks),
            "usage_events": len(usage_events),
        },
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Import a ReelVani business export ZIP")
    parser.add_argument("--zip", required=True, help="Path to business export ZIP")
    parser.add_argument("--target-db-url", required=True, help="Target PostgreSQL URL")
    parser.add_argument("--target-storage-dir", default="", help="Local media storage dir")
    parser.add_argument("--target-s3-bucket", default="", help="Target S3 bucket name")
    parser.add_argument("--target-s3-endpoint-url", default="", help="Target S3 endpoint URL")
    parser.add_argument("--target-s3-region", default="garage", help="Target S3 region")
    parser.add_argument("--owner-user-id", default="", help="Optional owner user UUID override")
    parser.add_argument("--dry-run", action="store_true", help="Verify ZIP checksums without writing")
    args = parser.parse_args(argv)

    result = import_business_zip(
        Path(args.zip),
        target_db_url=args.target_db_url,
        target_storage_dir=Path(args.target_storage_dir) if args.target_storage_dir else None,
        target_s3_bucket=args.target_s3_bucket,
        target_s3_endpoint_url=args.target_s3_endpoint_url,
        target_s3_region=args.target_s3_region,
        owner_user_id=args.owner_user_id or None,
        dry_run=args.dry_run,
    )
    print(json.dumps(result, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
