import pytest
from pydantic import ValidationError

from app.core.config import Settings


def test_dev_defaults_ok():
    s = Settings(app_env="development")
    assert s.cors_origins == ["http://localhost:3000"]
    assert s.async_database_url.startswith("postgresql+asyncpg://")


def test_rejects_sqlite_everywhere():
    with pytest.raises(ValidationError):
        Settings(app_env="development", database_url="sqlite:///local.db")


def test_production_rejects_localhost_and_http():
    with pytest.raises(ValidationError):
        Settings(app_env="production")  # default urls are localhost


def test_production_rejects_dev_secrets():
    with pytest.raises(ValidationError):
        Settings(app_env="production", site_url="https://reelvani.example", admin_url="https://reelvani.example/admin",
                 api_public_url="https://api.reelvani.example", api_internal_url="http://127.0.0.1:8000",
                 media_base_url="https://media.reelvani.example", db_ssl_required=True)


def test_production_accepts_real_values():
    s = Settings(app_env="production", site_url="https://reelvani.example", admin_url="https://reelvani.example/admin",
                 api_public_url="https://api.reelvani.example", api_internal_url="http://127.0.0.1:8000",
                 media_base_url="https://media.reelvani.example", db_ssl_required=True,
                 jwt_secret="x" * 32, csrf_secret="y" * 32)
    assert s.cors_origins == ["https://reelvani.example"]
