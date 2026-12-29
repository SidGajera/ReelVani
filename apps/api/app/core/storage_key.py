"""Relative storage keys. The database stores ONLY these, never a domain or file bytes.

Layout: tenants/<tenant_public_id>/<yyyy-mm>/<kind>/<asset_public_id>.<ext>
The tenant prefix is what makes cross tenant file access easy to detect and test.
"""
import re

_ALLOWED = re.compile(r"^[a-z0-9_./-]{1,255}$")
_ALLOWED_EXT = {"mp4", "mov", "jpg", "jpeg", "png", "srt", "mp3", "wav", "json"}


class InvalidStorageKey(ValueError):
    pass


def validate_storage_key(key: str) -> str:
    if not _ALLOWED.match(key):
        raise InvalidStorageKey("storage_key has characters outside a-z 0-9 _ . / - or is too long")
    if key.startswith("/") or ".." in key or "//" in key:
        raise InvalidStorageKey("storage_key must be relative and must not contain .. or //")
    ext = key.rsplit(".", 1)[-1]
    if ext not in _ALLOWED_EXT:
        raise InvalidStorageKey(f"extension .{ext} is not allowed")
    return key


def build_storage_key(tenant_public_id: str, yyyy_mm: str, kind: str, asset_public_id: str, ext: str) -> str:
    key = f"tenants/{tenant_public_id.lower()}/{yyyy_mm}/{kind}/{asset_public_id.lower()}.{ext.lower()}"
    return validate_storage_key(key)


def belongs_to_tenant(key: str, tenant_public_id: str) -> bool:
    return key.startswith(f"tenants/{tenant_public_id.lower()}/")
