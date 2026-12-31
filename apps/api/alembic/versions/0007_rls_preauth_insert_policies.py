"""Allow reelvani_app to INSERT pre-auth system rows (business_id IS NULL) into audit_log and outbox_events.

Revision ID: 0007
Revises: 0006
Create Date: 2026-12-31

Does NOT grant SELECT/UPDATE/DELETE on NULL-business rows, and does NOT weaken
cross-tenant isolation for any business_id row.
"""
from alembic import op

revision = "0007"
down_revision = "0006"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute(
        """
        DO $$
        BEGIN
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_app') THEN
            DROP POLICY IF EXISTS audit_log_insert_preauth ON audit_log;
            CREATE POLICY audit_log_insert_preauth ON audit_log
              FOR INSERT TO reelvani_app
              WITH CHECK (business_id IS NULL);

            DROP POLICY IF EXISTS outbox_events_insert_preauth ON outbox_events;
            CREATE POLICY outbox_events_insert_preauth ON outbox_events
              FOR INSERT TO reelvani_app
              WITH CHECK (business_id IS NULL);
          END IF;
        END $$;
        """
    )


def downgrade() -> None:
    op.execute(
        """
        DO $$
        BEGIN
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_app') THEN
            DROP POLICY IF EXISTS audit_log_insert_preauth ON audit_log;
            DROP POLICY IF EXISTS outbox_events_insert_preauth ON outbox_events;
          END IF;
        END $$;
        """
    )
