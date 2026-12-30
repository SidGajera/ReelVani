"""Media assets, projects, and project_assets models (metadata and storage keys only)."""
import uuid
from datetime import datetime

from sqlalchemy import (
    BigInteger,
    Boolean,
    CheckConstraint,
    ForeignKey,
    Index,
    Integer,
    SmallInteger,
    String,
)
from sqlalchemy.orm import Mapped, mapped_column

from app.db.compat import JSONB_TYPE, TS_TYPE, UUID_TYPE
from app.db.models.base import Base, TimestampMixin, UUIDPrimaryKeyMixin


class Asset(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """One row per stored file. Durable bytes live in S3-compatible object storage."""

    __tablename__ = "assets"
    business_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("businesses.id", name="fk_assets_business_id"),
        nullable=False,
    )
    kind: Mapped[str] = mapped_column(String(24), nullable=False)
    storage_key: Mapped[str] = mapped_column(String(255), unique=True, nullable=False)
    bytes: Mapped[int] = mapped_column(BigInteger, nullable=False)
    mime: Mapped[str] = mapped_column(String(80), nullable=False)
    duration_ms: Mapped[int | None] = mapped_column(Integer, nullable=True)
    width: Mapped[int | None] = mapped_column(Integer, nullable=True)
    height: Mapped[int | None] = mapped_column(Integer, nullable=True)
    status: Mapped[str] = mapped_column(String(16), default="uploading", server_default="uploading", nullable=False)
    sha256: Mapped[str | None] = mapped_column(String(64), nullable=True)
    deleted_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    __table_args__ = (
        CheckConstraint(
            "kind IN ('source_video', 'source_image', 'logo', 'audio', 'thumbnail', 'export')",
            name="ck_assets_kind",
        ),
        CheckConstraint("status IN ('uploading', 'ready', 'rejected')", name="ck_assets_status"),
        CheckConstraint("bytes >= 0", name="ck_assets_bytes_non_negative"),
        Index("ix_assets_business_kind_created", "business_id", "kind", "created_at"),
    )


class Project(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Non-destructive video editing project storing versioned EDL JSON."""

    __tablename__ = "projects"
    business_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("businesses.id", name="fk_projects_business_id"),
        nullable=False,
    )
    title: Mapped[str] = mapped_column(String(120), nullable=False)
    status: Mapped[str] = mapped_column(String(20), default="draft", server_default="draft", nullable=False)
    edl_json: Mapped[dict] = mapped_column(JSONB_TYPE, default=dict, server_default="{}", nullable=False)
    edl_version: Mapped[int] = mapped_column(Integer, default=1, server_default="1", nullable=False)
    cover_asset_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID_TYPE,
        ForeignKey("assets.id", name="fk_projects_cover_asset_id"),
        nullable=True,
    )
    deleted_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    __table_args__ = (
        CheckConstraint("status IN ('draft', 'analyzing', 'ready', 'archived')", name="ck_projects_status"),
        CheckConstraint("edl_version >= 1", name="ck_projects_edl_version"),
        Index("ix_projects_business_updated", "business_id", "updated_at"),
    )


class ProjectAsset(TimestampMixin, Base):
    """Ordered link between projects and assets (carries business_id for direct RLS)."""

    __tablename__ = "project_assets"
    business_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("businesses.id", name="fk_project_assets_business_id"),
        nullable=False,
    )
    project_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("projects.id", name="fk_project_assets_project_id"),
        primary_key=True,
    )
    asset_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("assets.id", name="fk_project_assets_asset_id"),
        primary_key=True,
    )
    position: Mapped[int] = mapped_column(Integer, default=0, server_default="0", nullable=False)
    __table_args__ = (
        CheckConstraint("position >= 0", name="ck_project_assets_position"),
        Index("ix_project_assets_business_id", "business_id"),
        Index("ix_project_assets_project_pos", "project_id", "position"),
    )


class MusicTrack(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Non-tenant licensed background music library (licence_id required)."""

    __tablename__ = "music_tracks"
    title: Mapped[str] = mapped_column(String(120), nullable=False)
    mood: Mapped[str] = mapped_column(String(40), nullable=False)
    duration_ms: Mapped[int] = mapped_column(Integer, nullable=False)
    bpm: Mapped[int | None] = mapped_column(SmallInteger, nullable=True)
    licence_id: Mapped[str] = mapped_column(String(120), unique=True, nullable=False)
    storage_key: Mapped[str] = mapped_column(String(255), unique=True, nullable=False)
    active: Mapped[bool] = mapped_column(Boolean, default=True, server_default="true", nullable=False)
    __table_args__ = (
        CheckConstraint("duration_ms > 0", name="ck_music_tracks_duration"),
        Index("ix_music_tracks_active_mood", "active", "mood"),
    )
