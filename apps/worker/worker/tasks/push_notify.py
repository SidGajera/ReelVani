"""FCM HTTP v1 push notifications on render done / failed / partial.

Reads `FCM_SERVICE_ACCOUNT_FILE` env var (never in DB, never in git).
If the env var is missing or the file does not exist, logs a warning and skips cleanly
(NEVER fails the render job). Removes tokens FCM reports as invalid/unregistered.
"""
from __future__ import annotations

import json
import logging
import os
from collections.abc import Awaitable, Callable
from pathlib import Path
from typing import Any

import httpx

log = logging.getLogger("reelvani.worker.push")

_INVALID_FCM_CODES = {"UNREGISTERED", "NOT_FOUND", "SENDER_ID_MISMATCH"}

DeleteInvalidTokensFn = Callable[[list[str]], Awaitable[int]]
SendHttpFn = Callable[[str, dict[str, Any], dict[str, str]], Awaitable[tuple[int, dict[str, Any]]]]


def load_fcm_service_account(env_file_path: str | None = None) -> dict[str, Any] | None:
    """Load FCM service account JSON strictly from env path; return None if unset/missing."""
    path_str = (env_file_path if env_file_path is not None else os.environ.get("FCM_SERVICE_ACCOUNT_FILE", "")).strip()
    if not path_str:
        log.info("FCM_SERVICE_ACCOUNT_FILE not set; skipping push notification")
        return None
    sa_path = Path(path_str)
    if not sa_path.exists():
        log.warning("FCM_SERVICE_ACCOUNT_FILE path does not exist; skipping push notification")
        return None
    try:
        parsed = json.loads(sa_path.read_text(encoding="utf-8"))
        if isinstance(parsed, dict) and parsed.get("project_id"):
            return parsed
        log.warning("FCM service account file missing project_id; skipping push notification")
        return None
    except Exception as exc:  # noqa: BLE001
        log.warning("Failed reading FCM service account file err=%s; skipping", type(exc).__name__)
        return None


def _is_invalid_token_response(status_code: int, body: dict[str, Any]) -> bool:
    if status_code == 404:
        return True
    raw_err = body.get("error")
    err: dict[str, Any] = raw_err if isinstance(raw_err, dict) else {}
    status = str(err.get("status") or "").upper()
    if status in _INVALID_FCM_CODES:
        return True
    raw_details = err.get("details")
    details: list[Any] = raw_details if isinstance(raw_details, list) else []
    for item in details:
        if isinstance(item, dict) and str(item.get("errorCode") or "").upper() in _INVALID_FCM_CODES:
            return True
    return False


async def _default_send_http(
    url: str,
    payload: dict[str, Any],
    headers: dict[str, str],
) -> tuple[int, dict[str, Any]]:
    async with httpx.AsyncClient(timeout=10.0) as client:
        resp = await client.post(url, json=payload, headers=headers)
        try:
            body = resp.json()
        except Exception:  # noqa: BLE001
            body = {}
        return resp.status_code, body if isinstance(body, dict) else {}


async def send_render_status_push(
    *,
    tokens: list[str],
    job_id: str,
    state: str,
    delete_invalid_tokens: DeleteInvalidTokensFn | None = None,
    service_account_file: str | None = None,
    access_token: str | None = None,
    send_http_fn: SendHttpFn | None = None,
    fcm_base_url: str = "https://fcm.googleapis.com",
) -> dict[str, Any]:
    """Send FCM HTTP v1 push for render state in ('done', 'failed', 'partial').

    Never raises or fails the parent render job.
    """
    if state not in ("done", "failed", "partial"):
        return {"skipped": True, "reason": "non_notifiable_state", "sent": 0, "removed": 0}
    if not tokens:
        return {"skipped": True, "reason": "no_tokens", "sent": 0, "removed": 0}

    sa = load_fcm_service_account(service_account_file)
    if sa is None:
        return {"skipped": True, "reason": "fcm_not_configured", "sent": 0, "removed": 0}

    project_id = str(sa["project_id"])
    endpoint = f"{fcm_base_url.rstrip('/')}/v1/projects/{project_id}/messages:send"
    headers = {"Content-Type": "application/json"}
    if access_token:
        headers["Authorization"] = f"Bearer {access_token}"

    titles = {
        "done": "Your reel is ready",
        "partial": "Some files need a retry",
        "failed": "Render paused",
    }
    sender = send_http_fn or _default_send_http
    sent = 0
    invalid: list[str] = []

    for tok in tokens:
        message = {
            "message": {
                "token": tok,
                "notification": {
                    "title": titles[state],
                    "body": "Tap to open Your Studio in Reelvani.",
                },
                "data": {"job_id": job_id, "state": state},
            }
        }
        try:
            status_code, resp_body = await sender(endpoint, message, headers)
            if 200 <= status_code < 300:
                sent += 1
            elif _is_invalid_token_response(status_code, resp_body):
                invalid.append(tok)
        except Exception as exc:  # noqa: BLE001
            log.warning("FCM send failed job_id=%s err=%s", job_id, type(exc).__name__)

    removed = 0
    if invalid and delete_invalid_tokens is not None:
        removed = await delete_invalid_tokens(invalid)
    return {"skipped": False, "sent": sent, "removed": removed}
