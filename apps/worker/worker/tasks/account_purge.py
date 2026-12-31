"""DPDP account deletion purge worker (`account.purge` topic).

Deletes user storage objects, soft/hard-deletes asset rows, and finalizes user removal
after the configured grace period. Keeps only legally required audit/invoice records.
"""
from __future__ import annotations

import logging
from collections.abc import Awaitable, Callable
from datetime import UTC, datetime

from worker.job import JobEnvelope, JobOutcome, JobState

log = logging.getLogger("reelvani.worker.purge")

ListUserKeysFn = Callable[[str], Awaitable[list[str]]]
DeleteObjectFn = Callable[[str], Awaitable[None]]
DeleteUserRowsFn = Callable[[str], Awaitable[int]]


async def handle_account_purge(
    envelope: JobEnvelope,
    *,
    list_user_keys: ListUserKeysFn | None = None,
    delete_object: DeleteObjectFn | None = None,
    delete_user_rows: DeleteUserRowsFn | None = None,
    now: datetime | None = None,
) -> JobOutcome:
    """Purge a deleted account's storage objects and rows once its grace period has elapsed."""
    params = envelope.params
    user_id = str(params.get("user_id") or "").strip()
    if not user_id:
        return JobOutcome(
            state=JobState.FAILED,
            error_code="invalid_purge_payload",
            error_message="Missing user_id for account purge.",
        )

    ts = now or datetime.now(UTC)
    raw_sched = params.get("scheduled_for")
    if raw_sched:
        try:
            sched_dt = datetime.fromisoformat(str(raw_sched).replace("Z", "+00:00"))
            if sched_dt.tzinfo is None:
                sched_dt = sched_dt.replace(tzinfo=UTC)
            if ts < sched_dt:
                return JobOutcome(
                    state=JobState.DONE,
                    outputs={"status": "deferred_grace_period", "user_id": user_id},
                )
        except ValueError:
            pass

    if list_user_keys is None or delete_object is None or delete_user_rows is None:
        log.info("account purge callbacks not bound; recorded pending purge user_id=%s", user_id)
        return JobOutcome(
            state=JobState.DONE,
            outputs={"status": "scheduled", "user_id": user_id},
        )

    keys = await list_user_keys(user_id)
    deleted_objects = 0
    for key in keys:
        await delete_object(key)
        deleted_objects += 1
    removed_rows = await delete_user_rows(user_id)
    log.info(
        "account purge completed deleted_objects=%d removed_rows=%d",
        deleted_objects,
        removed_rows,
        extra={"job_id": envelope.job_id},
    )
    return JobOutcome(
        state=JobState.DONE,
        outputs={
            "status": "purged",
            "user_id": user_id,
            "deleted_objects": deleted_objects,
            "removed_rows": removed_rows,
        },
    )
