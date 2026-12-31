"""Admin panel (/admin-api), RBAC/TOTP sessions, immutable admin_audit_log, tickets, flags, policy_rules.

Revision ID: 0010
Revises: 0009
Create Date: 2026-12-31
"""
import uuid

from alembic import op
import sqlalchemy as sa

from app.db.compat import JSONB_TYPE, TS_TYPE, UUID_TYPE

revision = "0010"
down_revision = "0009"
branch_labels = None
depends_on = None


def upgrade() -> None:
    # 1. users.last_active_at (flushed by worker every 5 min from Redis)
    op.add_column("users", sa.Column("last_active_at", TS_TYPE, nullable=True))

    # 2. Extend admin_users with email/password/TOTP/lockout/support-scope (non-destructive ALTER)
    op.add_column("admin_users", sa.Column("email", sa.String(254), nullable=True))
    op.add_column("admin_users", sa.Column("password_hash", sa.String(255), nullable=True))
    op.add_column("admin_users", sa.Column("totp_secret", sa.String(128), nullable=True))
    op.add_column(
        "admin_users",
        sa.Column("failed_login_attempts", sa.SmallInteger(), server_default="0", nullable=False),
    )
    op.add_column("admin_users", sa.Column("locked_until", TS_TYPE, nullable=True))
    op.add_column("admin_users", sa.Column("support_business_id", UUID_TYPE, nullable=True))
    op.add_column("admin_users", sa.Column("support_access_expires_at", TS_TYPE, nullable=True))
    op.create_index(
        "uq_admin_users_email_lower",
        "admin_users",
        [sa.text("lower(email)")],
        unique=True,
        postgresql_where=sa.text("email IS NOT NULL"),
    )
    op.drop_constraint("ck_admin_users_role", "admin_users", type_="check")
    op.create_check_constraint(
        "ck_admin_users_role",
        "admin_users",
        "role IN ('owner', 'super_admin', 'support', 'engineer')",
    )

    # 3. Separate admin_sessions table (own cookie, never shares customer refresh_tokens)
    op.create_table(
        "admin_sessions",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column(
            "admin_user_id",
            UUID_TYPE,
            sa.ForeignKey("admin_users.id", name="fk_admin_sessions_admin_id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("token_hash", sa.String(128), nullable=False, unique=True),
        sa.Column("csrf_token", sa.String(128), nullable=False),
        sa.Column("mfa_verified", sa.Boolean(), server_default="false", nullable=False),
        sa.Column("expires_at", TS_TYPE, nullable=False),
        sa.Column("revoked_at", TS_TYPE, nullable=True),
        sa.Column("ip", sa.String(45), nullable=True),
        sa.Column("ua", sa.Text(), nullable=True),
        sa.Column("created_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
    )
    op.create_index("ix_admin_sessions_admin_active", "admin_sessions", ["admin_user_id", "revoked_at"])

    # 4. Append-only admin_audit_log (UPDATE and DELETE revoked from every app/worker role)
    op.create_table(
        "admin_audit_log",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("admin_user_id", UUID_TYPE, nullable=False),
        sa.Column("role", sa.String(24), nullable=False),
        sa.Column("action", sa.String(80), nullable=False),
        sa.Column("target_type", sa.String(48), nullable=False),
        sa.Column("target_id", sa.String(128), nullable=False),
        sa.Column("reason", sa.Text(), nullable=True),
        sa.Column("payload_json", JSONB_TYPE, server_default="{}", nullable=False),
        sa.Column("ip", sa.String(45), nullable=True),
        sa.Column("ua", sa.Text(), nullable=True),
        sa.Column("created_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
    )
    op.create_index("ix_admin_audit_log_created", "admin_audit_log", ["created_at"])
    op.create_index("ix_admin_audit_log_admin_created", "admin_audit_log", ["admin_user_id", "created_at"])

    # 5. feature_flags
    op.create_table(
        "feature_flags",
        sa.Column("key", sa.String(64), primary_key=True),
        sa.Column("enabled", sa.Boolean(), server_default="true", nullable=False),
        sa.Column("description", sa.String(240), server_default="", nullable=False),
        sa.Column("updated_by", UUID_TYPE, nullable=True),
        sa.Column("created_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
    )

    # 6. Support ticket_sections, tickets, ticket_messages, canned_replies
    op.create_table(
        "ticket_sections",
        sa.Column("code", sa.String(32), primary_key=True),
        sa.Column("label", sa.String(80), nullable=False),
        sa.Column("first_reply_goal_minutes", sa.Integer(), server_default="240", nullable=False),
        sa.Column("active", sa.Boolean(), server_default="true", nullable=False),
        sa.Column("created_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
    )
    op.create_table(
        "tickets",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("user_id", UUID_TYPE, sa.ForeignKey("users.id", name="fk_tickets_user_id"), nullable=False),
        sa.Column("target_business_id", UUID_TYPE, nullable=True),
        sa.Column(
            "section_code",
            sa.String(32),
            sa.ForeignKey("ticket_sections.code", name="fk_tickets_section_code"),
            nullable=False,
        ),
        sa.Column("subject", sa.String(160), nullable=False),
        sa.Column("status", sa.String(24), server_default="open", nullable=False),
        sa.Column("priority", sa.String(16), server_default="normal", nullable=False),
        sa.Column("context_json", JSONB_TYPE, server_default="{}", nullable=False),
        sa.Column("first_reply_due_at", TS_TYPE, nullable=False),
        sa.Column("first_replied_at", TS_TYPE, nullable=True),
        sa.Column("resolved_at", TS_TYPE, nullable=True),
        sa.Column("rating", sa.SmallInteger(), nullable=True),
        sa.Column("rating_comment", sa.String(400), nullable=True),
        sa.Column("customer_unread", sa.Boolean(), server_default="false", nullable=False),
        sa.Column("whatsapp_notify_allowed", sa.Boolean(), server_default="false", nullable=False),
        sa.Column("created_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.CheckConstraint(
            "status IN ('open', 'waiting_on_user', 'resolved', 'closed')",
            name="ck_tickets_status",
        ),
        sa.CheckConstraint(
            "priority IN ('low', 'normal', 'high', 'urgent')",
            name="ck_tickets_priority",
        ),
        sa.CheckConstraint("rating IS NULL OR (rating >= 1 AND rating <= 5)", name="ck_tickets_rating"),
    )
    op.create_index("ix_tickets_user_created", "tickets", ["user_id", "created_at"])
    op.create_index("ix_tickets_status_created", "tickets", ["status", "created_at"])

    op.create_table(
        "ticket_messages",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column(
            "ticket_id",
            UUID_TYPE,
            sa.ForeignKey("tickets.id", name="fk_ticket_messages_ticket_id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("sender_type", sa.String(16), nullable=False),
        sa.Column("sender_id", UUID_TYPE, nullable=False),
        sa.Column("body", sa.Text(), nullable=False),
        sa.Column("is_internal", sa.Boolean(), server_default="false", nullable=False),
        sa.Column("created_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.CheckConstraint("sender_type IN ('customer', 'admin')", name="ck_ticket_messages_sender_type"),
    )
    op.create_index("ix_ticket_messages_ticket_created", "ticket_messages", ["ticket_id", "created_at"])

    op.create_table(
        "canned_replies",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("section_code", sa.String(32), nullable=False),
        sa.Column("title", sa.String(120), nullable=False),
        sa.Column("body", sa.Text(), nullable=False),
        sa.Column("created_by", UUID_TYPE, nullable=True),
        sa.Column("created_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
    )

    # 7. DB-managed policy_rules
    op.create_table(
        "policy_rules",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("code", sa.String(64), nullable=False, unique=True),
        sa.Column("category", sa.String(32), nullable=False),
        sa.Column("severity", sa.String(16), nullable=False),
        sa.Column("title", sa.String(120), nullable=False),
        sa.Column("message", sa.String(400), nullable=False),
        sa.Column("suggestion", sa.String(400), nullable=False),
        sa.Column("pattern", sa.Text(), nullable=False),
        sa.Column("active", sa.Boolean(), server_default="true", nullable=False),
        sa.Column("created_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.CheckConstraint("severity IN ('warn', 'block')", name="ck_policy_rules_severity"),
    )

    # --- Seed feature_flags, ticket_sections, and 3 policy_rules ---
    op.execute(
        """
        INSERT INTO feature_flags (key, enabled, description) VALUES
          ('signups_open', true, 'Allow new customer sign-ups via phone OTP'),
          ('ai_global', true, 'Global AI Gateway master switch'),
          ('billing_on', false, 'Enable paid Studio upgrades and Razorpay checkout'),
          ('maintenance_banner', false, 'Show maintenance banner in customer apps')
        ON CONFLICT (key) DO NOTHING;
        """
    )
    op.execute(
        """
        INSERT INTO ticket_sections (code, label, first_reply_goal_minutes, active) VALUES
          ('account', 'Account and sign in', 120, true),
          ('business', 'Business details and brand', 240, true),
          ('editing', 'Video editing and captions', 240, true),
          ('export', 'Export and downloads', 120, true),
          ('ai', 'AI suggestions', 360, true),
          ('billing', 'Plans and billing', 120, true),
          ('policy', 'Policy Shield', 240, true),
          ('other', 'Other questions', 480, true)
        ON CONFLICT (code) DO NOTHING;
        """
    )
    r1 = uuid.UUID("01940000-0000-7000-8000-000000000101")
    r2 = uuid.UUID("01940000-0000-7000-8000-000000000102")
    r3 = uuid.UUID("01940000-0000-7000-8000-000000000103")
    op.execute(
        sa.text(
            """
            INSERT INTO policy_rules (id, code, category, severity, title, message, suggestion, pattern, active) VALUES
              (:r1, 'health_cure_severe', 'risky_claim', 'block', 'Unsupported disease cure claim',
               'Videos cannot claim to cure serious diseases.', 'Describe product taste, freshness, or process instead.',
               'cures?\\s+cancer', true),
              (:r2, 'guaranteed_result', 'risky_claim', 'warn', 'Absolute guarantee wording',
               'Avoid promises of guaranteed outcomes.', 'Use softer, honest wording backed by real proof.',
               '100%\\s+guaranteed', true),
              (:r3, 'customer_blame', 'customer_blame', 'warn', 'Customer-blame copy detected',
               'Never blame customers in captions or replies.', 'Focus on how your shop helps fix the issue.',
               'your\\s+fault', true)
            ON CONFLICT (code) DO NOTHING;
            """
        ).bindparams(r1=r1, r2=r2, r3=r3)
    )

    # --- Grants + REVOKE UPDATE/DELETE on admin_audit_log from every role ---
    op.execute(
        """
        DO $$
        BEGIN
          REVOKE UPDATE, DELETE ON TABLE admin_audit_log FROM PUBLIC;
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_app') THEN
            GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE
              admin_sessions, feature_flags, ticket_sections, tickets, ticket_messages,
              canned_replies, policy_rules
            TO reelvani_app;
            GRANT SELECT, UPDATE ON TABLE admin_users TO reelvani_app;
            GRANT SELECT, INSERT ON TABLE admin_audit_log TO reelvani_app;
            REVOKE UPDATE, DELETE ON TABLE admin_audit_log FROM reelvani_app;
            GRANT UPDATE ON TABLE plans TO reelvani_app;
          END IF;
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_worker') THEN
            REVOKE UPDATE, DELETE ON TABLE admin_audit_log FROM reelvani_worker;
            GRANT SELECT ON TABLE feature_flags, policy_rules, ticket_sections TO reelvani_worker;
          END IF;
        END $$;
        """
    )


def downgrade() -> None:
    op.drop_table("policy_rules")
    op.drop_table("canned_replies")
    op.drop_index("ix_ticket_messages_ticket_created", table_name="ticket_messages")
    op.drop_table("ticket_messages")
    op.drop_index("ix_tickets_status_created", table_name="tickets")
    op.drop_index("ix_tickets_user_created", table_name="tickets")
    op.drop_table("tickets")
    op.drop_table("ticket_sections")
    op.drop_table("feature_flags")
    op.drop_index("ix_admin_audit_log_admin_created", table_name="admin_audit_log")
    op.drop_index("ix_admin_audit_log_created", table_name="admin_audit_log")
    op.drop_table("admin_audit_log")
    op.drop_index("ix_admin_sessions_admin_active", table_name="admin_sessions")
    op.drop_table("admin_sessions")
    op.drop_constraint("ck_admin_users_role", "admin_users", type_="check")
    op.create_check_constraint("ck_admin_users_role", "admin_users", "role IN ('owner', 'support')")
    op.drop_index("uq_admin_users_email_lower", table_name="admin_users")
    op.drop_column("admin_users", "support_access_expires_at")
    op.drop_column("admin_users", "support_business_id")
    op.drop_column("admin_users", "locked_until")
    op.drop_column("admin_users", "failed_login_attempts")
    op.drop_column("admin_users", "totp_secret")
    op.drop_column("admin_users", "password_hash")
    op.drop_column("admin_users", "email")
    op.drop_column("users", "last_active_at")
