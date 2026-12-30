import json
import logging

from worker.job import DeadLetterEntry, JobEnvelope, JobOutcome, JobState, can_transition
from worker.logging import WorkerJsonFormatter
from worker.runner import WorkerRunner
from worker.tasks import build_default_runner


def test_default_tasks_registered() -> None:
    runner = build_default_runner()
    assert runner.registered_tasks == ("analyze", "render", "thumbnail", "transcribe")


def test_state_transitions() -> None:
    assert can_transition(JobState.QUEUED, JobState.RUNNING)
    assert can_transition(JobState.RUNNING, JobState.PARTIAL)
    assert can_transition(JobState.RUNNING, JobState.CANCELLED)
    assert not can_transition(JobState.DONE, JobState.RUNNING)
    assert not can_transition(JobState.CANCELLED, JobState.QUEUED)


async def test_idempotent_skip() -> None:
    calls = 0

    async def handler(_env: JobEnvelope) -> JobOutcome:
        nonlocal calls
        calls += 1
        return JobOutcome(state=JobState.DONE)

    runner = WorkerRunner(is_completed=lambda _key: _async_true())
    runner.register("render", handler)
    outcome = await runner.run(
        JobEnvelope(job_id="01TESTJOB", tenant_id="01TENANT", task="render", idempotency_key="k1")
    )
    assert outcome.state == JobState.DONE
    assert calls == 0


async def test_retries_then_dead_letter() -> None:
    attempts = 0
    dead_letters: list[DeadLetterEntry] = []
    states: list[JobState] = []

    async def flaky(_env: JobEnvelope) -> JobOutcome:
        nonlocal attempts
        attempts += 1
        raise RuntimeError("boom")

    async def report(_job_id: str, state: JobState, _attempt: int) -> None:
        states.append(state)

    async def dlq(entry: DeadLetterEntry) -> None:
        dead_letters.append(entry)

    async def no_sleep(_seconds: float) -> None:
        return None

    runner = WorkerRunner(state_reporter=report, dead_letter_sink=dlq, sleep_fn=no_sleep)
    runner.register("transcribe", flaky)
    outcome = await runner.run(
        JobEnvelope(
            job_id="01TESTJOB",
            tenant_id="01TENANT",
            task="transcribe",
            idempotency_key="k2",
            max_attempts=3,
        )
    )
    assert outcome.state == JobState.FAILED
    assert outcome.error_code == "unhandled_exception"
    assert attempts == 3
    assert len(dead_letters) == 1
    assert dead_letters[0].attempts == 3
    assert states[-1] == JobState.FAILED


def test_worker_json_formatter_includes_request_id() -> None:
    formatter = WorkerJsonFormatter()
    record = logging.LogRecord(
        name="reelvani.worker",
        level=logging.INFO,
        pathname=__file__,
        lineno=1,
        msg="job started",
        args=(),
        exc_info=None,
    )
    record.request_id = "req-123"
    record.job_id = "job-456"
    parsed = json.loads(formatter.format(record))
    assert parsed["request_id"] == "req-123"
    assert parsed["job_id"] == "job-456"
    assert parsed["message"] == "job started"


async def _async_true() -> bool:
    return True
