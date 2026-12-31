"""Add waitlist_entries and marketing_events tables for the public marketing site.

Revision ID: 0011
Revises: 0010
Create Date: 2026-12-31
"""
from alembic import op
import sqlalchemy as sa

from app.db.compat import TS_TYPE, UUID_TYPE

revision = "0011"
down_revision = "0010"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "waitlist_entries",
        sa.Column("id", UUID_TYPE, primary_key=True, nullable=False),
        sa.Column("contact_type", sa.String(8), nullable=False),
        sa.Column("contact_value", sa.String(255), nullable=False),
        sa.Column("contact_hash", sa.String(64), nullable=False, unique=True),
        sa.Column("business_name", sa.String(120), nullable=True),
        sa.Column("language", sa.String(8), server_default="en", nullable=False),
        sa.Column("consent_accepted", sa.Boolean(), nullable=False),
        sa.Column("consent_text_version", sa.String(32), server_default="v1", nullable=False),
        sa.Column("source_path", sa.String(120), nullable=True),
        sa.Column("ip_hash", sa.String(64), nullable=True),
        sa.Column("created_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.CheckConstraint("contact_type IN ('phone', 'email')", name="ck_waitlist_contact_type"),
        sa.CheckConstraint("consent_accepted = true", name="ck_waitlist_consent_true"),
    )
    op.create_index("ix_waitlist_entries_created", "waitlist_entries", ["created_at"])

    op.create_table(
        "marketing_events",
        sa.Column("id", UUID_TYPE, primary_key=True, nullable=False),
        sa.Column("event_name", sa.String(40), nullable=False),
        sa.Column("path", sa.String(200), nullable=False),
        sa.Column("label", sa.String(120), nullable=True),
        sa.Column("referrer_host", sa.String(120), nullable=True),
        sa.Column("created_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.CheckConstraint(
            "event_name IN ('page_view', 'cta_click', 'waitlist_submit')",
            name="ck_marketing_events_name",
        ),
    )
    op.create_index("ix_marketing_events_name_created", "marketing_events", ["event_name", "created_at"])

    op.execute(
        """
        DO $$
        BEGIN
            IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_app') THEN
                GRANT SELECT, INSERT, UPDATE ON TABLE waitlist_entries TO reelvani_app;
                GRANT SELECT, INSERT ON TABLE marketing_events TO reelvani_app;
            END IF;
        END $$;
        """
    )


def downgrade() -> None:
    op.drop_index("ix_marketing_events_name_created", table_name="marketing_events")
    op.drop_table("marketing_events")
    op.drop_index("ix_waitlist_entries_created", table_name="waitlist_entries")
    op.drop_table("waitlist_entries")
