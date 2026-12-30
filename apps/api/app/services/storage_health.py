"""Lightweight readiness check for the configured storage backend."""
import asyncio
import logging
import os
import re

from app.core.config import get_settings

log = logging.getLogger("reelvani.health")
_SECRET_URL_RE = re.compile(r"://([^:/\s]+):([^@/\s]+)@")
_PASSWORD_KV_RE = re.compile(r"(?i)(password|passwd|pwd|secret|token)=([^\s&;,'\"]+)")


def _redact_error(exc: BaseException) -> str:
    msg = _SECRET_URL_RE.sub(r"://\1:***@", str(exc))
    return _PASSWORD_KV_RE.sub(r"\1=***", msg)


def _check_local_storage() -> tuple[bool, str]:
    root = get_settings().resolved_media_root
    if not root.exists():
        return False, "local_root_missing"
    if not root.is_dir():
        return False, "local_root_not_dir"
    if not os.access(root, os.R_OK | os.W_OK):
        return False, "local_root_not_writable"
    return True, "ok"


def _check_s3_storage() -> tuple[bool, str]:
    import boto3
    from botocore.config import Config

    s = get_settings()
    if not s.s3_bucket:
        return False, "s3_bucket_missing"
    timeout = min(3.0, s.http_timeout_seconds)
    kwargs: dict = {
        "config": Config(connect_timeout=timeout, read_timeout=timeout, retries={"max_attempts": 1}),
    }
    if s.s3_endpoint_url:
        kwargs["endpoint_url"] = s.s3_endpoint_url
    client = boto3.client("s3", **kwargs)
    client.head_bucket(Bucket=s.s3_bucket)
    return True, "ok"


async def check_storage_ready() -> tuple[bool, str]:
    """Run blocking storage check off the event loop with an overall timeout."""
    s = get_settings()
    fn = _check_local_storage if s.storage_driver == "local" else _check_s3_storage
    try:
        return await asyncio.wait_for(asyncio.to_thread(fn), timeout=min(5.0, s.http_timeout_seconds))
    except TimeoutError:
        log.warning("readiness check failed dependency=storage error_class=TimeoutError error_message=probe timed out")
        return False, "timeout"
    except Exception as exc:  # noqa: BLE001
        log.warning(
            "readiness check failed dependency=storage error_class=%s error_message=%s",
            type(exc).__name__,
            _redact_error(exc),
        )
        return False, "unreachable"
