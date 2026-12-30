"""Per-provider circuit breaker: open after 5 failures in 60 s, retry after 60 s."""
from __future__ import annotations

import time
from collections import deque


class CircuitBreaker:
    def __init__(
        self,
        *,
        failure_threshold: int = 5,
        window_seconds: float = 60.0,
        recovery_seconds: float = 60.0,
    ) -> None:
        self._failure_threshold = failure_threshold
        self._window_seconds = window_seconds
        self._recovery_seconds = recovery_seconds
        self._failures: dict[str, deque[float]] = {}
        self._open_until: dict[str, float] = {}

    def is_open(self, provider: str, *, now: float | None = None) -> bool:
        ts = now if now is not None else time.monotonic()
        open_until = self._open_until.get(provider)
        if open_until is None:
            return False
        if ts >= open_until:
            # Half-open: allow one retry after recovery window.
            self._open_until.pop(provider, None)
            self._failures.pop(provider, None)
            return False
        return True

    def record_failure(self, provider: str, *, now: float | None = None) -> bool:
        """Record failure and return True if the breaker just opened."""
        ts = now if now is not None else time.monotonic()
        bucket = self._failures.setdefault(provider, deque())
        bucket.append(ts)
        cutoff = ts - self._window_seconds
        while bucket and bucket[0] < cutoff:
            bucket.popleft()
        if len(bucket) >= self._failure_threshold:
            self._open_until[provider] = ts + self._recovery_seconds
            return True
        return False

    def record_success(self, provider: str) -> None:
        self._failures.pop(provider, None)
        self._open_until.pop(provider, None)
