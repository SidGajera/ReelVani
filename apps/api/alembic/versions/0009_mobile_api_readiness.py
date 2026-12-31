"""Mobile API readiness: session device metadata, account deletion grace, push tokens, idempotency keys.

Revision ID: 0009
Revises: 0008
Create Date: 2026-12-31
"""
from alembic import op
import sqlalchemy as sa

from app.db.compat import JSONB_TYPE, TS_TYPE, UUID_TYPE

revision = "0009"
down_revision = "0008"
branch_labels = None
depends_on = None


def upgrade() -> None:
    # 1. Account deletion grace-period columns on users (no data dropped).
    op.add_column("users", sa.Column("deletion_requested_at", TS_TYPE, nullable=True))
    op.add_column("users", sa.Column("deletion_scheduled_for", TS_TYPE, nullable=True))

    # 2. Session device metadata on refresh_tokens (no data dropped).
    op.add_column("refresh_tokens", sa.Column("device_id", UUID_TYPE, nullable=True))
    op.add_column("refresh_tokens", sa.Column("platform", sa.String(20), nullable=True))
    op.add_column("refresh_tokens", sa.Column("app_version", sa.String(32), nullable=True))
    op.add_column("refresh_tokens", sa.Column("last_seen_at", TS_TYPE, nullable=True))
    op.create_index("ix_refresh_tokens_user_active", "refresh_tokens", ["user_id", "revoked_at"])

    # 3. Mobile device push tokens (non-tenant, user/session scoped).
    op.create_table(
        "device_push_tokens",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column(
            "user_id",
            UUID_TYPE,
            sa.ForeignKey("users.id", name="fk_device_push_tokens_user_id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "session_id",
            UUID_TYPE,
            sa.ForeignKey("refresh_tokens.id", name="fk_device_push_tokens_session_id", ondelete="SET NULL"),
            nullable=True,
        ),
        sa.Column("platform", sa.String(20), nullable=False),
        sa.Column("token", sa.Text(), nullable=False, unique=True),
        sa.Column("last_seen_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.Column("created_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.CheckConstraint("platform IN ('ios', 'android', 'web')", name="ck_device_push_tokens_platform"),
    )
    op.create_index("ix_device_push_tokens_user_id", "device_push_tokens", ["user_id"])
    op.create_index("ix_device_push_tokens_session_id", "device_push_tokens", ["session_id"])

    # 4. API Idempotency-Key response cache (non-tenant, scoped by hashed auth/business prefix).
    op.create_table(
        "idempotency_keys",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("scope_key", sa.String(160), nullable=False, unique=True),
        sa.Column("request_hash", sa.String(64), nullable=False),
        sa.Column("status_code", sa.SmallInteger(), nullable=False),
        sa.Column("response_json", JSONB_TYPE, server_default="{}", nullable=False),
        sa.Column("expires_at", TS_TYPE, nullable=False),
        sa.Column("created_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
    )
    op.create_index("ix_idempotency_keys_expires_at", "idempotency_keys", ["expires_at"])

    op.execute(
        """
        DO $$
        BEGIN
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_app') THEN
            GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE device_push_tokens, idempotency_keys TO reelvani_app;
          END IF;
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_worker') THEN
            GRANT SELECT, DELETE ON TABLE device_push_tokens TO reelvani_worker;
          END IF;
        END $$;
        """
    )


def downgrade() -> None:
    op.execute(
        """
        DO $$
        BEGIN
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_worker') THEN
            REVOKE SELECT, DELETE ON TABLE device_push_tokens FROM reelvani_worker;
          END IF;
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_app') THEN
            REVOKE SELECT, INSERT, UPDATE, DELETE ON TABLE device_push_tokens, idempotency_keys FROM reelvani_app;
          END IF;
        END $$;
        """
    )
    op.drop_index("ix_idempotency_keys_expires_at", table_name="idempotency_keys")
    op.drop_table("idempotency_keys")
    op.drop_index("ix_device_push_tokens_session_id", table_name="device_push_tokens")
    op.drop_index("ix_device_push_tokens_user_id", table_name="device_push_tokens")
    op.drop_table("device_push_tokens")
    op.drop_index("ix_refresh_tokens_user_active", table_name="refresh_tokens")
    op.drop_column("refresh_tokens", "last_seen_at")
    op.drop_column("refresh_tokens", "app_version")
    op.drop_column("refresh_tokens", "platform")
    op.drop_column("refresh_tokens", "device_id")
    op.drop_column("users", "deletion_scheduled_for")
    op.drop_column("users", "deletion_requested_at")
