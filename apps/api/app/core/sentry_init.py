"""Optional Sentry error tracking initialization for API (gated strictly by SENTRY_DSN)."""
from __future__ import annotations

import logging

log = logging.getLogger("reelvani.sentry")


def init_sentry(dsn: str, environment: str) -> bool:
    """Initialize Sentry with send_default_pii=False when SENTRY_DSN is configured."""
    if not dsn.strip():
        return False
    try:
        import sentry_sdk
    except ImportError:
        log.warning("SENTRY_DSN is set but sentry-sdk is not installed; skipping Sentry init")
        return False
    sentry_sdk.init(
        dsn=dsn.strip(),
        environment=environment,
        send_default_pii=False,
        traces_sample_rate=0.1,
    )
    return True
