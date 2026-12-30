"""Redis-backed fixed-window rate limiter for OTP endpoints (per phone and per IP)."""
from __future__ import annotations

import hashlib
from typing import Protocol

from redis.asyncio import Redis

from app.core.errors import AppError


class RateLimiter(Protocol):
    async def check_and_increment(self, bucket: str, limit: int, window_seconds: int) -> None:
        """Raise AppError(429) if bucket exceeds limit inside window_seconds."""


def hash_rate_key(value: str) -> str:
    """Hash phones/IPs so Redis keys never store raw PII."""
    return hashlib.sha256(value.encode("utf-8")).hexdigest()[:24]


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
                "rate_limited",
                "Too many code requests. Please wait before trying again.",
                retry_after_seconds=retry_after,
            )
