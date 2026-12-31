"""Request-id, timing, security/cache headers, and gzip/brotli compression middleware."""
import logging
import time
import uuid
from collections.abc import Awaitable, Callable

import brotli
from fastapi import Request, Response
from fastapi.responses import JSONResponse
from starlette.middleware.base import BaseHTTPMiddleware
from starlette.middleware.gzip import GZipMiddleware
from starlette.types import ASGIApp, Message, Receive, Scope, Send

from app.core.config import get_settings
from app.core.errors import ErrorCode
from app.core.http_cache import is_version_below
from app.core.logging import reset_request_id, set_request_id
from app.core.metrics import registry

_VERSION_EXEMPT_PATHS = ("/health", "/ready", "/v1/app/config", "/app/config", "/api/v1/health", "/webhooks/")

access_log = logging.getLogger("reelvani.access")

_COMPRESSIBLE_PREFIXES = (
    "application/json",
    "application/problem+json",
    "text/",
    "application/javascript",
)
_MIN_COMPRESS_BYTES = 500


class BrotliOrGZipMiddleware:
    """Compresses eligible responses with Brotli when accepted, otherwise delegates to GZip."""

    def __init__(self, app: ASGIApp, minimum_size: int = _MIN_COMPRESS_BYTES) -> None:
        self.app = app
        self.minimum_size = minimum_size
        self.gzip = GZipMiddleware(app, minimum_size=minimum_size)

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        if scope.get("type") != "http":
            await self.app(scope, receive, send)
            return

        headers = {k.lower(): v for k, v in scope.get("headers", [])}
        accept_encoding = headers.get(b"accept-encoding", b"").decode("latin-1").lower()
        if "br" not in accept_encoding:
            await self.gzip(scope, receive, send)
            return

        initial_message: Message = {}
        body_chunks: list[bytes] = []
        should_skip = False

        async def send_wrapper(message: Message) -> None:
            nonlocal initial_message, should_skip
            if message["type"] == "http.response.start":
                initial_message = message
                resp_headers = {
                    k.lower(): v.decode("latin-1") for k, v in message.get("headers", [])
                }
                content_type = resp_headers.get(b"content-type", "").lower()
                already_encoded = b"content-encoding" in resp_headers
                if already_encoded or not any(
                    content_type.startswith(prefix) for prefix in _COMPRESSIBLE_PREFIXES
                ):
                    should_skip = True
                    await send(message)
                return

            if message["type"] == "http.response.body":
                if should_skip:
                    await send(message)
                    return
                body_chunks.append(message.get("body", b""))
                if message.get("more_body", False):
                    return

                raw = b"".join(body_chunks)
                raw_headers = [
                    (k, v)
                    for k, v in initial_message.get("headers", [])
                    if k.lower() not in (b"content-length", b"vary")
                ]
                vary_existing = next(
                    (v.decode("latin-1") for k, v in initial_message.get("headers", []) if k.lower() == b"vary"),
                    "",
                )
                vary_val = (
                    f"{vary_existing}, Accept-Encoding"
                    if vary_existing and "accept-encoding" not in vary_existing.lower()
                    else (vary_existing or "Accept-Encoding")
                )
                if len(raw) >= self.minimum_size:
                    compressed = brotli.compress(raw, quality=4)
                    raw_headers.append((b"content-encoding", b"br"))
                    raw_headers.append((b"content-length", str(len(compressed)).encode("latin-1")))
                    raw_headers.append((b"vary", vary_val.encode("latin-1")))
                    initial_message["headers"] = raw_headers
                    await send(initial_message)
                    await send({"type": "http.response.body", "body": compressed, "more_body": False})
                else:
                    raw_headers.append((b"content-length", str(len(raw)).encode("latin-1")))
                    initial_message["headers"] = raw_headers
                    await send(initial_message)
                    await send({"type": "http.response.body", "body": raw, "more_body": False})

        await self.app(scope, receive, send_wrapper)


class RequestContextAndTimingMiddleware(BaseHTTPMiddleware):
    """Attaches X-Request-ID, default security/cache headers, and structured timing logs."""

    async def dispatch(
        self,
        request: Request,
        call_next: Callable[[Request], Awaitable[Response]],
    ) -> Response:
        rid = request.headers.get("X-Request-ID") or uuid.uuid4().hex
        request.state.request_id = rid
        token = set_request_id(rid)
        start = time.perf_counter()
        s = get_settings()
        threshold_ms = s.slow_request_threshold_ms
        try:
            app_ver = request.headers.get("X-App-Version", "").strip()
            path = request.url.path
            if (
                app_ver
                and not any(path.startswith(p) for p in _VERSION_EXEMPT_PATHS)
                and is_version_below(app_ver, s.min_app_version)
            ):
                return JSONResponse(
                    {
                        "code": ErrorCode.APP_UPDATE_REQUIRED.value,
                        "message": f"Please update the Reelvani app to version {s.min_app_version} or newer.",
                        "request_id": rid,
                        "min_app_version": s.min_app_version,
                        "update_url": s.app_update_url,
                    },
                    status_code=426,
                    headers={"X-Request-ID": rid},
                    media_type="application/problem+json",
                )
            response = await call_next(request)
            duration_ms = round((time.perf_counter() - start) * 1000, 2)
            registry.record_http_request(request.method, request.url.path, response.status_code, duration_ms / 1000.0)
            is_slow = duration_ms > threshold_ms
            response.headers["X-Request-ID"] = rid
            response.headers["X-Content-Type-Options"] = "nosniff"
            response.headers["X-Frame-Options"] = "DENY"
            response.headers["Referrer-Policy"] = "no-referrer"
            response.headers.setdefault(
                "Content-Security-Policy",
                "default-src 'none'; frame-ancestors 'none'; base-uri 'none'",
            )
            if s.app_env in ("staging", "production") or request.url.scheme == "https":
                response.headers.setdefault(
                    "Strict-Transport-Security",
                    "max-age=31536000; includeSubDomains; preload",
                )
            response.headers.setdefault("Cache-Control", "no-store")
            response.headers["X-Response-Time-Ms"] = f"{duration_ms:.2f}"

            log_fn = access_log.warning if is_slow else access_log.info
            log_fn(
                "slow request" if is_slow else "request completed",
                extra={
                    "request_id": rid,
                    "method": request.method,
                    "path": request.url.path,  # no query strings, no PII
                    "status_code": response.status_code,
                    "duration_ms": duration_ms,
                    "slow_request": is_slow,
                },
            )
            return response
        finally:
            reset_request_id(token)
