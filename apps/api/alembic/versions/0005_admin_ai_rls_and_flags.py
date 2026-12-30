"""Add prompt_version to ai_usage and narrow rule-t5 read policy for admin cost dashboard.

Revision ID: 0005
Revises: 0004
Create Date: 2026-12-30

Admin dashboards read ai_usage through low-privilege role `reelvani_admin_ro`
(SELECT only on ai_usage, NO BYPASSRLS, NO DDL).
"""
from alembic import op
import sqlalchemy as sa

revision = "0005"
down_revision = "0004"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column("ai_usage", sa.Column("prompt_version", sa.Integer(), nullable=True))
    op.execute(
        """
        DO $$
        BEGIN
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_admin_ro') THEN
            GRANT SELECT ON TABLE ai_usage TO reelvani_admin_ro;
            DROP POLICY IF EXISTS ai_usage_admin_ro_select ON ai_usage;
            CREATE POLICY ai_usage_admin_ro_select ON ai_usage
              FOR SELECT TO reelvani_admin_ro
              USING (true);
          END IF;
        END $$;
        """
    )


def downgrade() -> None:
    op.execute(
        """
        DO $$
        BEGIN
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_admin_ro') THEN
            DROP POLICY IF EXISTS ai_usage_admin_ro_select ON ai_usage;
            REVOKE SELECT ON TABLE ai_usage FROM reelvani_admin_ro;
          END IF;
        END $$;
        """
    )
    op.drop_column("ai_usage", "prompt_version")
