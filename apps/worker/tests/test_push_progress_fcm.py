"""Tests for 3b FCM progress pushes: throttling, collapse_key, priority, data-only, opt-out."""
from __future__ import annotations

import json
from pathlib import Path
from typing import Any

import pytest

from worker.tasks.push_notify import (
    ProgressPushThrottler,
    send_render_progress_push,
    send_render_status_push,
)


def _write_fake_sa(tmp_path: Path) -> str:
    sa = tmp_path / "fcm-sa.json"
    sa.write_text(json.dumps({"project_id": "reelvani-test"}), encoding="utf-8")
    return str(sa)


@pytest.mark.asyncio
async def test_progress_push_data_only_collapse_key_normal_priority_and_throttling(tmp_path: Path) -> None:
    sa_file = _write_fake_sa(tmp_path)
    sent_payloads: list[dict[str, Any]] = []
    throttler = ProgressPushThrottler(min_interval_seconds=10.0)

    async def _fake_send(_url: str, payload: dict[str, Any], _headers: dict[str, str]) -> tuple[int, dict[str, Any]]:
        sent_payloads.append(payload)
        return 200, {"name": "msg-1"}

    # t=0 stage=downloading -> SENT
    r1 = await send_render_progress_push(
        tokens=["tok1"],
        job_id="job-99",
        project_id="proj-1",
        percent=10,
        stage="downloading_sources",
        outputs_done=0,
        outputs_total=3,
        throttler=throttler,
        now=0.0,
        service_account_file=sa_file,
        send_http_fn=_fake_send,
    )
    assert r1 == {"skipped": False, "sent": 1, "removed": 0}
    msg = sent_payloads[0]["message"]
    assert "notification" not in msg  # strictly data-only
    assert msg["android"]["priority"] == "NORMAL"
    assert msg["android"]["collapse_key"] == "job-99"
    assert msg["data"] == {
        "type": "render_progress",
        "job_id": "job-99",
        "project_id": "proj-1",
        "percent": "10",
        "stage": "downloading_sources",
        "outputs_done": "0",
        "outputs_total": "3",
    }

    # t=4 same stage -> THROTTLED
    r2 = await send_render_progress_push(
        tokens=["tok1"],
        job_id="job-99",
        project_id="proj-1",
        percent=20,
        stage="downloading_sources",
        outputs_done=0,
        outputs_total=3,
        throttler=throttler,
        now=4.0,
        service_account_file=sa_file,
        send_http_fn=_fake_send,
    )
    assert r2["skipped"] is True and r2["reason"] == "throttled"

    # t=5 stage change -> SENT immediately
    r3 = await send_render_progress_push(
        tokens=["tok1"],
        job_id="job-99",
        project_id="proj-1",
        percent=45,
        stage="rendering_reel",
        outputs_done=1,
        outputs_total=3,
        throttler=throttler,
        now=5.0,
        service_account_file=sa_file,
        send_http_fn=_fake_send,
    )
    assert r3["sent"] == 1

    # t=16 same stage (>= 10s after t=5) -> SENT
    r4 = await send_render_progress_push(
        tokens=["tok1"],
        job_id="job-99",
        project_id="proj-1",
        percent=75,
        stage="rendering_reel",
        outputs_done=2,
        outputs_total=3,
        throttler=throttler,
        now=16.0,
        service_account_file=sa_file,
        send_http_fn=_fake_send,
    )
    assert r4["sent"] == 1
    assert len(sent_payloads) == 3


@pytest.mark.asyncio
async def test_no_push_when_user_notifications_disabled(tmp_path: Path) -> None:
    sa_file = _write_fake_sa(tmp_path)
    called = False

    async def _fake_send(_url: str, _payload: dict[str, Any], _headers: dict[str, str]) -> tuple[int, dict[str, Any]]:
        nonlocal called
        called = True
        return 200, {}

    rp = await send_render_progress_push(
        tokens=["tok1"],
        job_id="job-1",
        project_id="p1",
        percent=50,
        stage="rendering",
        outputs_done=0,
        outputs_total=1,
        notifications_enabled=False,
        service_account_file=sa_file,
        send_http_fn=_fake_send,
    )
    rs = await send_render_status_push(
        tokens=["tok1"],
        job_id="job-1",
        state="done",
        notifications_enabled=False,
        service_account_file=sa_file,
        send_http_fn=_fake_send,
    )
    assert rp["skipped"] is True and rp["reason"] == "notifications_disabled"
    assert rs["skipped"] is True and rs["reason"] == "notifications_disabled"
    assert called is False


@pytest.mark.asyncio
async def test_final_pushes_high_priority_collapse_key_and_remove_invalid_token(tmp_path: Path) -> None:
    sa_file = _write_fake_sa(tmp_path)
    sent_payloads: list[dict[str, Any]] = []
    removed: list[str] = []

    async def _fake_send(_url: str, payload: dict[str, Any], _headers: dict[str, str]) -> tuple[int, dict[str, Any]]:
        sent_payloads.append(payload)
        if payload["message"]["token"] == "bad-tok":  # noqa: S105
            return 404, {"error": {"status": "NOT_FOUND", "details": [{"errorCode": "UNREGISTERED"}]}}
        return 200, {"name": "ok"}

    async def _delete(toks: list[str]) -> int:
        removed.extend(toks)
        return len(toks)

    for state, expected_type in (("done", "render_done"), ("partial", "render_partial"), ("failed", "render_failed")):
        sent_payloads.clear()
        removed.clear()
        res = await send_render_status_push(
            tokens=["good-tok", "bad-tok"],
            job_id="job-final-1",
            project_id="proj-final",
            state=state,
            delete_invalid_tokens=_delete,
            service_account_file=sa_file,
            send_http_fn=_fake_send,
        )
        assert res == {"skipped": False, "sent": 1, "removed": 1}
        assert removed == ["bad-tok"]
        msg = sent_payloads[0]["message"]
        assert msg["android"]["priority"] == "HIGH"
        assert msg["android"]["collapse_key"] == "job-final-1"
        assert msg["data"]["type"] == expected_type
