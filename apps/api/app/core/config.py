"""The ONLY file that reads URL and secret environment variables (see PROMPT rule 1.4).

Fails fast at boot. In production every URL must exist, be https and not point to localhost.
"""
from functools import lru_cache
from pathlib import Path
from typing import Literal
from urllib.parse import urlparse

from pydantic import Field, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

_ROOT = Path(__file__).resolve().parents[4]  # repo root, so .env works from any folder
_LOCAL_HOSTS = {"localhost", "127.0.0.1", "::1", "0.0.0.0"}  # noqa: S104


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=(_ROOT / ".env", _ROOT / ".env.local"), extra="ignore")

    app_env: Literal["development", "staging", "production", "test"] = "development"

    site_url: str = "http://localhost:3000"
    admin_url: str = "http://localhost:3000/admin"
    api_public_url: str = "http://localhost:8000"
    api_internal_url: str = "http://localhost:8000"
    media_base_url: str = "http://localhost:8080"

    database_url: str = "mysql+pymysql://reelvani:reelvani@localhost:3306/reelvani?charset=utf8mb4"
    mysql_ssl_required: bool = False

    storage_driver: Literal["local", "s3"] = "local"
    media_root: str = "../../media-storage"
    s3_bucket: str = ""
    s3_endpoint_url: str = ""

    jwt_secret: str = Field(default="dev-only-change-me", min_length=16)
    csrf_secret: str = Field(default="dev-only-change-me-too", min_length=16)
    cookie_domain: str = ""

    max_upload_bytes: int = 200 * 1024 * 1024
    max_clip_seconds: int = 90

    razorpay_key_id: str = ""
    razorpay_key_secret: str = ""
    razorpay_webhook_secret: str = ""

    sentry_dsn: str = ""

    @property
    def cors_origins(self) -> list[str]:
        """Exact origins only, derived from SITE_URL and ADMIN_URL. No wildcards."""
        origins = {_origin(self.site_url), _origin(self.admin_url)}
        return sorted(origins)

    @model_validator(mode="after")
    def _production_rules(self) -> "Settings":
        if self.app_env in ("staging", "production"):
            for name in ("site_url", "admin_url", "api_public_url", "api_internal_url", "media_base_url"):
                value = getattr(self, name)
                parsed = urlparse(value)
                if not value:
                    raise ValueError(f"{name} is required in {self.app_env}")
                if parsed.hostname in _LOCAL_HOSTS and name != "api_internal_url":
                    raise ValueError(f"{name} must not point to localhost in {self.app_env}")
                if parsed.scheme != "https" and name != "api_internal_url":
                    raise ValueError(f"{name} must be https in {self.app_env}")
            if self.jwt_secret.startswith("dev-only") or self.csrf_secret.startswith("dev-only"):
                raise ValueError("JWT_SECRET and CSRF_SECRET must be real secrets in " + self.app_env)
            if not self.mysql_ssl_required and "localhost" not in self.database_url:
                raise ValueError("MYSQL_SSL_REQUIRED must be true for a remote database")
        return self


def _origin(url: str) -> str:
    p = urlparse(url)
    return f"{p.scheme}://{p.netloc}"


@lru_cache
def get_settings() -> Settings:
    return Settings()
