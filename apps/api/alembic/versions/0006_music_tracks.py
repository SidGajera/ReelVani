"""Create non-tenant licensed music_tracks catalog table.

Revision ID: 0006
Revises: 0005
Create Date: 2026-12-30
"""
from alembic import op
import sqlalchemy as sa

from app.db.compat import TS_TYPE, UUID_TYPE

revision = "0006"
down_revision = "0005"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "music_tracks",
        sa.Column("id", UUID_TYPE, primary_key=True),
        sa.Column("title", sa.String(120), nullable=False),
        sa.Column("mood", sa.String(40), nullable=False),
        sa.Column("duration_ms", sa.Integer(), nullable=False),
        sa.Column("bpm", sa.SmallInteger(), nullable=True),
        sa.Column("licence_id", sa.String(120), nullable=False, unique=True),
        sa.Column("storage_key", sa.String(255), nullable=False, unique=True),
        sa.Column("active", sa.Boolean(), server_default="true", nullable=False),
        sa.Column("created_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", TS_TYPE, server_default=sa.func.now(), nullable=False),
        sa.CheckConstraint("duration_ms > 0", name="ck_music_tracks_duration"),
    )
    op.create_index("ix_music_tracks_active_mood", "music_tracks", ["active", "mood"])
    op.execute(
        """
        DO $$
        BEGIN
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_app') THEN
            GRANT SELECT ON TABLE music_tracks TO reelvani_app;
          END IF;
          IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_worker') THEN
            GRANT SELECT ON TABLE music_tracks TO reelvani_worker;
          END IF;
        END $$;
        """
    )


def downgrade() -> None:
    op.drop_index("ix_music_tracks_active_mood", table_name="music_tracks")
    op.drop_table("music_tracks")
