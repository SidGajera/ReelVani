"""Optional Sentry initialization for worker processes (gated strictly by SENTRY_DSN)."""
from __future__ import annotations

import logging
import os

log = logging.getLogger("reelvani.worker.sentry")


def init_worker_sentry() -> bool:
    dsn = os.environ.get("SENTRY_DSN", "").strip()
    if not dsn:
        return False
    try:
        import sentry_sdk  # type: ignore[import-not-found]
    except ImportError:
        log.warning("SENTRY_DSN is set but sentry-sdk is not installed; skipping worker Sentry init")
        return False
    sentry_sdk.init(
        dsn=dsn,
        environment=os.environ.get("APP_ENV", "development"),
        send_default_pii=False,
        traces_sample_rate=0.1,
    )
    return True
