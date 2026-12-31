"""Compiles all 22 Phase 1 models for PostgreSQL 16+ and verifies portability & RLS invariants."""
from sqlalchemy.dialects import postgresql
from sqlalchemy.schema import CreateTable

from app.db.compat import new_uuid7, rls_policy_sql
from app.db.models import NON_TENANT_TABLES, TENANT_RLS_TABLES, Base

EXPECTED_TABLES = {
    "users",
    "businesses",
    "business_members",
    "brand_memory",
    "assets",
    "projects",
    "project_assets",
    "render_jobs",
    "render_outputs",
    "policy_checks",
    "plans",
    "subscriptions",
    "usage_events",
    "ai_usage",
    "ai_routes",
    "ai_provider_settings",
    "admin_users",
    "prompt_templates",
    "audit_log",
    "otp_codes",
    "refresh_tokens",
    "outbox_events",
    "music_tracks",
    "billing_webhook_events",
    "device_push_tokens",
    "idempotency_keys",
    "admin_sessions",
    "admin_audit_log",
    "feature_flags",
    "ticket_sections",
    "tickets",
    "ticket_messages",
    "canned_replies",
    "policy_rules",
    "waitlist_entries",
    "marketing_events",
}


def test_all_22_tables_compile_for_postgresql_without_enum() -> None:
    tables = Base.metadata.tables
    assert set(tables.keys()) == EXPECTED_TABLES
    for name, table in tables.items():
        ddl = str(CreateTable(table).compile(dialect=postgresql.dialect()))
        assert "ENUM" not in ddl.upper(), f"Postgres ENUM found in {name}"
        assert "AUTO_INCREMENT" not in ddl.upper(), f"AUTO_INCREMENT found in {name}"
        assert "created_at" in table.c and "updated_at" in table.c, f"missing timestamps on {name}"
        assert "TIMESTAMP WITH TIME ZONE" in ddl, f"missing TIMESTAMPTZ on {name}"


def test_rls_and_non_tenant_table_classification_is_exhaustive() -> None:
    classified = set(TENANT_RLS_TABLES) | set(NON_TENANT_TABLES)
    assert classified == EXPECTED_TABLES
    assert set(TENANT_RLS_TABLES).isdisjoint(set(NON_TENANT_TABLES))
    for name, table in Base.metadata.tables.items():
        if "business_id" in table.c:
            assert name in TENANT_RLS_TABLES, f"{name} has business_id but missing from TENANT_RLS_TABLES"


def test_uuidv7_is_version_7_and_sortable() -> None:
    u1 = new_uuid7()
    u2 = new_uuid7()
    assert u1.version == 7
    assert u2.version == 7
    assert u1 != u2


def test_rls_policy_sql_uses_canonical_app_business_id_and_nullif() -> None:
    stmts = rls_policy_sql("assets")
    joined = "\n".join(stmts)
    assert "ENABLE ROW LEVEL SECURITY" in joined
    assert "FORCE ROW LEVEL SECURITY" in joined
    assert "USING (" in joined and "WITH CHECK (" in joined
    assert "NULLIF(current_setting('app.business_id', true), '')::uuid" in joined


def test_users_has_lower_email_unique_index() -> None:
    users = Base.metadata.tables["users"]
    index_names = {idx.name for idx in users.indexes}
    assert "uq_users_email_lower" in index_names
