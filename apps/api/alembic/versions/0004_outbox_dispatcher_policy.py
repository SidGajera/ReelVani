"""Add narrow rule-t5 RLS policy on outbox_events for cross-tenant outbox dispatcher.

Revision ID: 0004
Revises: 0003
Create Date: 2026-12-30

Cross-tenant dispatcher runs as low-privilege role `reelvani_outbox` (NO BYPASSRLS,
NO DDL, SELECT/UPDATE on outbox_events only) and never uses a bypassrls app role.
"""
from alembic import op

revision = "0004"
down_revision = "0003"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute(
        """
        DO $$
        BEGIN
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_outbox') THEN
            GRANT SELECT, UPDATE ON TABLE outbox_events TO reelvani_outbox;
            DROP POLICY IF EXISTS outbox_events_dispatcher_rw ON outbox_events;
            CREATE POLICY outbox_events_dispatcher_rw ON outbox_events
              FOR ALL TO reelvani_outbox
              USING (true)
              WITH CHECK (true);
          END IF;
        END $$;
        """
    )


def downgrade() -> None:
    op.execute(
        """
        DO $$
        BEGIN
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_outbox') THEN
            DROP POLICY IF EXISTS outbox_events_dispatcher_rw ON outbox_events;
            REVOKE SELECT, UPDATE ON TABLE outbox_events FROM reelvani_outbox;
          END IF;
        END $$;
        """
    )
