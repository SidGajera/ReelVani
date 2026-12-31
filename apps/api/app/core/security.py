"""Password hashing, JWT cookies, CSRF and TOTP helpers. Keep small, test heavily (Step 4)."""
import hashlib
import hmac
import secrets
import time

import jwt
import pyotp
from argon2 import PasswordHasher
from argon2.exceptions import VerifyMismatchError

from app.core.config import get_settings

_ph = PasswordHasher()  # argon2id by default


def hash_password(password: str) -> str:
    return _ph.hash(password)


def verify_password(password: str, hashed: str) -> bool:
    try:
        return _ph.verify(hashed, password)
    except VerifyMismatchError:
        return False


def hash_code(code: str) -> str:
    """Login codes are stored hashed (HMAC-SHA256), never in plain text."""
    return hmac.new(get_settings().jwt_secret.encode(), code.encode(), hashlib.sha256).hexdigest()


def verify_code_constant_time(code: str, expected_hash: str) -> bool:
    """Constant-time comparison for OTP code verification."""
    candidate = hash_code(code)
    return hmac.compare_digest(candidate, expected_hash)


def new_login_code() -> str:
    return f"{secrets.randbelow(1_000_000):06d}"


def new_refresh_token() -> str:
    """Generate a high-entropy opaque refresh token (stored hashed in DB)."""
    return secrets.token_urlsafe(48)


def hash_token(token: str) -> str:
    """Hash opaque refresh tokens with HMAC-SHA256 before DB storage or lookup."""
    return hmac.new(get_settings().jwt_secret.encode(), token.encode(), hashlib.sha256).hexdigest()


def create_access_token(
    subject: str,
    tenant_public_id: str = "",
    minutes: int | None = None,
    session_id: str | None = None,
) -> str:
    s = get_settings()
    ttl_minutes = minutes if minutes is not None else s.access_token_minutes
    now = int(time.time())
    payload: dict[str, object] = {
        "sub": subject,
        "tid": tenant_public_id,
        "typ": "access",
        "jti": secrets.token_hex(16),
        "iat": now,
        "exp": now + ttl_minutes * 60,
    }
    if session_id:
        payload["sid"] = session_id
    return jwt.encode(payload, s.jwt_secret, algorithm="HS256")


def decode_access_token(token: str) -> dict:
    return jwt.decode(token, get_settings().jwt_secret, algorithms=["HS256"])


def new_csrf_token() -> str:
    return secrets.token_urlsafe(32)


def csrf_matches(cookie_value: str, header_value: str) -> bool:
    return bool(cookie_value) and hmac.compare_digest(cookie_value, header_value)


def verify_totp(secret: str, code: str) -> bool:
    return pyotp.TOTP(secret).verify(code, valid_window=1)
