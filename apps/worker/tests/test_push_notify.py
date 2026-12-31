"""Tests for worker FCM HTTP v1 push notifications."""
from __future__ import annotations

import json
from pathlib import Path
from typing import Any

import pytest

from worker.tasks.push_notify import send_render_status_push


@pytest.mark.asyncio
async def test_fcm_skips_cleanly_when_env_missing(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.delenv("FCM_SERVICE_ACCOUNT_FILE", raising=False)
    res = await send_render_status_push(
        tokens=["tok_abc"],
        job_id="j-1",
        state="done",
    )
    assert res["skipped"] is True
    assert res["reason"] == "fcm_not_configured"
    assert res["sent"] == 0


@pytest.mark.asyncio
async def test_fcm_sends_and_removes_invalid_tokens(tmp_path: Path) -> None:
    sa_file = tmp_path / "fcm-sa.json"
    sa_file.write_text(json.dumps({"project_id": "reelvani-test"}), encoding="utf-8")
    removed_tokens: list[str] = []
    sent_calls: list[str] = []

    async def _fake_send(url: str, payload: dict[str, Any], headers: dict[str, str]) -> tuple[int, dict[str, Any]]:
        _ = headers
        sent_calls.append(url)
        tok = payload["message"]["token"]
        if tok == "tok_dead":
            return 404, {"error": {"status": "NOT_FOUND", "details": [{"errorCode": "UNREGISTERED"}]}}
        return 200, {"name": "projects/reelvani-test/messages/1"}

    async def _delete_invalid(bad: list[str]) -> int:
        removed_tokens.extend(bad)
        return len(bad)

    res = await send_render_status_push(
        tokens=["tok_good", "tok_dead"],
        job_id="j-2",
        state="partial",
        service_account_file=str(sa_file),
        access_token="fake-oauth",  # noqa: S106
        send_http_fn=_fake_send,
        delete_invalid_tokens=_delete_invalid,
    )
    assert res == {"skipped": False, "sent": 1, "removed": 1}
    assert removed_tokens == ["tok_dead"]
    assert len(sent_calls) == 2
