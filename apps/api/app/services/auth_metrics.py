"""In-process auth metric counters and OTP delivery latency tracking.

Stores aggregate counters and timing samples only (zero PII, zero tokens).
"""
from __future__ import annotations

import logging
import threading
from dataclasses import dataclass

log = logging.getLogger("reelvani.metrics")


@dataclass
class AuthMetricsSnapshot:
    login_attempts: int
    login_successes: int
    login_failures: int
    login_success_rate: float
    otp_deliveries_ok: int
    otp_deliveries_failed: int
    otp_delivery_avg_ms: float
    otp_delivery_last_ms: float


_lock = threading.Lock()
_login_attempts = 0
_login_successes = 0
_login_failures = 0
_otp_ok = 0
_otp_failed = 0
_otp_total_ms = 0.0
_otp_last_ms = 0.0


def record_login_outcome(*, success: bool, request_id: str = "-") -> None:
    global _login_attempts, _login_successes, _login_failures
    with _lock:
        _login_attempts += 1
        if success:
            _login_successes += 1
        else:
            _login_failures += 1
    log.info(
        "metric login_outcome success=%s",
        success,
        extra={"request_id": request_id, "event": "metric.login_outcome"},
    )


def record_otp_delivery_ms(latency_ms: float, *, success: bool, provider: str) -> None:
    global _otp_ok, _otp_failed, _otp_total_ms, _otp_last_ms
    with _lock:
        if success:
            _otp_ok += 1
        else:
            _otp_failed += 1
        _otp_total_ms += latency_ms
        _otp_last_ms = latency_ms
    log.info(
        "metric otp_delivery provider=%s success=%s latency_ms=%.2f",
        provider,
        success,
        latency_ms,
        extra={"event": "metric.otp_delivery", "duration_ms": latency_ms},
    )


def get_auth_metrics_snapshot() -> AuthMetricsSnapshot:
    with _lock:
        rate = (_login_successes / _login_attempts) if _login_attempts else 0.0
        total_deliveries = _otp_ok + _otp_failed
        avg_ms = (_otp_total_ms / total_deliveries) if total_deliveries else 0.0
        return AuthMetricsSnapshot(
            login_attempts=_login_attempts,
            login_successes=_login_successes,
            login_failures=_login_failures,
            login_success_rate=round(rate, 4),
            otp_deliveries_ok=_otp_ok,
            otp_deliveries_failed=_otp_failed,
            otp_delivery_avg_ms=round(avg_ms, 2),
            otp_delivery_last_ms=round(_otp_last_ms, 2),
        )


def reset_auth_metrics() -> None:
    global _login_attempts, _login_successes, _login_failures, _otp_ok, _otp_failed, _otp_total_ms, _otp_last_ms
    with _lock:
        _login_attempts = 0
        _login_successes = 0
        _login_failures = 0
        _otp_ok = 0
        _otp_failed = 0
        _otp_total_ms = 0.0
        _otp_last_ms = 0.0
