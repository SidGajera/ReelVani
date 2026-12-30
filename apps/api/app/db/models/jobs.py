"""Render jobs, render outputs, policy checks, and transactional outbox models."""
import uuid
from datetime import datetime

from sqlalchemy import CheckConstraint, ForeignKey, Index, SmallInteger, String
from sqlalchemy.orm import Mapped, mapped_column

from app.db.compat import JSONB_TYPE, TS_TYPE, UUID_TYPE
from app.db.models.base import Base, TimestampMixin, UUIDPrimaryKeyMixin


class RenderJob(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Idempotent render job source of truth. Workers claim safely with SKIP LOCKED."""

    __tablename__ = "render_jobs"
    business_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("businesses.id", name="fk_render_jobs_business_id"),
        nullable=False,
    )
    project_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("projects.id", name="fk_render_jobs_project_id"),
        nullable=False,
    )
    state: Mapped[str] = mapped_column(String(16), default="queued", server_default="queued", nullable=False)
    progress_pct: Mapped[int] = mapped_column(SmallInteger, default=0, server_default="0", nullable=False)
    stage: Mapped[str | None] = mapped_column(String(40), nullable=True)
    options_json: Mapped[dict] = mapped_column(JSONB_TYPE, default=dict, server_default="{}", nullable=False)
    idempotency_key: Mapped[str] = mapped_column(String(128), unique=True, nullable=False)
    attempt: Mapped[int] = mapped_column(SmallInteger, default=0, server_default="0", nullable=False)
    error_code: Mapped[str | None] = mapped_column(String(60), nullable=True)
    started_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    finished_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    __table_args__ = (
        CheckConstraint(
            "state IN ('queued', 'running', 'partial', 'done', 'failed', 'cancelled')",
            name="ck_render_jobs_state",
        ),
        CheckConstraint("progress_pct >= 0 AND progress_pct <= 100", name="ck_render_jobs_progress_pct"),
        CheckConstraint("attempt >= 0", name="ck_render_jobs_attempt"),
        Index("ix_render_jobs_state_created", "state", "created_at"),
        Index("ix_render_jobs_business_created", "business_id", "created_at"),
    )


class RenderOutput(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Per-output state for partial success and targeted retry."""

    __tablename__ = "render_outputs"
    business_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("businesses.id", name="fk_render_outputs_business_id"),
        nullable=False,
    )
    render_job_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("render_jobs.id", name="fk_render_outputs_render_job_id"),
        nullable=False,
    )
    kind: Mapped[str] = mapped_column(String(24), nullable=False)
    asset_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID_TYPE,
        ForeignKey("assets.id", name="fk_render_outputs_asset_id"),
        nullable=True,
    )
    state: Mapped[str] = mapped_column(String(16), default="queued", server_default="queued", nullable=False)
    error_code: Mapped[str | None] = mapped_column(String(60), nullable=True)
    __table_args__ = (
        CheckConstraint(
            "kind IN ('reel_mp4', 'square_mp4', 'cover_jpg', 'captions_srt', 'audio_mp3', 'lang_variant', 'hook_variant')",
            name="ck_render_outputs_kind",
        ),
        CheckConstraint(
            "state IN ('queued', 'running', 'partial', 'done', 'failed', 'cancelled')",
            name="ck_render_outputs_state",
        ),
        Index("ix_render_outputs_business_id", "business_id"),
        Index("ix_render_outputs_job_id", "render_job_id"),
    )


class PolicyCheck(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Pre-export Policy Shield check results."""

    __tablename__ = "policy_checks"
    business_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("businesses.id", name="fk_policy_checks_business_id"),
        nullable=False,
    )
    project_id: Mapped[uuid.UUID] = mapped_column(
        UUID_TYPE,
        ForeignKey("projects.id", name="fk_policy_checks_project_id"),
        nullable=False,
    )
    result: Mapped[str] = mapped_column(String(12), nullable=False)
    findings_json: Mapped[list] = mapped_column(JSONB_TYPE, default=list, server_default="[]", nullable=False)
    __table_args__ = (
        CheckConstraint("result IN ('clear', 'warn', 'block')", name="ck_policy_checks_result"),
        Index("ix_policy_checks_business_id", "business_id"),
        Index("ix_policy_checks_project_created", "project_id", "created_at"),
    )


class OutboxEvent(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Transactional outbox table guaranteeing at-least-once background dispatch."""

    __tablename__ = "outbox_events"
    business_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID_TYPE,
        ForeignKey("businesses.id", name="fk_outbox_events_business_id"),
        nullable=True,
    )
    topic: Mapped[str] = mapped_column(String(80), nullable=False)
    payload_json: Mapped[dict] = mapped_column(JSONB_TYPE, nullable=False)
    status: Mapped[str] = mapped_column(String(16), default="pending", server_default="pending", nullable=False)
    dispatched_at: Mapped[datetime | None] = mapped_column(TS_TYPE, nullable=True)
    __table_args__ = (
        CheckConstraint("status IN ('pending', 'dispatched', 'failed')", name="ck_outbox_events_status"),
        Index("ix_outbox_events_status_created", "status", "created_at"),
        Index("ix_outbox_events_business_id", "business_id"),
    )
