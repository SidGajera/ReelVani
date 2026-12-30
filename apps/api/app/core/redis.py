"""Async Redis connection pool shared across requests."""
from __future__ import annotations

from redis.asyncio import ConnectionPool, Redis

from app.core.config import get_settings

_pool: ConnectionPool | None = None
_client: Redis | None = None


def get_redis_pool() -> ConnectionPool:
    global _pool
    if _pool is None:
        s = get_settings()
        _pool = ConnectionPool.from_url(
            s.redis_url,
            max_connections=s.redis_max_connections,
            socket_timeout=s.redis_socket_timeout_seconds,
            socket_connect_timeout=s.redis_socket_timeout_seconds,
            decode_responses=True,
        )
    return _pool


def get_redis() -> Redis:
    global _client
    if _client is None:
        _client = Redis(connection_pool=get_redis_pool())
    return _client


async def ping_redis() -> bool:
    client = get_redis()
    result = await client.ping()
    return bool(result)


async def close_redis() -> None:
    global _pool, _client
    if _client is not None:
        await _client.aclose()
        _client = None
    if _pool is not None:
        await _pool.disconnect()
        _pool = None
