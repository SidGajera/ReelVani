"""Real PostgreSQL 16+ tenant isolation & RLS test suite (AGENTS.md rule t4).

Runs against TEST_DATABASE_URL (real PostgreSQL 16+). Proves:
1. Every table with business_id has ENABLE + FORCE ROW LEVEL SECURITY and at least one policy.
2. With app.business_id = A, raw SELECT on every tenant table returns zero rows of business B.
3. With app.business_id unset or empty (''), raw SELECT returns zero rows at all.
4. INSERT with business B's id while A is set fails (WITH CHECK).
5. UPDATE and DELETE targeting business B's rows while A is set affect 0 rows.
6. reelvani_app and reelvani_worker have rolbypassrls = false, rolsuper = false, no DDL rights.
7. Two sequential transactions on the SAME pooled connection never leak tenant context.
8. Hot queries on assets/projects/render_jobs have usable indexes (via EXPLAIN helper).
"""
import os
from pathlib import Path

import pytest
from dotenv import load_dotenv
from sqlalchemy import create_engine, text
from sqlalchemy.exc import ProgrammingError

from app.core.config import Settings
from app.db.compat import new_uuid7
from tests.explain_helper import assert_no_seq_scan

_ROOT = Path(__file__).resolve().parents[3]
load_dotenv(_ROOT / ".env", override=False)

_TEST_DB_URL = os.getenv("TEST_DATABASE_URL", "")
_MIGRATION_DB_URL = os.getenv("MIGRATION_DATABASE_URL", "")
_IS_POSTGRES = _TEST_DB_URL.startswith(("postgresql://", "postgresql+", "postgres://"))
pytestmark = pytest.mark.skipif(
    not _IS_POSTGRES,
    reason="needs real PostgreSQL 16+ TEST_DATABASE_URL",
)

_RLS_TABLES_WITH_BUSINESS_ID = (
    "business_members",
    "brand_memory",
    "assets",
    "projects",
    "project_assets",
    "render_jobs",
    "render_outputs",
    "policy_checks",
    "subscriptions",
    "usage_events",
    "ai_usage",
    "audit_log",
    "outbox_events",
)


def _sync_url(raw: str) -> str:
    return Settings(app_env="test", database_url=raw).sync_database_url


def test_every_business_id_table_has_forced_rls_and_policy() -> None:
    engine = create_engine(_sync_url(_TEST_DB_URL), pool_pre_ping=True)
    try:
        with engine.connect() as conn:
            tables = conn.execute(
                text(
                    """
                    SELECT DISTINCT table_name
                    FROM information_schema.columns
                    WHERE table_schema = 'public' AND column_name = 'business_id'
                    ORDER BY table_name
                    """
                )
            ).scalars().all()
            assert tables, "No tables with business_id found; run alembic upgrade head first."
            for tbl in tables:
                row = conn.execute(
                    text(
                        """
                        SELECT c.relrowsecurity, c.relforcerowsecurity,
                               (SELECT count(*) FROM pg_policies p WHERE p.schemaname = 'public' AND p.tablename = c.relname) AS pol_count
                        FROM pg_class c
                        JOIN pg_namespace n ON n.oid = c.relnamespace
                        WHERE n.nspname = 'public' AND c.relname = :tbl
                        """
                    ),
                    {"tbl": tbl},
                ).one()
                assert row.relrowsecurity is True, f"RLS not enabled on {tbl}"
                assert row.relforcerowsecurity is True, f"FORCE RLS not enabled on {tbl}"
                assert row.pol_count >= 1, f"No RLS policy found on {tbl}"
    finally:
        engine.dispose()


def test_roles_cannot_bypass_rls_or_run_ddl() -> None:
    engine = create_engine(_sync_url(_TEST_DB_URL), pool_pre_ping=True)
    try:
        with engine.connect() as conn:
            rows = conn.execute(
                text(
                    """
                    SELECT rolname, rolsuper, rolbypassrls
                    FROM pg_roles
                    WHERE rolname IN ('reelvani_app', 'reelvani_worker')
                    ORDER BY rolname
                    """
                )
            ).all()
            for r in rows:
                assert r.rolsuper is False, f"{r.rolname} must not be superuser"
                assert r.rolbypassrls is False, f"{r.rolname} must not bypass RLS"

            if conn.execute(text("SELECT current_user")).scalar_one() in ("reelvani_app", "reelvani_worker"):
                with pytest.raises(ProgrammingError):
                    conn.execute(text("CREATE TABLE __rls_ddl_should_fail (id int)"))
    finally:
        engine.dispose()


def test_rls_isolation_select_update_delete_insert_and_pool_reuse() -> None:
    app_engine = create_engine(_sync_url(_TEST_DB_URL), pool_size=1, max_overflow=0, pool_pre_ping=True)
    admin_engine = create_engine(_sync_url(_MIGRATION_DB_URL or _TEST_DB_URL), pool_pre_ping=True)

    user_a = new_uuid7()
    user_b = new_uuid7()
    biz_a = new_uuid7()
    biz_b = new_uuid7()
    proj_a = new_uuid7()
    proj_b = new_uuid7()
    asset_a = new_uuid7()
    asset_b = new_uuid7()

    try:
        with admin_engine.begin() as conn:
            conn.execute(
                text("INSERT INTO users (id, phone_e164) VALUES (:ua, :pa), (:ub, :pb)"),
                {"ua": user_a, "pa": f"+9100{str(user_a)[-8:]}", "ub": user_b, "pb": f"+9101{str(user_b)[-8:]}"},
            )
            conn.execute(text("SELECT set_config('app.business_id', :b, true)"), {"b": str(biz_a)})
            conn.execute(
                text("INSERT INTO businesses (id, owner_user_id, name) VALUES (:b, :u, 'Biz A')"),
                {"b": biz_a, "u": user_a},
            )
            conn.execute(
                text("INSERT INTO assets (id, business_id, kind, storage_key, bytes, mime, status) VALUES (:id, :b, 'source_video', :k, 100, 'video/mp4', 'ready')"),
                {"id": asset_a, "b": biz_a, "k": f"tenants/{biz_a}/{asset_a}.mp4"},
            )
            conn.execute(
                text("INSERT INTO projects (id, business_id, title) VALUES (:p, :b, 'Proj A')"),
                {"p": proj_a, "b": biz_a},
            )

        with admin_engine.begin() as conn:
            conn.execute(text("SELECT set_config('app.business_id', :b, true)"), {"b": str(biz_b)})
            conn.execute(
                text("INSERT INTO businesses (id, owner_user_id, name) VALUES (:b, :u, 'Biz B')"),
                {"b": biz_b, "u": user_b},
            )
            conn.execute(
                text("INSERT INTO assets (id, business_id, kind, storage_key, bytes, mime, status) VALUES (:id, :b, 'source_video', :k, 200, 'video/mp4', 'ready')"),
                {"id": asset_b, "b": biz_b, "k": f"tenants/{biz_b}/{asset_b}.mp4"},
            )
            conn.execute(
                text("INSERT INTO projects (id, business_id, title) VALUES (:p, :b, 'Proj B')"),
                {"p": proj_b, "b": biz_b},
            )

        # Unset app.business_id -> 0 rows on every tenant table
        with app_engine.begin() as conn:
            for tbl in _RLS_TABLES_WITH_BUSINESS_ID:
                count = conn.execute(text(f"SELECT count(*) FROM {tbl}")).scalar_one()
                assert count == 0, f"Unset app.business_id leaked rows in {tbl}"

        # Empty string app.business_id -> 0 rows
        with app_engine.begin() as conn:
            conn.execute(text("SELECT set_config('app.business_id', '', true)"))
            assert conn.execute(text("SELECT count(*) FROM projects")).scalar_one() == 0

        # Request 1 as business A on single pooled connection
        with app_engine.begin() as conn:
            conn.execute(text("SELECT set_config('app.business_id', :b, true)"), {"b": str(biz_a)})
            for tbl in _RLS_TABLES_WITH_BUSINESS_ID:
                b_rows = conn.execute(
                    text(f"SELECT count(*) FROM {tbl} WHERE business_id = :b"),
                    {"b": biz_b},
                ).scalar_one()
                assert b_rows == 0, f"Business A saw business B rows in {tbl}"

            assert conn.execute(text("UPDATE projects SET title = 'Hacked' WHERE id = :p"), {"p": proj_b}).rowcount == 0
            assert conn.execute(text("DELETE FROM projects WHERE id = :p"), {"p": proj_b}).rowcount == 0

            # WITH CHECK blocks inserting business B's id while A is active
            with pytest.raises(ProgrammingError):
                conn.execute(
                    text("INSERT INTO projects (id, business_id, title) VALUES (:p, :b, 'Bad')"),
                    {"p": new_uuid7(), "b": biz_b},
                )

        # Request 2 on same pooled connection with nothing set -> 0 rows (no leak from request 1)
        with app_engine.begin() as conn:
            assert conn.execute(text("SELECT count(*) FROM projects")).scalar_one() == 0

        # Hot query EXPLAIN index checks
        with app_engine.begin() as conn:
            conn.execute(text("SELECT set_config('app.business_id', :b, true)"), {"b": str(biz_a)})
            assert_no_seq_scan(
                conn,
                "SELECT id FROM assets WHERE business_id = :b AND kind = 'source_video' ORDER BY created_at DESC LIMIT 20",
                {"b": biz_a},
                table_name="assets",
            )
            assert_no_seq_scan(
                conn,
                "SELECT id FROM projects WHERE business_id = :b ORDER BY updated_at DESC LIMIT 20",
                {"b": biz_a},
                table_name="projects",
            )
            assert_no_seq_scan(
                conn,
                "SELECT id FROM render_jobs WHERE state = 'queued' ORDER BY created_at ASC LIMIT 20",
                table_name="render_jobs",
            )
    finally:
        with admin_engine.begin() as conn:
            for bid in (biz_a, biz_b):
                conn.execute(text("SELECT set_config('app.business_id', :b, true)"), {"b": str(bid)})
                conn.execute(text("DELETE FROM projects WHERE business_id = :b"), {"b": bid})
                conn.execute(text("DELETE FROM assets WHERE business_id = :b"), {"b": bid})
                conn.execute(text("DELETE FROM businesses WHERE id = :b"), {"b": bid})
            conn.execute(text("DELETE FROM users WHERE id IN (:ua, :ub)"), {"ua": user_a, "ub": user_b})
        app_engine.dispose()
        admin_engine.dispose()


def test_reelvani_app_sees_zero_other_business_and_zero_when_unset() -> None:
    """Extra t4 test: explicitly verify businesses + all business_id tables as reelvani_app."""
    app_engine = create_engine(_sync_url(_TEST_DB_URL), pool_size=1, max_overflow=0, pool_pre_ping=True)
    admin_engine = create_engine(_sync_url(_MIGRATION_DB_URL or _TEST_DB_URL), pool_pre_ping=True)

    user_a = new_uuid7()
    user_b = new_uuid7()
    biz_a = new_uuid7()
    biz_b = new_uuid7()

    try:
        with admin_engine.begin() as conn:
            conn.execute(
                text("INSERT INTO users (id, phone_e164) VALUES (:ua, :pa), (:ub, :pb)"),
                {"ua": user_a, "pa": f"+9102{str(user_a)[-8:]}", "ub": user_b, "pb": f"+9103{str(user_b)[-8:]}"},
            )
            conn.execute(text("SELECT set_config('app.business_id', :b, true)"), {"b": str(biz_a)})
            conn.execute(
                text("INSERT INTO businesses (id, owner_user_id, name) VALUES (:b, :u, 'Shop A')"),
                {"b": biz_a, "u": user_a},
            )
            conn.execute(
                text("INSERT INTO business_members (business_id, user_id, role) VALUES (:b, :u, 'owner')"),
                {"b": biz_a, "u": user_a},
            )

        with admin_engine.begin() as conn:
            conn.execute(text("SELECT set_config('app.business_id', :b, true)"), {"b": str(biz_b)})
            conn.execute(
                text("INSERT INTO businesses (id, owner_user_id, name) VALUES (:b, :u, 'Shop B')"),
                {"b": biz_b, "u": user_b},
            )
            conn.execute(
                text("INSERT INTO business_members (business_id, user_id, role) VALUES (:b, :u, 'owner')"),
                {"b": biz_b, "u": user_b},
            )

        # With app.business_id UNSET, every business table (including businesses) returns zero rows.
        with app_engine.begin() as conn:
            assert conn.execute(text("SELECT count(*) FROM businesses")).scalar_one() == 0
            for tbl in _RLS_TABLES_WITH_BUSINESS_ID:
                assert conn.execute(text(f"SELECT count(*) FROM {tbl}")).scalar_one() == 0, (
                    f"Unset app.business_id returned rows from {tbl}"
                )

        # With app.business_id = A, every business table returns zero rows belonging to B.
        with app_engine.begin() as conn:
            conn.execute(text("SELECT set_config('app.business_id', :b, true)"), {"b": str(biz_a)})
            assert conn.execute(
                text("SELECT count(*) FROM businesses WHERE id = :b"),
                {"b": biz_b},
            ).scalar_one() == 0
            for tbl in _RLS_TABLES_WITH_BUSINESS_ID:
                count_b = conn.execute(
                    text(f"SELECT count(*) FROM {tbl} WHERE business_id = :b"),
                    {"b": biz_b},
                ).scalar_one()
                assert count_b == 0, f"Business A saw business B rows in {tbl}"
    finally:
        with admin_engine.begin() as conn:
            for bid in (biz_a, biz_b):
                conn.execute(text("SELECT set_config('app.business_id', :b, true)"), {"b": str(bid)})
                conn.execute(text("DELETE FROM business_members WHERE business_id = :b"), {"b": bid})
                conn.execute(text("DELETE FROM businesses WHERE id = :b"), {"b": bid})
            conn.execute(text("DELETE FROM users WHERE id IN (:ua, :ub)"), {"ua": user_a, "ub": user_b})
        app_engine.dispose()
        admin_engine.dispose()
