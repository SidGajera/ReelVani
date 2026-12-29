"""The ONLY file allowed to build URLs (PROMPT rule 1.4). Every other file calls these."""
from app.core.config import get_settings
from app.core.storage_key import validate_storage_key


def media_url(storage_key: str) -> str:
    validate_storage_key(storage_key)
    return f"{get_settings().media_base_url.rstrip('/')}/{storage_key}"


def site_url(path: str = "/") -> str:
    return f"{get_settings().site_url.rstrip('/')}/{path.lstrip('/')}"


def api_url(path: str = "/") -> str:
    return f"{get_settings().api_public_url.rstrip('/')}/{path.lstrip('/')}"


def admin_url(path: str = "/") -> str:
    return f"{get_settings().admin_url.rstrip('/')}/{path.lstrip('/')}"
