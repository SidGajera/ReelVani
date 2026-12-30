"""Shared outbound HTTP client factory with explicit timeouts and safe retries."""
import asyncio
import random
from collections.abc import Awaitable, Callable
from typing import TypeVar

import httpx

from app.core.config import get_settings

T = TypeVar("T")


def build_timeout(seconds: float | None = None) -> httpx.Timeout:
    s = get_settings()
    total = seconds if seconds is not None else s.http_timeout_seconds
    return httpx.Timeout(
        connect=min(5.0, total),
        read=total,
        write=total,
        pool=min(5.0, total),
    )


def create_async_http_client(timeout_seconds: float | None = None) -> httpx.AsyncClient:
    """Create an async httpx client that always enforces connect/read/write/pool timeouts."""
    return httpx.AsyncClient(
        timeout=build_timeout(timeout_seconds),
        follow_redirects=False,
        limits=httpx.Limits(max_connections=50, max_keepalive_connections=20),
    )


async def with_retry(
    operation: Callable[[], Awaitable[T]],
    *,
    max_attempts: int = 3,
    base_delay_seconds: float = 0.2,
    retry_exceptions: tuple[type[Exception], ...] = (httpx.TimeoutException, httpx.TransportError),
) -> T:
    """Retry a transient async external call with exponential backoff and jitter."""
    last_exc: Exception | None = None
    for attempt in range(1, max_attempts + 1):
        try:
            return await operation()
        except retry_exceptions as exc:
            last_exc = exc
            if attempt >= max_attempts:
                break
            delay = base_delay_seconds * (2 ** (attempt - 1)) + random.uniform(0.0, 0.05)  # noqa: S311
            await asyncio.sleep(delay)
    if last_exc is not None:
        raise last_exc
    raise RuntimeError("with_retry exhausted without raising")
