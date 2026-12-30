"""Phase 1 baseline schema for PostgreSQL 16+ (22 tables, RLS, grants, plan seeds).

Revision ID: 0001
Revises:
Create Date: 2026-12-30
"""
import uuid

from alembic import op
import sqlalchemy as sa

from app.db.compat import JSONB_TYPE, TS_TYPE, UUID_TYPE, new_uuid7, rls_drop_policy_sql, rls_policy_sql

revision = "0001"
down_revision = None
branch_labels = None
depends_on = None

# Fixed deterministic UUIDv7-shaped seed IDs so downgrades/re-runs stay idempotent.
PLAN_FREE_ID = uuid.UUID("01940000-0000-7000-8000-000000000001")
PLAN_STUDIO_ID = uuid.UUID("01940000-0000-7000-8000-000000000002")

_TENANT_RLS_SPECS: tuple[tuple[str, str], ...] = (
    ("businesses", "id"),
    ("business_members", "business_id"),
    ("brand_memory", "business_id"),
    ("assets", "business_id"),
    ("projects", "business_id"),
    ("project_assets", "business_id"),
    ("render_jobs", "business_id"),
    ("render_outputs", "business_id"),
    ("policy_checks", "business_id"),
    ("subscriptions", "business_id"),
    ("usage_events", "business_id"),
    ("ai_usage", "business_id"),
    ("audit_log", "business_id"),
    ("outbox_events", "business_id"),
)


def _ts_columns() -> list[sa.Column]:
    return [
        sa.Column("created_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
    ]


def upgrade() -> None:
    # --- Non-tenant core tables ---
    op.create_table(
        "users",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("first_name", sa.String(80), nullable=True),
        sa.Column("last_name", sa.String(80), nullable=True),
        sa.Column("email", sa.String(254), nullable=True),
        sa.Column("phone_e164", sa.String(20), nullable=False, unique=True),
        sa.Column("language", sa.String(2), server_default="gu", nullable=False),
        sa.Column("status", sa.String(16), server_default="active", nullable=False),
        sa.Column("last_login_at", TS_TYPE, nullable=True),
        *_ts_columns(),
        sa.CheckConstraint("language IN ('gu', 'hi', 'mr', 'en')", name="ck_users_language"),
        sa.CheckConstraint("status IN ('active', 'suspended', 'deleted')", name="ck_users_status"),
    )
    op.create_index(
        "uq_users_email_lower",
        "users",
        [sa.text("lower(email)")],
        unique=True,
        postgresql_where=sa.text("email IS NOT NULL"),
    )

    op.create_table(
        "plans",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("code", sa.String(32), nullable=False, unique=True),
        sa.Column("monthly_videos", sa.Integer(), nullable=True),
        sa.Column("watermark_free", sa.Boolean(), server_default="false", nullable=False),
        sa.Column("max_minutes_per_video", sa.Integer(), nullable=False),
        *_ts_columns(),
        sa.CheckConstraint("max_minutes_per_video > 0", name="ck_plans_max_minutes"),
    )

    op.create_table(
        "admin_users",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("user_id", UUID_TYPE, sa.ForeignKey("users.id", name="fk_admin_users_user_id"), nullable=False, unique=True),
        sa.Column("role", sa.String(24), server_default="support", nullable=False),
        sa.Column("mfa_enabled", sa.Boolean(), server_default="false", nullable=False),
        *_ts_columns(),
        sa.CheckConstraint("role IN ('owner', 'support')", name="ck_admin_users_role"),
    )

    op.create_table(
        "otp_codes",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("phone_e164", sa.String(20), nullable=False),
        sa.Column("code_hash", sa.String(255), nullable=False),
        sa.Column("expires_at", TS_TYPE, nullable=False),
        sa.Column("attempts", sa.SmallInteger(), server_default="0", nullable=False),
        sa.Column("consumed_at", TS_TYPE, nullable=True),
        *_ts_columns(),
        sa.CheckConstraint("attempts >= 0 AND attempts <= 10", name="ck_otp_codes_attempts"),
    )
    op.create_index("ix_otp_codes_phone_created", "otp_codes", ["phone_e164", "created_at"])

    op.create_table(
        "refresh_tokens",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("user_id", UUID_TYPE, sa.ForeignKey("users.id", name="fk_refresh_tokens_user_id"), nullable=False),
        sa.Column("token_hash", sa.String(255), nullable=False, unique=True),
        sa.Column("expires_at", TS_TYPE, nullable=False),
        sa.Column("revoked_at", TS_TYPE, nullable=True),
        sa.Column("device", sa.Text(), nullable=True),
        *_ts_columns(),
    )
    op.create_index("ix_refresh_tokens_user_expires", "refresh_tokens", ["user_id", "expires_at"])

    op.create_table(
        "ai_routes",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("task", sa.String(48), nullable=False, unique=True),
        sa.Column("provider_order_json", JSONB_TYPE, server_default="[]", nullable=False),
        sa.Column("enabled", sa.Boolean(), server_default="true", nullable=False),
        sa.Column("max_cost_micro_per_call", sa.BigInteger(), server_default="0", nullable=False),
        sa.Column("updated_by", UUID_TYPE, sa.ForeignKey("users.id", name="fk_ai_routes_updated_by"), nullable=True),
        *_ts_columns(),
    )

    op.create_table(
        "ai_provider_settings",
        sa.Column("provider", sa.String(32), primary_key=True),
        sa.Column("enabled", sa.Boolean(), server_default="false", nullable=False),
        sa.Column("updated_by", UUID_TYPE, sa.ForeignKey("users.id", name="fk_ai_provider_settings_updated_by"), nullable=True),
        *_ts_columns(),
        sa.CheckConstraint("provider IN ('openai', 'gemini', 'claude', 'whisper')", name="ck_ai_provider_settings_provider"),
    )

    op.create_table(
        "prompt_templates",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("task", sa.String(48), nullable=False),
        sa.Column("version", sa.Integer(), nullable=False),
        sa.Column("body", sa.Text(), nullable=False),
        sa.Column("schema_json", JSONB_TYPE, server_default="{}", nullable=False),
        sa.Column("active", sa.Boolean(), server_default="false", nullable=False),
        *_ts_columns(),
        sa.UniqueConstraint("task", "version", name="uq_prompt_templates_task_version"),
    )
    op.create_index("ix_prompt_templates_task_active", "prompt_templates", ["task", "active"])

    # --- Tenant root and membership ---
    op.create_table(
        "businesses",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("owner_user_id", UUID_TYPE, sa.ForeignKey("users.id", name="fk_businesses_owner_user_id"), nullable=False),
        sa.Column("name", sa.String(120), nullable=False),
        sa.Column("address_line1", sa.String(160), nullable=True),
        sa.Column("address_line2", sa.String(160), nullable=True),
        sa.Column("city", sa.String(80), nullable=True),
        sa.Column("state", sa.String(80), nullable=True),
        sa.Column("pincode", sa.String(12), nullable=True),
        sa.Column("country", sa.String(2), server_default="IN", nullable=False),
        sa.Column("phone_e164", sa.String(20), nullable=True),
        sa.Column("description", sa.Text(), nullable=True),
        sa.Column("category", sa.String(60), nullable=True),
        sa.Column("language_default", sa.String(2), server_default="gu", nullable=False),
        sa.Column("logo_asset_id", UUID_TYPE, nullable=True),
        sa.Column("brand_tint_hex", sa.String(7), nullable=True),
        sa.Column("ai_assist_enabled", sa.Boolean(), server_default="true", nullable=False),
        sa.Column("deleted_at", TS_TYPE, nullable=True),
        *_ts_columns(),
        sa.CheckConstraint("language_default IN ('gu', 'hi', 'mr', 'en')", name="ck_businesses_language_default"),
    )
    op.create_index("ix_businesses_owner_user_id", "businesses", ["owner_user_id"])

    op.create_table(
        "business_members",
        sa.Column("business_id", UUID_TYPE, sa.ForeignKey("businesses.id", name="fk_business_members_business_id"), primary_key=True),
        sa.Column("user_id", UUID_TYPE, sa.ForeignKey("users.id", name="fk_business_members_user_id"), primary_key=True),
        sa.Column("role", sa.String(16), server_default="owner", nullable=False),
        *_ts_columns(),
        sa.CheckConstraint("role IN ('owner', 'editor', 'viewer')", name="ck_business_members_role"),
    )
    op.create_index("ix_business_members_business_id", "business_members", ["business_id"])
    op.create_index("ix_business_members_user_id", "business_members", ["user_id"])

    op.create_table(
        "brand_memory",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("business_id", UUID_TYPE, sa.ForeignKey("businesses.id", name="fk_brand_memory_business_id"), nullable=False),
        sa.Column("key", sa.String(80), nullable=False),
        sa.Column("value_json", JSONB_TYPE, nullable=False),
        sa.Column("locked", sa.Boolean(), server_default="false", nullable=False),
        sa.Column("source", sa.String(24), server_default="user", nullable=False),
        *_ts_columns(),
        sa.CheckConstraint("source IN ('user', 'last_approved_edit')", name="ck_brand_memory_source"),
        sa.UniqueConstraint("business_id", "key", name="uq_brand_memory_business_key"),
    )
    op.create_index("ix_brand_memory_business_id", "brand_memory", ["business_id"])

    op.create_table(
        "assets",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("business_id", UUID_TYPE, sa.ForeignKey("businesses.id", name="fk_assets_business_id"), nullable=False),
        sa.Column("kind", sa.String(24), nullable=False),
        sa.Column("storage_key", sa.String(255), nullable=False, unique=True),
        sa.Column("bytes", sa.BigInteger(), nullable=False),
        sa.Column("mime", sa.String(80), nullable=False),
        sa.Column("duration_ms", sa.Integer(), nullable=True),
        sa.Column("width", sa.Integer(), nullable=True),
        sa.Column("height", sa.Integer(), nullable=True),
        sa.Column("status", sa.String(16), server_default="uploading", nullable=False),
        sa.Column("sha256", sa.String(64), nullable=True),
        sa.Column("deleted_at", TS_TYPE, nullable=True),
        *_ts_columns(),
        sa.CheckConstraint(
            "kind IN ('source_video', 'source_image', 'logo', 'audio', 'thumbnail', 'export')",
            name="ck_assets_kind",
        ),
        sa.CheckConstraint("status IN ('uploading', 'ready', 'rejected')", name="ck_assets_status"),
        sa.CheckConstraint("bytes >= 0", name="ck_assets_bytes_non_negative"),
    )
    op.create_index("ix_assets_business_kind_created", "assets", ["business_id", "kind", "created_at"])

    # Deferred FK to avoid circular dependency between businesses and assets
    op.create_foreign_key(
        "fk_businesses_logo_asset_id",
        "businesses",
        "assets",
        ["logo_asset_id"],
        ["id"],
    )

    op.create_table(
        "projects",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("business_id", UUID_TYPE, sa.ForeignKey("businesses.id", name="fk_projects_business_id"), nullable=False),
        sa.Column("title", sa.String(120), nullable=False),
        sa.Column("status", sa.String(20), server_default="draft", nullable=False),
        sa.Column("edl_json", JSONB_TYPE, server_default="{}", nullable=False),
        sa.Column("edl_version", sa.Integer(), server_default="1", nullable=False),
        sa.Column("cover_asset_id", UUID_TYPE, sa.ForeignKey("assets.id", name="fk_projects_cover_asset_id"), nullable=True),
        sa.Column("deleted_at", TS_TYPE, nullable=True),
        *_ts_columns(),
        sa.CheckConstraint("status IN ('draft', 'analyzing', 'ready', 'archived')", name="ck_projects_status"),
        sa.CheckConstraint("edl_version >= 1", name="ck_projects_edl_version"),
    )
    op.create_index("ix_projects_business_updated", "projects", ["business_id", "updated_at"])

    op.create_table(
        "project_assets",
        sa.Column("business_id", UUID_TYPE, sa.ForeignKey("businesses.id", name="fk_project_assets_business_id"), nullable=False),
        sa.Column("project_id", UUID_TYPE, sa.ForeignKey("projects.id", name="fk_project_assets_project_id"), primary_key=True),
        sa.Column("asset_id", UUID_TYPE, sa.ForeignKey("assets.id", name="fk_project_assets_asset_id"), primary_key=True),
        sa.Column("position", sa.Integer(), server_default="0", nullable=False),
        *_ts_columns(),
        sa.CheckConstraint("position >= 0", name="ck_project_assets_position"),
    )
    op.create_index("ix_project_assets_business_id", "project_assets", ["business_id"])
    op.create_index("ix_project_assets_project_pos", "project_assets", ["project_id", "position"])

    op.create_table(
        "render_jobs",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("business_id", UUID_TYPE, sa.ForeignKey("businesses.id", name="fk_render_jobs_business_id"), nullable=False),
        sa.Column("project_id", UUID_TYPE, sa.ForeignKey("projects.id", name="fk_render_jobs_project_id"), nullable=False),
        sa.Column("state", sa.String(16), server_default="queued", nullable=False),
        sa.Column("progress_pct", sa.SmallInteger(), server_default="0", nullable=False),
        sa.Column("stage", sa.String(40), nullable=True),
        sa.Column("options_json", JSONB_TYPE, server_default="{}", nullable=False),
        sa.Column("idempotency_key", sa.String(128), nullable=False, unique=True),
        sa.Column("attempt", sa.SmallInteger(), server_default="0", nullable=False),
        sa.Column("error_code", sa.String(60), nullable=True),
        sa.Column("started_at", TS_TYPE, nullable=True),
        sa.Column("finished_at", TS_TYPE, nullable=True),
        *_ts_columns(),
        sa.CheckConstraint(
            "state IN ('queued', 'running', 'partial', 'done', 'failed', 'cancelled')",
            name="ck_render_jobs_state",
        ),
        sa.CheckConstraint("progress_pct >= 0 AND progress_pct <= 100", name="ck_render_jobs_progress_pct"),
        sa.CheckConstraint("attempt >= 0", name="ck_render_jobs_attempt"),
    )
    op.create_index("ix_render_jobs_state_created", "render_jobs", ["state", "created_at"])
    op.create_index("ix_render_jobs_business_created", "render_jobs", ["business_id", "created_at"])

    op.create_table(
        "render_outputs",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("business_id", UUID_TYPE, sa.ForeignKey("businesses.id", name="fk_render_outputs_business_id"), nullable=False),
        sa.Column("render_job_id", UUID_TYPE, sa.ForeignKey("render_jobs.id", name="fk_render_outputs_render_job_id"), nullable=False),
        sa.Column("kind", sa.String(24), nullable=False),
        sa.Column("asset_id", UUID_TYPE, sa.ForeignKey("assets.id", name="fk_render_outputs_asset_id"), nullable=True),
        sa.Column("state", sa.String(16), server_default="queued", nullable=False),
        sa.Column("error_code", sa.String(60), nullable=True),
        *_ts_columns(),
        sa.CheckConstraint(
            "kind IN ('reel_mp4', 'square_mp4', 'cover_jpg', 'captions_srt', 'audio_mp3', 'lang_variant', 'hook_variant')",
            name="ck_render_outputs_kind",
        ),
        sa.CheckConstraint(
            "state IN ('queued', 'running', 'partial', 'done', 'failed', 'cancelled')",
            name="ck_render_outputs_state",
        ),
    )
    op.create_index("ix_render_outputs_business_id", "render_outputs", ["business_id"])
    op.create_index("ix_render_outputs_job_id", "render_outputs", ["render_job_id"])

    op.create_table(
        "policy_checks",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("business_id", UUID_TYPE, sa.ForeignKey("businesses.id", name="fk_policy_checks_business_id"), nullable=False),
        sa.Column("project_id", UUID_TYPE, sa.ForeignKey("projects.id", name="fk_policy_checks_project_id"), nullable=False),
        sa.Column("result", sa.String(12), nullable=False),
        sa.Column("findings_json", JSONB_TYPE, server_default="[]", nullable=False),
        *_ts_columns(),
        sa.CheckConstraint("result IN ('clear', 'warn', 'block')", name="ck_policy_checks_result"),
    )
    op.create_index("ix_policy_checks_business_id", "policy_checks", ["business_id"])
    op.create_index("ix_policy_checks_project_created", "policy_checks", ["project_id", "created_at"])

    op.create_table(
        "subscriptions",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("business_id", UUID_TYPE, sa.ForeignKey("businesses.id", name="fk_subscriptions_business_id"), nullable=False),
        sa.Column("plan_id", UUID_TYPE, sa.ForeignKey("plans.id", name="fk_subscriptions_plan_id"), nullable=False),
        sa.Column("status", sa.String(20), server_default="active", nullable=False),
        sa.Column("period_start", TS_TYPE, nullable=False),
        sa.Column("period_end", TS_TYPE, nullable=False),
        *_ts_columns(),
        sa.CheckConstraint(
            "status IN ('active', 'trialing', 'past_due', 'cancelled')",
            name="ck_subscriptions_status",
        ),
    )
    op.create_index("ix_subscriptions_business_status", "subscriptions", ["business_id", "status"])

    op.create_table(
        "usage_events",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("business_id", UUID_TYPE, sa.ForeignKey("businesses.id", name="fk_usage_events_business_id"), nullable=False),
        sa.Column("kind", sa.String(40), nullable=False),
        sa.Column("units", sa.BigInteger(), server_default="1", nullable=False),
        *_ts_columns(),
        sa.CheckConstraint("units >= 0", name="ck_usage_events_units"),
    )
    op.create_index("ix_usage_events_business_created", "usage_events", ["business_id", "created_at"])

    op.create_table(
        "ai_usage",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("business_id", UUID_TYPE, sa.ForeignKey("businesses.id", name="fk_ai_usage_business_id"), nullable=False),
        sa.Column("task", sa.String(48), nullable=False),
        sa.Column("provider", sa.String(32), nullable=False),
        sa.Column("model", sa.String(80), nullable=False),
        sa.Column("tokens_in", sa.Integer(), server_default="0", nullable=False),
        sa.Column("tokens_out", sa.Integer(), server_default="0", nullable=False),
        sa.Column("cost_micro", sa.BigInteger(), server_default="0", nullable=False),
        sa.Column("latency_ms", sa.Integer(), server_default="0", nullable=False),
        sa.Column("cache_hit", sa.Boolean(), server_default="false", nullable=False),
        sa.Column("status", sa.String(24), nullable=False),
        *_ts_columns(),
    )
    op.create_index("ix_ai_usage_business_created", "ai_usage", ["business_id", "created_at"])
    op.create_index("ix_ai_usage_task_created", "ai_usage", ["task", "created_at"])

    op.create_table(
        "audit_log",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("user_id", UUID_TYPE, sa.ForeignKey("users.id", name="fk_audit_log_user_id"), nullable=True),
        sa.Column("business_id", UUID_TYPE, sa.ForeignKey("businesses.id", name="fk_audit_log_business_id"), nullable=True),
        sa.Column("action", sa.String(60), nullable=False),
        sa.Column("ip", sa.String(45), nullable=True),
        sa.Column("ua", sa.Text(), nullable=True),
        *_ts_columns(),
    )
    op.create_index("ix_audit_log_business_created", "audit_log", ["business_id", "created_at"])
    op.create_index("ix_audit_log_created", "audit_log", ["created_at"])

    op.create_table(
        "outbox_events",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("business_id", UUID_TYPE, sa.ForeignKey("businesses.id", name="fk_outbox_events_business_id"), nullable=True),
        sa.Column("topic", sa.String(80), nullable=False),
        sa.Column("payload_json", JSONB_TYPE, nullable=False),
        sa.Column("status", sa.String(16), server_default="pending", nullable=False),
        sa.Column("dispatched_at", TS_TYPE, nullable=True),
        *_ts_columns(),
        sa.CheckConstraint("status IN ('pending', 'dispatched', 'failed')", name="ck_outbox_events_status"),
    )
    op.create_index("ix_outbox_events_status_created", "outbox_events", ["status", "created_at"])
    op.create_index("ix_outbox_events_business_id", "outbox_events", ["business_id"])

    # --- Seed plans (idempotent) ---
    op.execute(
        sa.text(
            """
            INSERT INTO plans (id, code, monthly_videos, watermark_free, max_minutes_per_video)
            VALUES
              (:free_id, 'free', 3, false, 3),
              (:studio_id, 'studio', NULL, true, 10)
            ON CONFLICT (code) DO NOTHING
            """
        ).bindparams(free_id=PLAN_FREE_ID, studio_id=PLAN_STUDIO_ID)
    )

    # --- Enable and FORCE row-level security on every tenant table (rules t1 to t4) ---
    for table_name, col_name in _TENANT_RLS_SPECS:
        for stmt in rls_policy_sql(table_name, col_name):
            op.execute(stmt)

    # --- Least-privilege DML-only grants (no DDL, no BYPASSRLS) ---
    op.execute(
        """
        DO $$
        BEGIN
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_app') THEN
            GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE
              users, businesses, business_members, brand_memory, assets, projects,
              project_assets, render_jobs, render_outputs, policy_checks, subscriptions,
              otp_codes, refresh_tokens, outbox_events
            TO reelvani_app;
            GRANT SELECT ON TABLE plans, ai_routes, ai_provider_settings, prompt_templates, admin_users
            TO reelvani_app;
            GRANT SELECT, INSERT ON TABLE usage_events, ai_usage, audit_log
            TO reelvani_app;
          END IF;

          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_worker') THEN
            GRANT SELECT, UPDATE ON TABLE render_jobs, render_outputs, outbox_events TO reelvani_worker;
            GRANT SELECT, INSERT, UPDATE ON TABLE assets TO reelvani_worker;
            GRANT SELECT ON TABLE businesses, brand_memory, projects, project_assets, plans, subscriptions,
              ai_routes, ai_provider_settings, prompt_templates
            TO reelvani_worker;
            GRANT INSERT ON TABLE usage_events, ai_usage, audit_log, policy_checks TO reelvani_worker;
          END IF;
        END $$;
        """
    )
    # Keep helper imported cleanly for future migrations
    _ = new_uuid7


def downgrade() -> None:
    for table_name, _col in reversed(_TENANT_RLS_SPECS):
        for stmt in rls_drop_policy_sql(table_name):
            op.execute(stmt)

    op.drop_constraint("fk_businesses_logo_asset_id", "businesses", type_="foreignkey")

    for table_name in (
        "outbox_events",
        "audit_log",
        "ai_usage",
        "usage_events",
        "subscriptions",
        "policy_checks",
        "render_outputs",
        "render_jobs",
        "project_assets",
        "projects",
        "assets",
        "brand_memory",
        "business_members",
        "businesses",
        "prompt_templates",
        "ai_provider_settings",
        "ai_routes",
        "refresh_tokens",
        "otp_codes",
        "admin_users",
        "plans",
        "users",
    ):
        op.drop_table(table_name)
