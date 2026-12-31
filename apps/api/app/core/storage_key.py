"""Relative storage keys. The database stores ONLY these, never a domain or file bytes.

Supports both:
- Phase 1 canonical asset keys: `{business_id}/{asset_id}/{name}` (original, proxy.mp4, thumb.jpg, variants/...)
- Legacy scaffold layout: `tenants/<tenant_public_id>/<yyyy-mm>/<kind>/<asset_public_id>.<ext>`
"""
import re
import uuid

_ALLOWED = re.compile(r"^[a-z0-9_./-]{1,255}$")
_ALLOWED_EXT = {"mp4", "mov", "webm", "jpg", "jpeg", "png", "webp", "avif", "srt", "mp3", "wav", "json", "zip"}


class InvalidStorageKey(ValueError):
    pass


def validate_storage_key(key: str) -> str:
    if not _ALLOWED.match(key):
        raise InvalidStorageKey("storage_key has invalid characters or is too long")
    if key.startswith("/") or ".." in key or "//" in key:
        raise InvalidStorageKey("storage_key must be relative and must not contain .. or //")
    last = key.rsplit("/", 1)[-1]
    if "." in last:
        ext = last.rsplit(".", 1)[-1].lower()
        if ext not in _ALLOWED_EXT:
            raise InvalidStorageKey(f"extension .{ext} is not allowed")
    return key


def build_storage_key(tenant_public_id: str, yyyy_mm: str, kind: str, asset_public_id: str, ext: str) -> str:
    key = f"tenants/{tenant_public_id.lower()}/{yyyy_mm}/{kind}/{asset_public_id.lower()}.{ext.lower()}"
    return validate_storage_key(key)


def build_asset_key(business_id: uuid.UUID | str, asset_id: uuid.UUID | str, name: str = "original") -> str:
    """Build canonical Phase 1 key: {business_id}/{asset_id}/{name}."""
    biz = str(uuid.UUID(str(business_id)))
    aid = str(uuid.UUID(str(asset_id)))
    clean_name = name.lstrip("/")
    if clean_name not in ("original", "proxy.mp4", "thumb.jpg", "waveform.json") and not clean_name.startswith("variants/"):
        raise InvalidStorageKey(f"Unsupported asset key suffix: {clean_name}")
    return validate_storage_key(f"{biz}/{aid}/{clean_name}")


def build_variant_key(
    business_id: uuid.UUID | str,
    asset_id: uuid.UUID | str,
    digest12: str,
    width: int,
    ext: str,
) -> str:
    """Build immutable CDN-cacheable variant key for 64/128/256/320/640/1080 widths."""
    if width not in (64, 128, 256, 320, 640, 1080):
        raise InvalidStorageKey(f"Unsupported variant width: {width}")
    clean_ext = ext.lower().lstrip(".")
    if clean_ext not in ("webp", "avif", "jpg"):
        raise InvalidStorageKey(f"Unsupported variant ext: {clean_ext}")
    safe_digest = re.sub(r"[^a-f0-9]", "", digest12.lower())[:12] or "000000000000"
    return build_asset_key(business_id, asset_id, f"variants/{safe_digest}_{width}.{clean_ext}")


def belongs_to_tenant(key: str, tenant_public_id: str) -> bool:
    return key.startswith(f"tenants/{tenant_public_id.lower()}/") or key.startswith(f"{tenant_public_id.lower()}/")
