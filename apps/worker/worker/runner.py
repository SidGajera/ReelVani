"""Idempotent task runner with bounded retries, timeouts, and dead-letter queue hook."""
import asyncio
import logging
import time
from collections.abc import Awaitable, Callable

from worker.job import (
    DeadLetterEntry,
    JobEnvelope,
    JobOutcome,
    JobState,
    TaskHandler,
    can_transition,
)

log = logging.getLogger("reelvani.worker")

StateReporter = Callable[[str, JobState, int], Awaitable[None]]
IdempotencyCheck = Callable[[str], Awaitable[bool]]
IdempotencyMark = Callable[[str, JobOutcome], Awaitable[None]]
DeadLetterSink = Callable[[DeadLetterEntry], Awaitable[None]]


class WorkerRunner:
    """Executes registered tasks with idempotency, retry backoff, and DLQ handling."""

    def __init__(
        self,
        *,
        state_reporter: StateReporter | None = None,
        is_completed: IdempotencyCheck | None = None,
        mark_completed: IdempotencyMark | None = None,
        dead_letter_sink: DeadLetterSink | None = None,
        sleep_fn: Callable[[float], Awaitable[None]] = asyncio.sleep,
        retry_base_seconds: float = 0.01,
    ) -> None:
        self._tasks: dict[str, TaskHandler] = {}
        self._state_reporter = state_reporter
        self._is_completed = is_completed
        self._mark_completed = mark_completed
        self._dead_letter_sink = dead_letter_sink
        self._sleep_fn = sleep_fn
        self._retry_base_seconds = retry_base_seconds

    def register(self, name: str, handler: TaskHandler) -> None:
        if name in self._tasks:
            raise ValueError(f"Task already registered: {name}")
        self._tasks[name] = handler

    @property
    def registered_tasks(self) -> tuple[str, ...]:
        return tuple(sorted(self._tasks))

    async def _report(self, envelope: JobEnvelope, current: JobState, target: JobState, attempt: int) -> JobState:
        if not can_transition(current, target):
            raise ValueError(f"Invalid job state transition: {current} -> {target}")
        if self._state_reporter is not None:
            await self._state_reporter(envelope.job_id, target, attempt)
        return target

    async def run(self, envelope: JobEnvelope) -> JobOutcome:
        if self._is_completed is not None and await self._is_completed(envelope.idempotency_key):
            log.info(
                "skipping duplicate job",
                extra={
                    "request_id": envelope.request_id,
                    "job_id": envelope.job_id,
                    "tenant_id": envelope.tenant_id,
                    "task": envelope.task,
                    "state": JobState.DONE,
                },
            )
            return JobOutcome(state=JobState.DONE)

        handler = self._tasks.get(envelope.task)
        if handler is None:
            outcome = JobOutcome(
                state=JobState.FAILED,
                error_code="unknown_task",
                error_message=f"No task registered for {envelope.task}",
            )
            if self._dead_letter_sink is not None:
                await self._dead_letter_sink(
                    DeadLetterEntry(
                        envelope=envelope,
                        error_code=outcome.error_code or "unknown_task",
                        error_message=outcome.error_message or "",
                        attempts=0,
                    )
                )
            return outcome

        state = JobState.QUEUED
        last_error = ""
        last_code = "task_error"

        for attempt in range(envelope.attempt, envelope.max_attempts + 1):
            state = await self._report(envelope, state, JobState.RUNNING, attempt)
            start = time.perf_counter()
            try:
                outcome = await asyncio.wait_for(handler(envelope), timeout=envelope.timeout_seconds)
                duration_ms = round((time.perf_counter() - start) * 1000, 2)
                state = await self._report(envelope, state, outcome.state, attempt)
                log.info(
                    "job attempt finished",
                    extra={
                        "request_id": envelope.request_id,
                        "job_id": envelope.job_id,
                        "tenant_id": envelope.tenant_id,
                        "task": envelope.task,
                        "attempt": attempt,
                        "state": state,
                        "duration_ms": duration_ms,
                    },
                )
                if outcome.state in (JobState.DONE, JobState.PARTIAL, JobState.CANCELLED):
                    if self._mark_completed is not None and outcome.state == JobState.DONE:
                        await self._mark_completed(envelope.idempotency_key, outcome)
                    return outcome
                last_code = outcome.error_code or "task_failed"
                last_error = outcome.error_message or "Task returned failed state"
            except TimeoutError:
                last_code = "timeout"
                last_error = f"Task timed out after {envelope.timeout_seconds}s"
            except Exception as exc:  # noqa: BLE001
                last_code = "unhandled_exception"
                last_error = type(exc).__name__

            log.warning(
                "job attempt failed",
                extra={
                    "request_id": envelope.request_id,
                    "job_id": envelope.job_id,
                    "tenant_id": envelope.tenant_id,
                    "task": envelope.task,
                    "attempt": attempt,
                    "state": state,
                },
            )
            if attempt < envelope.max_attempts:
                if state == JobState.RUNNING:
                    state = await self._report(envelope, state, JobState.QUEUED, attempt)
                await self._sleep_fn(self._retry_base_seconds * (2 ** (attempt - 1)))

        if state != JobState.FAILED:
            state = await self._report(envelope, state, JobState.FAILED, envelope.max_attempts)
        final = JobOutcome(state=state, error_code=last_code, error_message=last_error)
        if self._dead_letter_sink is not None:
            await self._dead_letter_sink(
                DeadLetterEntry(
                    envelope=envelope,
                    error_code=last_code,
                    error_message=last_error,
                    attempts=envelope.max_attempts,
                )
            )
        return final
