
from sqlalchemy import CHAR, Enum, ForeignKey, Index, Integer, String
from sqlalchemy.dialects.mysql import BIGINT
from sqlalchemy.orm import Mapped, mapped_column

from .base import PK, Base, IdMixin


class MediaAsset(IdMixin, Base):
    """One row per stored file. No file without a row, no row without a file (PROMPT 1.5)."""

    __tablename__ = "media_assets"
    tenant_id: Mapped[int] = mapped_column(PK, ForeignKey("tenants.id"), nullable=False)
    kind: Mapped[str] = mapped_column(
        Enum("source_video", "logo", "cover_jpg", "reel_mp4", "square_mp4", "captions_srt", "audio_mp3",
             name="asset_kind"), nullable=False)
    # relative key only, ASCII binary collation keeps the unique index small and exact
    storage_key: Mapped[str] = mapped_column(String(255, collation="ascii_bin"), unique=True, nullable=False)
    mime: Mapped[str] = mapped_column(String(80), nullable=False)
    bytes: Mapped[int] = mapped_column(BIGINT(unsigned=True), nullable=False)
    width: Mapped[int | None] = mapped_column(Integer, nullable=True)
    height: Mapped[int | None] = mapped_column(Integer, nullable=True)
    duration_ms: Mapped[int | None] = mapped_column(Integer, nullable=True)
    checksum_sha256: Mapped[str | None] = mapped_column(CHAR(64), nullable=True)
    status: Mapped[str] = mapped_column(
        Enum("pending", "ready", "quarantined", "deleted", name="asset_status"), default="pending", server_default="pending", nullable=False)
    job_id: Mapped[int | None] = mapped_column(PK, nullable=True)  # set for job outputs
    __table_args__ = (
        Index("ix_media_tenant_kind", "tenant_id", "kind"),
        Index("ix_media_job", "job_id"),
    )
