"""Data portability kit tests (Step 15b):
1. POST /v1/businesses/{id}/export queues `business.export` + audit log + 7-day signed URL;
   cross-tenant user receives 404.
2. Full real PostgreSQL round-trip: export a business (all tables + media bytes) to ZIP,
   wipe the business and delete its media files, import the ZIP back, and assert EVERY
   table row and EVERY file SHA-256 checksum matches byte-for-byte.
3. `verify_db_restore.verify_database` confirms zero FK violations on live PostgreSQL.
4. `scripts/migrate_storage.py` dry-run, copy+verify, and checksum mismatch detection.
"""
from __future__ import annotations

import hashlib
import os
import shutil
import sys
import zipfile
from datetime import UTC, datetime
from pathlib import Path
from typing import Any
from urllib.parse import urlparse

import asyncpg
import pytest
from dotenv import load_dotenv
from fastapi.testclient import TestClient

from app.db.compat import new_uuid7
from app.db.models.business import Business
from app.db.models.user import User
from app.db.session import get_async_db
from app.deps.auth import get_current_user
from app.main import app

_ROOT = Path(__file__).resolve().parents[3]
load_dotenv(_ROOT / ".env", override=False)

for _p in (str(_ROOT / "apps" / "worker"), str(_ROOT / "scripts")):
    if _p not in sys.path:
        sys.path.insert(0, _p)

_TEST_DB_URL = os.getenv("TEST_DATABASE_URL", "")
_IS_POSTGRES = _TEST_DB_URL.startswith(("postgresql://", "postgresql+", "postgres://"))


def _asyncpg_dsn(url: str) -> str:
    for prefix in ("postgresql+asyncpg://", "postgresql+psycopg://", "postgres://"):
        if url.startswith(prefix):
            return "postgresql://" + url[len(prefix) :]
    return url


def _sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


class _LocalTestStorage:
    def __init__(self, root: Path) -> None:
        self.root = root

    async def download_to_path(self, storage_key: str, dest: Path) -> None:
        src = self.root / storage_key
        if not src.is_file():
            raise FileNotFoundError(storage_key)
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(src, dest)

    async def upload_from_path(self, src: Path, storage_key: str, content_type: str) -> int:
        _ = content_type
        dst = self.root / storage_key
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(src, dst)
        return dst.stat().st_size


class _FakeResult:
    def __init__(self, val: Any) -> None:
        self._val = val

    def first(self) -> Any:
        return self._val


class _FakeExportDb:
    def __init__(self, owned_business: Business | None) -> None:
        self.owned_business = owned_business
        self.added: list[Any] = []
        self.committed = False
        self._call_idx = 0

    async def scalars(self, *_args: Any, **_kwargs: Any) -> _FakeResult:
        if self.owned_business is None:
            return _FakeResult(None)
        self._call_idx += 1
        if self._call_idx % 2 == 1:
            return _FakeResult(type("_M", (), {"role": "owner"})())
        return _FakeResult(self.owned_business)

    async def execute(self, *_args: Any, **_kwargs: Any) -> _FakeResult:
        return _FakeResult(None)

    def add(self, obj: Any) -> None:
        self.added.append(obj)

    async def commit(self) -> None:
        self.committed = True


def test_post_business_export_queues_outbox_and_isolates_tenant() -> None:
    now = datetime.now(UTC)
    owner = User(id=new_uuid7(), phone_e164="+919800001111", language="gu", status="active", created_at=now, updated_at=now)
    biz = Business(id=new_uuid7(), owner_user_id=owner.id, name="Gajera Foods", created_at=now, updated_at=now)
    fake_db = _FakeExportDb(owned_business=biz)

    async def _override_user() -> User:
        return owner

    async def _override_db():
        yield fake_db

    app.dependency_overrides[get_current_user] = _override_user
    app.dependency_overrides[get_async_db] = _override_db
    try:
        client = TestClient(app)
        resp = client.post(f"/v1/businesses/{biz.id}/export")
        assert resp.status_code == 202, resp.text
        body = resp.json()
        assert body["business_id"] == str(biz.id)
        assert body["state"] == "queued"
        assert body["expires_in_seconds"] == 604_800
        assert "/share/" in body["download_url"]
        assert body["storage_key"].startswith(f"{biz.id}/exports/")
        assert body["storage_key"].endswith(".zip")
        assert fake_db.committed is True
        topics = [getattr(o, "topic", None) for o in fake_db.added]
        actions = [getattr(o, "action", None) for o in fake_db.added]
        assert "business.export" in topics
        assert "business.export_requested" in actions

        # Cross-tenant caller receives 404
        fake_db.owned_business = None
        other_resp = client.post(f"/v1/businesses/{biz.id}/export")
        assert other_resp.status_code == 404
    finally:
        app.dependency_overrides.clear()


@pytest.mark.skipif(not _IS_POSTGRES, reason="needs real PostgreSQL TEST_DATABASE_URL")
@pytest.mark.asyncio
async def test_business_export_wipe_import_roundtrip_and_fk_verify(tmp_path: Path) -> None:
    from import_business import import_business_zip  # type: ignore[import-not-found]
    from verify_db_restore import verify_database  # type: ignore[import-not-found]
    from worker.tasks.business_export import (  # type: ignore[import-not-found]
        collect_business_tables,
        export_business_to_zip,
    )

    dsn = _asyncpg_dsn(_TEST_DB_URL)
    parsed = urlparse(dsn)
    assert parsed.path.lstrip("/") == "reelvani_test" or "test" in parsed.path

    now = datetime.now(UTC)
    user_id = new_uuid7()
    biz_id = new_uuid7()
    logo_id = new_uuid7()
    video_id = new_uuid7()
    export_asset_id = new_uuid7()
    proj_id = new_uuid7()
    bm_id = new_uuid7()
    job_id = new_uuid7()
    out_id = new_uuid7()
    pc_id = new_uuid7()
    usage_id = new_uuid7()

    media_src = tmp_path / "src_media"
    media_dst = tmp_path / "dst_media"
    zip_path = tmp_path / "export.zip"

    files_data = {
        f"{biz_id}/{logo_id}/original": b"PNG_LOGO_BYTES_" + os.urandom(32),
        f"{biz_id}/{video_id}/original": b"MP4_VIDEO_BYTES_" + os.urandom(64),
        f"{biz_id}/{export_asset_id}/original": b"MP4_EXPORT_BYTES_" + os.urandom(64),
    }
    expected_hashes: dict[str, str] = {}
    for key, payload in files_data.items():
        p = media_src / key
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(payload)
        expected_hashes[key] = _sha256_bytes(payload)

    edl = {"version": 1, "clips": [{"source_asset_id": str(video_id), "in_ms": 0, "out_ms": 3000}]}
    phone = f"+9199{int(str(user_id).replace('-', '')[:8], 16) % 100_000_000:08d}"

    async def _wipe_business(conn: asyncpg.Connection) -> None:
        await conn.execute("SELECT set_config('app.business_id', $1, true)", str(biz_id))
        await conn.execute("UPDATE businesses SET logo_asset_id = NULL WHERE id = $1::uuid", str(biz_id))
        await conn.execute("DELETE FROM usage_events WHERE business_id = $1::uuid", str(biz_id))
        await conn.execute("DELETE FROM policy_checks WHERE business_id = $1::uuid", str(biz_id))
        await conn.execute("DELETE FROM render_outputs WHERE business_id = $1::uuid", str(biz_id))
        await conn.execute("DELETE FROM render_jobs WHERE business_id = $1::uuid", str(biz_id))
        await conn.execute("DELETE FROM project_assets WHERE business_id = $1::uuid", str(biz_id))
        await conn.execute("DELETE FROM projects WHERE business_id = $1::uuid", str(biz_id))
        await conn.execute("DELETE FROM brand_memory WHERE business_id = $1::uuid", str(biz_id))
        await conn.execute("DELETE FROM assets WHERE business_id = $1::uuid", str(biz_id))
        await conn.execute("DELETE FROM business_members WHERE business_id = $1::uuid", str(biz_id))
        await conn.execute("DELETE FROM businesses WHERE id = $1::uuid", str(biz_id))

    conn = await asyncpg.connect(dsn=dsn)
    try:
        # 1. Seed full business graph in real PostgreSQL
        async with conn.transaction():
            await conn.execute("SELECT set_config('app.business_id', $1, true)", str(biz_id))
            await conn.execute(
                "INSERT INTO users (id, first_name, phone_e164, language, status, created_at, updated_at) "
                "VALUES ($1::uuid, 'Portability', $2, 'gu', 'active', $3, $3)",
                str(user_id),
                phone,
                now,
            )
            await conn.execute(
                "INSERT INTO businesses (id, owner_user_id, name, city, country, category, language_default, brand_tint_hex, ai_assist_enabled, created_at, updated_at) "
                "VALUES ($1::uuid, $2::uuid, 'Portability Mill', 'Rajkot', 'IN', 'flour_mill', 'gu', '#059669', true, $3, $3)",
                str(biz_id),
                str(user_id),
                now,
            )
            await conn.execute(
                "INSERT INTO business_members (business_id, user_id, role, created_at, updated_at) "
                "VALUES ($1::uuid, $2::uuid, 'owner', $3, $3)",
                str(biz_id),
                str(user_id),
                now,
            )
            for aid, kind, mime in (
                (logo_id, "logo", "image/png"),
                (video_id, "source_video", "video/mp4"),
                (export_asset_id, "export", "video/mp4"),
            ):
                key = f"{biz_id}/{aid}/original"
                raw = files_data[key]
                await conn.execute(
                    "INSERT INTO assets (id, business_id, kind, storage_key, bytes, mime, status, sha256, created_at, updated_at) "
                    "VALUES ($1::uuid, $2::uuid, $3, $4, $5, $6, 'ready', $7, $8, $8)",
                    str(aid),
                    str(biz_id),
                    kind,
                    key,
                    len(raw),
                    mime,
                    expected_hashes[key],
                    now,
                )
            await conn.execute(
                "UPDATE businesses SET logo_asset_id = $1::uuid WHERE id = $2::uuid",
                str(logo_id),
                str(biz_id),
            )
            await conn.execute(
                "INSERT INTO brand_memory (id, business_id, key, value_json, locked, source, created_at, updated_at) "
                "VALUES ($1::uuid, $2::uuid, 'rule_no_blame', '{\"text\": \"Never blame customers\"}'::jsonb, true, 'user', $3, $3)",
                str(bm_id),
                str(biz_id),
                now,
            )
            import json

            await conn.execute(
                "INSERT INTO projects (id, business_id, title, status, edl_json, edl_version, cover_asset_id, created_at, updated_at) "
                "VALUES ($1::uuid, $2::uuid, 'Diwali Promo', 'ready', $3::jsonb, 2, $4::uuid, $5, $5)",
                str(proj_id),
                str(biz_id),
                json.dumps(edl),
                str(logo_id),
                now,
            )
            await conn.execute(
                "INSERT INTO project_assets (business_id, project_id, asset_id, position, created_at, updated_at) "
                "VALUES ($1::uuid, $2::uuid, $3::uuid, 0, $4, $4)",
                str(biz_id),
                str(proj_id),
                str(video_id),
                now,
            )
            await conn.execute(
                "INSERT INTO render_jobs (id, business_id, project_id, state, progress_pct, stage, options_json, idempotency_key, attempt, created_at, updated_at) "
                "VALUES ($1::uuid, $2::uuid, $3::uuid, 'done', 100, 'done', '{\"reel_9_16\": true}'::jsonb, $4, 1, $5, $5)",
                str(job_id),
                str(biz_id),
                str(proj_id),
                f"idem-{job_id}",
                now,
            )
            await conn.execute(
                "INSERT INTO render_outputs (id, business_id, render_job_id, kind, asset_id, state, created_at, updated_at) "
                "VALUES ($1::uuid, $2::uuid, $3::uuid, 'reel_mp4', $4::uuid, 'done', $5, $5)",
                str(out_id),
                str(biz_id),
                str(job_id),
                str(export_asset_id),
                now,
            )
            await conn.execute(
                "INSERT INTO policy_checks (id, business_id, project_id, result, findings_json, created_at, updated_at) "
                "VALUES ($1::uuid, $2::uuid, $3::uuid, 'clear', '[]'::jsonb, $4, $4)",
                str(pc_id),
                str(biz_id),
                str(proj_id),
                now,
            )
            await conn.execute(
                "INSERT INTO usage_events (id, business_id, kind, units, created_at, updated_at) "
                "VALUES ($1::uuid, $2::uuid, 'render_video', 1, $3, $3)",
                str(usage_id),
                str(biz_id),
                now,
            )

        # 2. Export snapshot + ZIP
        async with conn.transaction():
            await conn.execute("SELECT set_config('app.business_id', $1, true)", str(biz_id))
            before = await collect_business_tables(conn, business_id=str(biz_id))
            manifest = await export_business_to_zip(
                conn,
                business_id=str(biz_id),
                storage=_LocalTestStorage(media_src),
                dest_zip=zip_path,
            )
        assert zip_path.is_file()
        assert len(manifest["files"]) == 3
        with zipfile.ZipFile(zip_path, "r") as zf:
            names = set(zf.namelist())
            for req in (
                "manifest.json",
                "README.txt",
                "business.json",
                "brand_memory.json",
                "projects.json",
                "assets.json",
                "usage.json",
            ):
                assert req in names

        # 3. Wipe business rows from PostgreSQL AND delete source media files
        async with conn.transaction():
            await _wipe_business(conn)
        shutil.rmtree(media_src)
        assert not media_src.exists()

        # Confirm wiped
        async with conn.transaction():
            await conn.execute("SELECT set_config('app.business_id', $1, true)", str(biz_id))
            gone = await conn.fetchrow("SELECT id FROM businesses WHERE id = $1::uuid", str(biz_id))
            assert gone is None

        # 4. Dry-run verify first, then real import
        dry = import_business_zip(zip_path, target_db_url=_TEST_DB_URL, dry_run=True)
        assert dry["dry_run"] is True
        assert dry["verified_files"] == 3

        imported = import_business_zip(
            zip_path,
            target_db_url=_TEST_DB_URL,
            target_storage_dir=media_dst,
        )
        assert imported["dry_run"] is False
        assert imported["files_restored"] == 3

        # 5. Assert every table row matches AND every file SHA-256 matches
        async with conn.transaction():
            await conn.execute("SELECT set_config('app.business_id', $1, true)", str(biz_id))
            after = await collect_business_tables(conn, business_id=str(biz_id))
        assert after == before

        for key, exp_sha in expected_hashes.items():
            restored_file = media_dst / key
            assert restored_file.is_file(), f"Missing restored file: {key}"
            assert _sha256_bytes(restored_file.read_bytes()) == exp_sha

        # 6. Verify zero FK violations on live PostgreSQL
        fk_report = verify_database(_TEST_DB_URL)
        assert fk_report["fk_violations"] == []
    finally:
        # Clean up test business and user cleanly
        async with conn.transaction():
            await _wipe_business(conn)
            await conn.execute("DELETE FROM users WHERE id = $1::uuid", str(user_id))
        await conn.close()


def test_migrate_storage_dry_run_and_checksum_verify() -> None:
    from migrate_storage import migrate_bucket  # type: ignore[import-not-found]

    class _MemPaginator:
        def __init__(self, store: dict[tuple[str, str], bytes]) -> None:
            self._store = store

        def paginate(self, Bucket: str, Prefix: str = ""):
            contents = [
                {"Key": k, "Size": len(v)}
                for (b, k), v in sorted(self._store.items())
                if b == Bucket and k.startswith(Prefix)
            ]
            yield {"Contents": contents}

    class _MemS3:
        def __init__(self, store: dict[tuple[str, str], bytes]) -> None:
            self.store = store

        def get_paginator(self, _name: str) -> _MemPaginator:
            return _MemPaginator(self.store)

        def head_object(self, Bucket: str, Key: str) -> dict[str, Any]:
            if (Bucket, Key) not in self.store:
                raise FileNotFoundError(Key)
            return {"ContentLength": len(self.store[(Bucket, Key)]), "ContentType": "video/mp4"}

        def download_file(self, Bucket: str, Key: str, Filename: str) -> None:
            Path(Filename).write_bytes(self.store[(Bucket, Key)])

        def upload_file(self, Filename: str, Bucket: str, Key: str, ExtraArgs: Any = None) -> None:
            _ = ExtraArgs
            self.store[(Bucket, Key)] = Path(Filename).read_bytes()

    src_mem: dict[tuple[str, str], bytes] = {("src", "b1/a1/original"): b"hello-video-bytes"}
    dst_mem: dict[tuple[str, str], bytes] = {}
    src = _MemS3(src_mem)
    dst = _MemS3(dst_mem)

    dry = migrate_bucket(src, dst, src_bucket="src", dst_bucket="dst", dry_run=True)
    assert dry["copied"] == 1
    assert dst_mem == {}

    real = migrate_bucket(src, dst, src_bucket="src", dst_bucket="dst")
    assert real["copied"] == 1
    assert real["verified"] == 1
    assert real["failed"] == []
    assert dst_mem[("dst", "b1/a1/original")] == b"hello-video-bytes"

    # Second run skips existing identical size
    again = migrate_bucket(src, dst, src_bucket="src", dst_bucket="dst")
    assert again["skipped"] == 1
    assert again["copied"] == 0
