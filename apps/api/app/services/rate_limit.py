"""Redis-backed fixed-window rate limiter (per IP, per user, per phone, per endpoint)."""
from __future__ import annotations

import hashlib
from dataclasses import dataclass
from typing import Protocol

from redis.asyncio import Redis

from app.core.errors import AppError, ErrorCode


@dataclass(frozen=True)
class RateLimitRule:
    limit: int
    window_seconds: int


# Per-endpoint rate limit policies (keyed by normalized method + path prefix).
RATE_LIMIT_POLICIES: dict[str, RateLimitRule] = {
    "POST:/auth/otp/request": RateLimitRule(limit=20, window_seconds=3600),
    "POST:/auth/otp/verify": RateLimitRule(limit=30, window_seconds=900),
    "POST:/assets/uploads": RateLimitRule(limit=30, window_seconds=300),
    "POST:/webhooks/razorpay": RateLimitRule(limit=120, window_seconds=60),
    "POST:/billing/checkout": RateLimitRule(limit=15, window_seconds=300),
    "DEFAULT": RateLimitRule(limit=300, window_seconds=60),
}


class RateLimiter(Protocol):
    async def check_and_increment(self, bucket: str, limit: int, window_seconds: int) -> None:
        """Raise AppError(429) if bucket exceeds limit inside window_seconds."""


def hash_rate_key(value: str) -> str:
    """Hash phones/IPs/user IDs so Redis keys never store raw PII."""
    return hashlib.sha256(value.encode("utf-8")).hexdigest()[:24]


def resolve_rate_rule(method: str, path: str) -> tuple[str, RateLimitRule]:
    norm_path = path.removeprefix("/v1")
    if norm_path.endswith("/generate") and method.upper() == "POST":
        return "POST:/projects/generate", RateLimitRule(limit=20, window_seconds=300)
    key = f"{method.upper()}:{norm_path}"
    rule = RATE_LIMIT_POLICIES.get(key)
    if rule is not None:
        return key, rule
    return "DEFAULT", RATE_LIMIT_POLICIES["DEFAULT"]


def build_endpoint_rate_key(scope: str, identifier: str, endpoint_key: str) -> str:
    return f"ep:{scope}:{hash_rate_key(identifier)}:{hash_rate_key(endpoint_key)}"


class RedisRateLimiter:
    """Atomic Redis counter rate limiter with explicit TTLs."""

    def __init__(self, redis_client: Redis) -> None:
        self._redis = redis_client

    async def check_and_increment(self, bucket: str, limit: int, window_seconds: int) -> None:
        key = f"rl:{bucket}"
        count = int(await self._redis.incr(key))
        if count == 1:
            await self._redis.expire(key, window_seconds)
        if count > limit:
            ttl = int(await self._redis.ttl(key))
            retry_after = ttl if ttl > 0 else window_seconds
            raise AppError(
                429,
                ErrorCode.RATE_LIMITED.value,
                "Too many requests. Please wait a moment before trying again.",
                retry_after_seconds=retry_after,
            )


async def enforce_request_rate_limits(
    limiter: RateLimiter,
    *,
    method: str,
    path: str,
    ip: str,
    user_id: str | None = None,
) -> None:
    """Enforce per-IP, per-endpoint, and (when signed in) per-user Redis limits."""
    endpoint_key, rule = resolve_rate_rule(method, path)
    await limiter.check_and_increment(
        build_endpoint_rate_key("ip", ip or "unknown", endpoint_key),
        rule.limit,
        rule.window_seconds,
    )
    if user_id:
        await limiter.check_and_increment(
            build_endpoint_rate_key("user", user_id, endpoint_key),
            rule.limit,
            rule.window_seconds,
        )
