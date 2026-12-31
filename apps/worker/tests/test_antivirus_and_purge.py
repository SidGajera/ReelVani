"""Step 13 worker tests: optional ClamAV hook and DPDP account purge handler."""
from __future__ import annotations

from datetime import UTC, datetime, timedelta
from pathlib import Path

import pytest

from worker.job import JobEnvelope, JobState
from worker.queues import QUEUE_MEDIA, route_topic_to_queue
from worker.tasks.account_purge import handle_account_purge
from worker.tasks.antivirus import scan_file_clamav


@pytest.mark.asyncio
async def test_clamav_skips_when_env_unset(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.delenv("CLAMAV_HOST", raising=False)
    sample = tmp_path / "clip.mp4"
    sample.write_bytes(b"clean-bytes")
    res = await scan_file_clamav(sample)
    assert res.status == "skipped" and res.skipped is True


@pytest.mark.asyncio
async def test_account_purge_defers_during_grace_and_purges_after() -> None:
    assert route_topic_to_queue("account.purge") == QUEUE_MEDIA
    now = datetime(2026, 12, 31, 12, 0, tzinfo=UTC)
    deleted_objs: list[str] = []
    purged_users: list[str] = []

    async def _list_keys(_uid: str) -> list[str]:
        return ["biz1/a1/original", "biz1/a1/export.mp4"]

    async def _del_obj(key: str) -> None:
        deleted_objs.append(key)

    async def _del_rows(uid: str) -> int:
        purged_users.append(uid)
        return 3

    # Still inside grace period -> defers cleanly.
    deferred = await handle_account_purge(
        JobEnvelope(
            "j-p1",
            "-",
            "account.purge",
            "k-p1",
            params={"user_id": "u-1", "scheduled_for": (now + timedelta(hours=24)).isoformat()},
        ),
        list_user_keys=_list_keys,
        delete_object=_del_obj,
        delete_user_rows=_del_rows,
        now=now,
    )
    assert deferred.state == JobState.DONE
    assert deferred.outputs["status"] == "deferred_grace_period"
    assert deleted_objs == [] and purged_users == []

    # Past grace period -> removes storage objects and rows.
    purged = await handle_account_purge(
        JobEnvelope(
            "j-p2",
            "-",
            "account.purge",
            "k-p2",
            params={"user_id": "u-1", "scheduled_for": (now - timedelta(minutes=1)).isoformat()},
        ),
        list_user_keys=_list_keys,
        delete_object=_del_obj,
        delete_user_rows=_del_rows,
        now=now,
    )
    assert purged.state == JobState.DONE
    assert purged.outputs["status"] == "purged"
    assert purged.outputs["deleted_objects"] == 2
    assert purged.outputs["removed_rows"] == 3
    assert len(deleted_objs) == 2 and purged_users == ["u-1"]
