"""Fair per-business round-robin render queue and queue-wait metrics."""
from __future__ import annotations

import math
import time
from collections import deque
from dataclasses import dataclass, field


@dataclass(frozen=True)
class QueuedRenderItem:
    job_id: str
    business_id: str
    enqueued_at: float


@dataclass
class QueueWaitMetrics:
    """Tracks queue wait time (dequeue - enqueue) for SLA monitoring (target p95 < 60s)."""

    _samples: deque[float] = field(default_factory=lambda: deque(maxlen=1000))
    last_wait_s: float = 0.0
    max_wait_s: float = 0.0
    total_count: int = 0

    def record(self, wait_seconds: float) -> None:
        clamped = max(0.0, wait_seconds)
        self._samples.append(clamped)
        self.last_wait_s = clamped
        self.max_wait_s = max(self.max_wait_s, clamped)
        self.total_count += 1

    def snapshot(self) -> dict[str, float | int]:
        if not self._samples:
            return {"count": 0, "avg_s": 0.0, "max_s": 0.0, "p95_s": 0.0, "last_s": 0.0}
        ordered = sorted(self._samples)
        idx = max(0, min(len(ordered) - 1, math.ceil(0.95 * len(ordered)) - 1))
        return {
            "count": self.total_count,
            "avg_s": round(sum(ordered) / len(ordered), 4),
            "max_s": round(self.max_wait_s, 4),
            "p95_s": round(ordered[idx], 4),
            "last_s": round(self.last_wait_s, 4),
        }


class FairRoundRobinQueue:
    """Round-robin scheduler per business so one heavy user cannot starve others."""

    def __init__(self, metrics: QueueWaitMetrics | None = None) -> None:
        self._business_order: deque[str] = deque()
        self._per_business: dict[str, deque[QueuedRenderItem]] = {}
        self.metrics = metrics or QueueWaitMetrics()

    def enqueue(self, job_id: str, business_id: str, *, now: float | None = None) -> None:
        ts = time.monotonic() if now is None else now
        q = self._per_business.get(business_id)
        if q is None:
            q = deque()
            self._per_business[business_id] = q
            self._business_order.append(business_id)
        q.append(QueuedRenderItem(job_id=job_id, business_id=business_id, enqueued_at=ts))

    def dequeue(self, *, now: float | None = None) -> QueuedRenderItem | None:
        if not self._business_order:
            return None
        ts = time.monotonic() if now is None else now
        biz = self._business_order.popleft()
        q = self._per_business[biz]
        item = q.popleft()
        if q:
            self._business_order.append(biz)
        else:
            del self._per_business[biz]
        self.metrics.record(ts - item.enqueued_at)
        return item

    def __len__(self) -> int:
        return sum(len(q) for q in self._per_business.values())
