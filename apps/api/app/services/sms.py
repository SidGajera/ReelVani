"""SMS provider interface and adapters (executed only in workers via outbox).

Zero PII in structured logs: never log raw phone numbers or OTP codes in production.
Every HTTP call enforces an explicit timeout, one retry, and optional fallback provider.
"""
from __future__ import annotations

import logging
import time
from dataclasses import dataclass
from typing import Protocol

import httpx

from app.core.config import Settings, get_settings
from app.core.http_client import create_async_http_client
from app.services.auth_metrics import record_otp_delivery_ms

log = logging.getLogger("reelvani.sms")


@dataclass(frozen=True)
class SmsResult:
    provider: str
    delivered: bool
    latency_ms: float
    used_fallback: bool = False
    error_code: str | None = None


class SmsSender(Protocol):
    name: str

    async def send_otp(self, phone_e164: str, code: str, *, request_id: str = "-") -> None:
        """Send a 6-digit OTP code. Raise on failure."""


class ConsoleSmsSender:
    """Dev-only SMS sender that avoids external calls and never logs OTPs in production."""

    name = "console"

    def __init__(self, *, app_env: str = "development") -> None:
        self._app_env = app_env

    async def send_otp(self, phone_e164: str, code: str, *, request_id: str = "-") -> None:
        if self._app_env == "production":
            raise RuntimeError("ConsoleSmsSender is forbidden in production")
        suffix = phone_e164[-4:] if len(phone_e164) >= 4 else "****"
        log.info(
            "console sms dispatched to ***%s",
            suffix,
            extra={"request_id": request_id, "event": "otp.sms.console"},
        )
        _ = code  # Do not emit OTP codes into structured logs.


class Msg91SmsSender:
    """MSG91 OTP API adapter with explicit timeout."""

    name = "msg91"

    def __init__(
        self,
        *,
        auth_key: str,
        template_id: str,
        sender_id: str,
        api_url: str,
        timeout_seconds: float,
    ) -> None:
        self._auth_key = auth_key
        self._template_id = template_id
        self._sender_id = sender_id
        self._api_url = api_url
        self._timeout_seconds = timeout_seconds

    async def send_otp(self, phone_e164: str, code: str, *, request_id: str = "-") -> None:
        if not self._auth_key or not self._template_id:
            raise ValueError("MSG91 credentials are not configured")
        mobile = phone_e164.lstrip("+")
        payload = {
            "template_id": self._template_id,
            "mobile": mobile,
            "otp": code,
        }
        if self._sender_id:
            payload["sender"] = self._sender_id
        headers = {
            "authkey": self._auth_key,
            "Content-Type": "application/json",
            "X-Request-ID": request_id,
        }
        async with create_async_http_client(self._timeout_seconds) as client:
            resp = await client.post(self._api_url, json=payload, headers=headers)
            resp.raise_for_status()


class TwilioSmsSender:
    """Twilio Messages API adapter with explicit timeout."""

    name = "twilio"

    def __init__(
        self,
        *,
        account_sid: str,
        auth_token: str,
        from_number: str,
        api_base_url: str,
        timeout_seconds: float,
    ) -> None:
        self._account_sid = account_sid
        self._auth_token = auth_token
        self._from_number = from_number
        self._api_base_url = api_base_url.rstrip("/")
        self._timeout_seconds = timeout_seconds

    async def send_otp(self, phone_e164: str, code: str, *, request_id: str = "-") -> None:
        if not self._account_sid or not self._auth_token or not self._from_number:
            raise ValueError("Twilio credentials are not configured")
        endpoint = f"{self._api_base_url}/Accounts/{self._account_sid}/Messages.json"
        data = {
            "To": phone_e164,
            "From": self._from_number,
            "Body": f"Your ReelVani verification code is {code}. It expires in 5 minutes.",
        }
        async with create_async_http_client(self._timeout_seconds) as client:
            resp = await client.post(
                endpoint,
                data=data,
                auth=(self._account_sid, self._auth_token),
                headers={"X-Request-ID": request_id},
            )
            resp.raise_for_status()


def build_sms_sender(provider: str, settings: Settings | None = None) -> SmsSender:
    s = settings or get_settings()
    choice = provider.strip().lower()
    if choice == "console":
        return ConsoleSmsSender(app_env=s.app_env)
    if choice == "msg91":
        return Msg91SmsSender(
            auth_key=s.msg91_auth_key,
            template_id=s.msg91_template_id,
            sender_id=s.msg91_sender_id,
            api_url=s.msg91_api_url,
            timeout_seconds=s.sms_timeout_seconds,
        )
    if choice == "twilio":
        return TwilioSmsSender(
            account_sid=s.twilio_account_sid,
            auth_token=s.twilio_auth_token,
            from_number=s.twilio_from_number,
            api_base_url=s.twilio_api_base_url,
            timeout_seconds=s.sms_timeout_seconds,
        )
    raise ValueError(f"Unsupported SMS provider: {provider}")


async def _attempt_twice(sender: SmsSender, phone_e164: str, code: str, *, request_id: str) -> None:
    """Try primary call plus at most ONE retry on transient error."""
    try:
        await sender.send_otp(phone_e164, code, request_id=request_id)
        return
    except (httpx.TimeoutException, httpx.TransportError, httpx.HTTPStatusError, RuntimeError, ValueError):
        log.warning(
            "sms send attempt=1 failed provider=%s, retrying once",
            sender.name,
            extra={"request_id": request_id, "event": "otp.sms.retry"},
        )
    await sender.send_otp(phone_e164, code, request_id=request_id)


async def send_sms_with_fallback(
    phone_e164: str,
    code: str,
    *,
    primary: SmsSender,
    fallback: SmsSender | None = None,
    request_id: str = "-",
) -> SmsResult:
    """Send OTP using primary (1 retry) then optional fallback provider; record delivery latency."""
    start = time.perf_counter()
    try:
        await _attempt_twice(primary, phone_e164, code, request_id=request_id)
        latency_ms = round((time.perf_counter() - start) * 1000, 2)
        record_otp_delivery_ms(latency_ms, success=True, provider=primary.name)
        return SmsResult(provider=primary.name, delivered=True, latency_ms=latency_ms)
    except Exception as primary_exc:  # noqa: BLE001
        log.warning(
            "primary sms provider failed provider=%s error_class=%s",
            primary.name,
            type(primary_exc).__name__,
            extra={"request_id": request_id, "event": "otp.sms.primary_failed"},
        )
        if fallback is None:
            latency_ms = round((time.perf_counter() - start) * 1000, 2)
            record_otp_delivery_ms(latency_ms, success=False, provider=primary.name)
            return SmsResult(
                provider=primary.name,
                delivered=False,
                latency_ms=latency_ms,
                error_code=type(primary_exc).__name__,
            )

    try:
        await fallback.send_otp(phone_e164, code, request_id=request_id)
        latency_ms = round((time.perf_counter() - start) * 1000, 2)
        record_otp_delivery_ms(latency_ms, success=True, provider=fallback.name)
        return SmsResult(
            provider=fallback.name,
            delivered=True,
            latency_ms=latency_ms,
            used_fallback=True,
        )
    except Exception as fallback_exc:  # noqa: BLE001
        latency_ms = round((time.perf_counter() - start) * 1000, 2)
        record_otp_delivery_ms(latency_ms, success=False, provider=fallback.name)
        log.error(
            "fallback sms provider failed provider=%s error_class=%s",
            fallback.name,
            type(fallback_exc).__name__,
            extra={"request_id": request_id, "event": "otp.sms.fallback_failed"},
        )
        return SmsResult(
            provider=fallback.name,
            delivered=False,
            latency_ms=latency_ms,
            used_fallback=True,
            error_code=type(fallback_exc).__name__,
        )
