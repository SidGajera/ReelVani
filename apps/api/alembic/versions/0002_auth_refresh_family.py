"""Add family_id to refresh_tokens for rotation reuse detection.

Revision ID: 0002
Revises: 0001
Create Date: 2026-12-30
"""
from alembic import op
import sqlalchemy as sa

from app.db.compat import UUID_TYPE

revision = "0002"
down_revision = "0001"
branch_labels = None
depends_on = None


def upgrade() -> None:
    # Live-safe migration (AGENTS.md rule e): add nullable, backfill, then constrain.
    op.add_column("refresh_tokens", sa.Column("family_id", UUID_TYPE, nullable=True))
    op.execute(sa.text("UPDATE refresh_tokens SET family_id = id WHERE family_id IS NULL"))
    op.alter_column("refresh_tokens", "family_id", nullable=False)
    op.create_index("ix_refresh_tokens_family_id", "refresh_tokens", ["family_id"])


def downgrade() -> None:
    op.drop_index("ix_refresh_tokens_family_id", table_name="refresh_tokens")
    op.drop_column("refresh_tokens", "family_id")
