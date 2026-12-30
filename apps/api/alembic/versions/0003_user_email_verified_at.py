"""Add nullable email_verified_at to users for email link verification.

Revision ID: 0003
Revises: 0002
Create Date: 2026-12-30
"""
from alembic import op
import sqlalchemy as sa

from app.db.compat import TS_TYPE

revision = "0003"
down_revision = "0002"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column("users", sa.Column("email_verified_at", TS_TYPE, nullable=True))


def downgrade() -> None:
    op.drop_column("users", "email_verified_at")
