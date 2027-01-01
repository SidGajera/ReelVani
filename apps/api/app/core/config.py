"""Single Pydantic Settings class for the API (PROMPT rule 1.4).

Reads env vars and repo-root `.env` files. Fails fast on invalid staging/production config.
No hard-coded secret values live in this file.
"""
from functools import lru_cache
from pathlib import Path
from typing import Literal
from urllib.parse import urlparse

from pydantic import AliasChoices, Field, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

_ROOT = Path(__file__).resolve().parents[4]  # repo root, so .env works from any folder
_LOCAL_HOSTS = {"localhost", "127.0.0.1", "::1", "0.0.0.0"}  # noqa: S104


def _is_placeholder_secret(value: str) -> bool:
    lowered = value.strip().lower()
    return (
        len(lowered) < 16
        or lowered.startswith("dev-only")
        or lowered.startswith("change-me")
        or lowered.startswith("change_me")
    )


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=(_ROOT / ".env", _ROOT / ".env.local"),
        extra="ignore",
    )

    app_env: Literal["local", "development", "staging", "production", "test"] = "development"
    log_level: Literal["DEBUG", "INFO", "WARNING", "ERROR"] = "INFO"

    # Public and internal URLs (only config.py and urls.py handle URLs)
    site_url: str = "http://localhost:3000"
    admin_url: str = "http://localhost:3000/admin"
    api_public_url: str = "http://localhost:8000"
    api_internal_url: str = "http://localhost:8000"
    media_base_url: str = "http://localhost:8080"

    # Database (PostgreSQL 16+ UTF8, TIMESTAMPTZ UTC, JSONB, RLS) and pool sizing
    database_url: str = "postgresql+asyncpg://reelvani_app@localhost:5432/reelvani"
    database_url_admin: str = ""
    migration_database_url: str = ""
    worker_database_url: str = ""
    async_database_url_override: str = Field(default="", alias="ASYNC_DATABASE_URL")
    db_ssl_required: bool = Field(
        default=False,
        validation_alias=AliasChoices("db_ssl_required", "DB_SSL_REQUIRED", "POSTGRES_SSL_REQUIRED"),
    )
    db_pool_size: int = Field(default=10, ge=1, le=200)
    db_max_overflow: int = Field(default=20, ge=0, le=200)
    db_pool_recycle: int = Field(default=1800, ge=60, le=86400)
    db_pool_pre_ping: bool = True
    db_pool_timeout: int = Field(default=30, ge=1, le=120)

    # Redis queue and cache pool
    redis_url: str = "redis://127.0.0.1:6379/0"
    redis_max_connections: int = Field(default=50, ge=1, le=1000)
    redis_socket_timeout_seconds: float = Field(default=2.0, gt=0.1, le=30.0)

    # Job queue caps and retries (Step 6: arq with media / asr / render queues)
    worker_max_jobs_per_business: int = Field(default=1, ge=1, le=20)
    worker_max_queued_jobs_per_business: int = Field(default=5, ge=1, le=50)
    worker_global_max_queued_jobs: int = Field(default=100, ge=10, le=5000)
    worker_global_max_running_jobs: int = Field(default=20, ge=1, le=500)
    job_max_attempts: int = Field(default=3, ge=1, le=10)
    queue_media_name: str = "media"
    queue_asr_name: str = "asr"
    queue_render_name: str = "render"

    # Outbound HTTP and timing budgets
    http_timeout_seconds: float = Field(default=10.0, gt=0.5, le=120.0)
    slow_request_threshold_ms: int = Field(default=500, ge=50, le=60000)

    # Storage adapter (local in dev, s3/Garage on VPS, Cloudflare R2 later via env only)
    storage_driver: Literal["local", "s3"] = "local"
    media_root: str = "../../media-storage"
    s3_bucket: str = ""
    s3_endpoint_url: str = ""
    s3_region: str = "garage"
    s3_access_key_id: str = Field(default="", validation_alias=AliasChoices("s3_access_key_id", "AWS_ACCESS_KEY_ID"))
    s3_secret_access_key: str = Field(default="", validation_alias=AliasChoices("s3_secret_access_key", "AWS_SECRET_ACCESS_KEY"))
    signed_url_ttl_seconds: int = Field(default=900, ge=60, le=900)  # max 15 minutes
    disk_warn_pct: float = Field(default=70.0, ge=10.0, le=95.0)
    disk_reject_pct: float = Field(default=85.0, ge=20.0, le=99.0)

    # Secrets (env only, never hard-coded)
    jwt_secret: str = Field(default="")
    csrf_secret: str = Field(default="")
    cookie_domain: str = ""

    # Phone OTP, JWT, and refresh token settings (Step 3)
    access_token_minutes: int = Field(default=15, ge=5, le=60)
    refresh_token_days: int = Field(default=30, ge=1, le=90)
    otp_ttl_seconds: int = Field(default=300, ge=60, le=600)
    otp_max_attempts: int = Field(default=5, ge=3, le=10)
    otp_resend_cooldown_seconds: int = Field(default=30, ge=10, le=300)
    otp_phone_limit_per_hour: int = Field(default=5, ge=1, le=50)
    otp_ip_limit_per_hour: int = Field(default=20, ge=1, le=200)

    # SMS providers (selected by env, executed only in worker via outbox)
    sms_provider: Literal["console", "msg91", "twilio"] = "console"
    sms_fallback_provider: Literal["", "console", "msg91", "twilio"] = ""
    sms_timeout_seconds: float = Field(default=5.0, gt=0.5, le=30.0)
    msg91_auth_key: str = ""
    msg91_template_id: str = ""
    msg91_sender_id: str = ""
    msg91_api_url: str = "https://control.msg91.com/api/v5/otp"
    twilio_account_sid: str = ""
    twilio_auth_token: str = ""
    twilio_from_number: str = ""
    twilio_api_base_url: str = "https://api.twilio.com/2010-04-01"

    # Upload limits (Step 5: max 500 MB, max 3 minutes for source video)
    max_upload_bytes: int = 500 * 1024 * 1024
    max_image_upload_bytes: int = 10 * 1024 * 1024
    max_clip_seconds: int = 180
    upload_part_size_bytes: int = Field(default=10 * 1024 * 1024, ge=5 * 1024 * 1024, le=100 * 1024 * 1024)
    list_image_max_bytes: int = 150 * 1024

    # AI Gateway settings (keys ONLY in env file with mode 600, never DB/browser/git)
    ai_global_enabled: bool = True
    ai_call_timeout_seconds: float = Field(default=20.0, gt=1.0, le=60.0)
    ai_cache_ttl_seconds: int = Field(default=86400, ge=60, le=604800)
    ai_global_monthly_cap_micro: int = Field(default=500_000_000, ge=0)  # $500 in micro-USD
    ai_business_daily_budget_micro: int = Field(default=500_000, ge=0)
    ai_business_monthly_budget_micro: int = Field(default=10_000_000, ge=0)
    openai_api_key: str = ""
    gemini_api_key: str = ""
    anthropic_api_key: str = ""
    openai_api_base_url: str = "https://api.openai.com/v1"
    gemini_api_base_url: str = "https://generativelanguage.googleapis.com/v1beta"
    anthropic_api_base_url: str = "https://api.anthropic.com/v1"

    # TTS voiceover provider (Zero-AI Face Lock: narration only, never cloning)
    tts_provider: Literal["none", "openai"] = "none"
    tts_timeout_seconds: float = Field(default=15.0, gt=1.0, le=60.0)

    # Render worker resource limits (Step 9: thread cap, timeout, memory cap)
    render_job_timeout_seconds: int = Field(default=180, ge=15, le=900)
    render_memory_limit_mb: int = Field(default=1024, ge=256, le=8192)
    render_ffmpeg_threads: int = Field(default=2, ge=1, le=16)
    render_scratch_root: str = ""

    # Optional antivirus scan hook on uploads (ClamAV TCP INSTREAM; empty disables)
    clamav_host: str = ""
    clamav_port: int = Field(default=3310, ge=1, le=65535)

    # Mobile API config, account deletion grace, and FCM push (env only, never in DB/git)
    min_app_version: str = "1.0.0"
    latest_app_version: str = "1.0.0"
    app_update_url: str = "https://reelvani.example/update"
    app_maintenance: bool = False
    app_maintenance_message: str = ""
    account_delete_grace_hours: int = Field(default=72, ge=1, le=720)
    fcm_service_account_file: str = ""

    # Billing and observability (feature flag off during pilot; placeholder prices from env only)
    billing_enabled: bool = False
    billing_cache_ttl_seconds: int = Field(default=300, ge=30, le=3600)
    studio_price_paise_placeholder: int = Field(default=0, ge=0)
    razorpay_plan_studio_id: str = ""
    razorpay_api_base_url: str = "https://api.razorpay.com/v1"
    razorpay_key_id: str = ""
    razorpay_key_secret: str = ""
    razorpay_webhook_secret: str = ""
    sentry_dsn: str = ""

    @property
    def cors_origins(self) -> list[str]:
        """Exact origins only, derived from SITE_URL and ADMIN_URL. No wildcards."""
        origins = {_origin(self.site_url), _origin(self.admin_url)}
        return sorted(origins)

    @property
    def async_database_url(self) -> str:
        """Async SQLAlchemy URL (postgresql+asyncpg://) derived from DATABASE_URL."""
        raw = self.async_database_url_override or self.database_url
        if raw.startswith("postgresql+asyncpg://"):
            return raw
        if raw.startswith("postgresql+psycopg://"):
            return raw.replace("postgresql+psycopg://", "postgresql+asyncpg://", 1)
        if raw.startswith("postgresql://"):
            return raw.replace("postgresql://", "postgresql+asyncpg://", 1)
        if raw.startswith("postgres://"):
            return raw.replace("postgres://", "postgresql+asyncpg://", 1)
        return raw

    @property
    def async_admin_database_url(self) -> str:
        """Separate async pool URL for /admin-api (DATABASE_URL_ADMIN, never shared with reelvani_app)."""
        raw = self.database_url_admin or self.async_database_url_override or self.database_url
        if raw.startswith("postgresql+asyncpg://"):
            return raw
        if raw.startswith("postgresql+psycopg://"):
            return raw.replace("postgresql+psycopg://", "postgresql+asyncpg://", 1)
        if raw.startswith("postgresql://"):
            return raw.replace("postgresql://", "postgresql+asyncpg://", 1)
        if raw.startswith("postgres://"):
            return raw.replace("postgres://", "postgresql+asyncpg://", 1)
        return raw

    @property
    def sync_database_url(self) -> str:
        """Sync SQLAlchemy URL (postgresql+psycopg://) for Alembic or CLI scripts."""
        return _to_psycopg_url(self.database_url)

    @property
    def migration_sync_database_url(self) -> str:
        """Sync Alembic URL using MIGRATION_DATABASE_URL (reelvani_owner) when set."""
        return _to_psycopg_url(self.migration_database_url or self.database_url)

    @property
    def resolved_media_root(self) -> Path:
        """Resolve local media storage root relative to apps/api when not absolute."""
        raw = Path(self.media_root)
        if raw.is_absolute():
            return raw
        api_root = Path(__file__).resolve().parents[2]
        return (api_root / raw).resolve()

    @model_validator(mode="after")
    def _production_rules(self) -> "Settings":
        if "sqlite" in self.database_url.lower() or "sqlite" in self.async_database_url_override.lower():
            raise ValueError("SQLite is forbidden everywhere; use PostgreSQL 16+")
        if self.app_env in ("staging", "production"):
            for name in (
                "site_url",
                "admin_url",
                "api_public_url",
                "api_internal_url",
                "media_base_url",
            ):
                value = getattr(self, name)
                parsed = urlparse(value)
                if not value:
                    raise ValueError(f"{name} is required in {self.app_env}")
                if parsed.hostname in _LOCAL_HOSTS and name != "api_internal_url":
                    raise ValueError(f"{name} must not point to localhost in {self.app_env}")
                if parsed.scheme != "https" and name != "api_internal_url":
                    raise ValueError(f"{name} must be https in {self.app_env}")
            if _is_placeholder_secret(self.jwt_secret) or _is_placeholder_secret(self.csrf_secret):
                raise ValueError(
                    "JWT_SECRET and CSRF_SECRET must be real secrets (min 16 chars) in "
                    + self.app_env
                )
            if not self.db_ssl_required and "localhost" not in self.database_url and "127.0.0.1" not in self.database_url:
                raise ValueError("DB_SSL_REQUIRED must be true for a remote database")
            redis_parsed = urlparse(self.redis_url)
            if redis_parsed.scheme not in ("redis", "rediss") or not redis_parsed.hostname:
                raise ValueError(f"REDIS_URL must be a valid redis(s) URL in {self.app_env}")
            if self.storage_driver == "s3" and not self.s3_bucket:
                raise ValueError(f"S3_BUCKET is required when STORAGE_DRIVER=s3 in {self.app_env}")
        return self


def _to_psycopg_url(raw: str) -> str:
    if raw.startswith("postgresql+psycopg://"):
        return raw
    if raw.startswith("postgresql+asyncpg://"):
        return raw.replace("postgresql+asyncpg://", "postgresql+psycopg://", 1)
    if raw.startswith("postgresql://"):
        return raw.replace("postgresql://", "postgresql+psycopg://", 1)
    if raw.startswith("postgres://"):
        return raw.replace("postgres://", "postgresql+psycopg://", 1)
    return raw


def _origin(url: str) -> str:
    p = urlparse(url)
    return f"{p.scheme}://{p.netloc}"


@lru_cache
def get_settings() -> Settings:
    return Settings()
