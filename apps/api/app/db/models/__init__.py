"""Phase 1 SQLAlchemy 2 models package (22 tables, PostgreSQL 16+ portable)."""
from app.db.models.base import Base
from app.db.models.billing_ai_audit import (
    AiProviderSetting,
    AiRoute,
    AiUsage,
    AuditLog,
    Plan,
    PromptTemplate,
    Subscription,
    UsageEvent,
)
from app.db.models.business import BrandMemory, Business, BusinessMember
from app.db.models.jobs import OutboxEvent, PolicyCheck, RenderJob, RenderOutput
from app.db.models.media import Asset, MusicTrack, Project, ProjectAsset
from app.db.models.user import AdminUser, OtpCode, RefreshToken, User

TENANT_RLS_TABLES: tuple[str, ...] = (
    "businesses",
    "business_members",
    "brand_memory",
    "assets",
    "projects",
    "project_assets",
    "render_jobs",
    "render_outputs",
    "policy_checks",
    "subscriptions",
    "usage_events",
    "ai_usage",
    "audit_log",
    "outbox_events",
)

NON_TENANT_TABLES: tuple[str, ...] = (
    "users",
    "plans",
    "otp_codes",
    "refresh_tokens",
    "admin_users",
    "ai_routes",
    "ai_provider_settings",
    "prompt_templates",
    "music_tracks",
)

__all__ = [
    "AdminUser",
    "AiProviderSetting",
    "AiRoute",
    "AiUsage",
    "Asset",
    "AuditLog",
    "Base",
    "BrandMemory",
    "Business",
    "BusinessMember",
    "MusicTrack",
    "NON_TENANT_TABLES",
    "OtpCode",
    "OutboxEvent",
    "Plan",
    "PolicyCheck",
    "Project",
    "ProjectAsset",
    "PromptTemplate",
    "RefreshToken",
    "RenderJob",
    "RenderOutput",
    "Subscription",
    "TENANT_RLS_TABLES",
    "UsageEvent",
    "User",
]
