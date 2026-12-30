"""Job state machine, envelope, retry backoff, and task protocol."""
from collections.abc import Awaitable, Callable
from dataclasses import dataclass, field
from enum import StrEnum
from typing import Any


class JobState(StrEnum):
    QUEUED = "queued"
    RUNNING = "running"
    PARTIAL = "partial"
    DONE = "done"
    FAILED = "failed"
    CANCELLED = "cancelled"


TERMINAL_STATES: frozenset[JobState] = frozenset(
    {JobState.DONE, JobState.FAILED, JobState.CANCELLED}
)

ALLOWED_TRANSITIONS: dict[JobState, frozenset[JobState]] = {
    JobState.QUEUED: frozenset({JobState.RUNNING, JobState.CANCELLED}),
    JobState.RUNNING: frozenset(
        {JobState.PARTIAL, JobState.DONE, JobState.FAILED, JobState.QUEUED, JobState.CANCELLED}
    ),
    JobState.PARTIAL: frozenset({JobState.QUEUED, JobState.RUNNING, JobState.DONE, JobState.FAILED, JobState.CANCELLED}),
    JobState.DONE: frozenset(),
    JobState.FAILED: frozenset({JobState.QUEUED}),  # manual retry only
    JobState.CANCELLED: frozenset(),
}


def can_transition(current: JobState, target: JobState) -> bool:
    return target in ALLOWED_TRANSITIONS[current]


def compute_backoff_seconds(attempt: int, base_seconds: float = 2.0, cap_seconds: float = 120.0) -> float:
    """Exponential backoff capped for retry scheduling (1-indexed attempt)."""
    safe_attempt = max(1, attempt)
    return min(cap_seconds, base_seconds * (2 ** (safe_attempt - 1)))


@dataclass(frozen=True)
class JobEnvelope:
    job_id: str
    tenant_id: str
    task: str
    idempotency_key: str
    request_id: str = "-"
    params: dict[str, Any] = field(default_factory=dict)
    attempt: int = 1
    max_attempts: int = 3
    timeout_seconds: int = 300


@dataclass(frozen=True)
class JobOutcome:
    state: JobState
    outputs: dict[str, Any] = field(default_factory=dict)
    error_code: str | None = None
    error_message: str | None = None


@dataclass(frozen=True)
class DeadLetterEntry:
    envelope: JobEnvelope
    error_code: str
    error_message: str
    attempts: int


TaskHandler = Callable[[JobEnvelope], Awaitable[JobOutcome]]
