from datetime import datetime

from sqlalchemy import JSON, DateTime, Enum, ForeignKey, Index, SmallInteger, String
from sqlalchemy.orm import Mapped, mapped_column

from .base import PK, Base, IdMixin


class Job(IdMixin, Base):
    """Edit and render job. Workers claim with FOR UPDATE SKIP LOCKED (MySQL 8)."""

    __tablename__ = "jobs"
    tenant_id: Mapped[int] = mapped_column(PK, ForeignKey("tenants.id"), nullable=False)
    brand_id: Mapped[int] = mapped_column(PK, ForeignKey("brands.id"), nullable=False)
    source_asset_id: Mapped[int] = mapped_column(PK, ForeignKey("media_assets.id"), nullable=False)
    status: Mapped[str] = mapped_column(
        Enum("queued", "running", "done", "partial", "failed", "canceled", name="job_status"),
        default="queued", server_default="queued", nullable=False)
    progress: Mapped[int] = mapped_column(SmallInteger, default=0, server_default="0", nullable=False)
    step: Mapped[str | None] = mapped_column(String(40), nullable=True)
    error_code: Mapped[str | None] = mapped_column(String(60), nullable=True)
    attempts: Mapped[int] = mapped_column(SmallInteger, default=0, server_default="0", nullable=False)
    params: Mapped[dict] = mapped_column(JSON, nullable=False)  # validated against job.schema.json
    cancel_requested: Mapped[bool] = mapped_column(default=False, server_default="0", nullable=False)
    locked_by: Mapped[str | None] = mapped_column(String(60), nullable=True)
    locked_at: Mapped[datetime | None] = mapped_column(DateTime, nullable=True)
    started_at: Mapped[datetime | None] = mapped_column(DateTime, nullable=True)
    finished_at: Mapped[datetime | None] = mapped_column(DateTime, nullable=True)
    __table_args__ = (
        Index("ix_jobs_status_created", "status", "created_at"),
        Index("ix_jobs_tenant_created", "tenant_id", "created_at"),
    )
