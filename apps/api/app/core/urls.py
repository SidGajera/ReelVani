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


def local_transfer_url(direction: str, token: str) -> str:
    """Build signed local-dev storage transfer URL (used only when STORAGE_DRIVER=local)."""
    return f"{get_settings().api_public_url.rstrip('/')}/local-storage/{direction}/{token}"


def share_link_url(token: str) -> str:
    """Build 7-day revocable share redirect URL (mints fresh <=15 min storage URL per view)."""
    return f"{get_settings().api_public_url.rstrip('/')}/share/{token}"
