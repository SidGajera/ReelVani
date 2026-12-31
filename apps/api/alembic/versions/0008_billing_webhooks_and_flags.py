"""Step 12 billing webhook idempotency table and subscription provider columns.

Revision ID: 0008
Revises: 0007
Create Date: 2026-12-31
"""
from alembic import op
import sqlalchemy as sa

from app.db.compat import JSONB_TYPE, TS_TYPE, UUID_TYPE

revision = "0008"
down_revision = "0007"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column("subscriptions", sa.Column("provider", sa.String(32), nullable=True))
    op.add_column("subscriptions", sa.Column("provider_subscription_id", sa.String(128), nullable=True))
    op.create_index(
        "uq_subscriptions_provider_sub_id",
        "subscriptions",
        ["provider_subscription_id"],
        unique=True,
        postgresql_where=sa.text("provider_subscription_id IS NOT NULL"),
    )

    op.create_table(
        "billing_webhook_events",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("provider", sa.String(32), nullable=False),
        sa.Column("event_id", sa.String(128), nullable=False, unique=True),
        sa.Column("event_type", sa.String(80), nullable=False),
        sa.Column("payload_json", JSONB_TYPE, server_default="{}", nullable=False),
        sa.Column("status", sa.String(20), server_default="received", nullable=False),
        sa.Column("processed_at", TS_TYPE, nullable=True),
        sa.Column("created_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.CheckConstraint(
            "status IN ('received', 'processed', 'ignored', 'failed')",
            name="ck_billing_webhook_events_status",
        ),
    )
    op.create_index(
        "ix_billing_webhook_events_status_created",
        "billing_webhook_events",
        ["status", "created_at"],
    )

    op.execute(
        """
        DO $$
        BEGIN
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_app') THEN
            GRANT SELECT, INSERT, UPDATE ON TABLE billing_webhook_events TO reelvani_app;
          END IF;
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_worker') THEN
            GRANT SELECT, UPDATE ON TABLE billing_webhook_events TO reelvani_worker;
            GRANT INSERT, UPDATE ON TABLE subscriptions TO reelvani_worker;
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
            REVOKE INSERT, UPDATE ON TABLE subscriptions FROM reelvani_worker;
            REVOKE SELECT, UPDATE ON TABLE billing_webhook_events FROM reelvani_worker;
          END IF;
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_app') THEN
            REVOKE SELECT, INSERT, UPDATE ON TABLE billing_webhook_events FROM reelvani_app;
          END IF;
        END $$;
        """
    )
    op.drop_index("ix_billing_webhook_events_status_created", table_name="billing_webhook_events")
    op.drop_table("billing_webhook_events")
    op.drop_index("uq_subscriptions_provider_sub_id", table_name="subscriptions")
    op.drop_column("subscriptions", "provider_subscription_id")
    op.drop_column("subscriptions", "provider")
