"""One central error handler. Every error is RFC 9457 problem details (PROMPT rule 1.10).

No stack traces, SQL or internals ever leave the API.
"""
import logging
import uuid
from typing import Any

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from starlette.exceptions import HTTPException as StarletteHTTPException

log = logging.getLogger("reelvani.errors")

_TITLES = {
    400: "Bad request", 401: "Sign in needed", 403: "Not allowed", 404: "Not found",
    409: "Conflict", 410: "Gone", 422: "Check the highlighted fields", 429: "Too many tries",
    500: "Something went wrong", 503: "Temporarily unavailable",
}


class AppError(Exception):
    def __init__(self, status: int, code: str, detail: str = "", retry_after_seconds: int | None = None):
        self.status, self.code, self.detail, self.retry_after_seconds = status, code, detail, retry_after_seconds


def _body(status: int, code: str, request_id: str, detail: str = "", **extra: Any) -> dict[str, Any]:
    body: dict[str, Any] = {
        "type": f"urn:reelvani:error:{code}",
        "title": _TITLES.get(status, "Error"),
        "status": status,
        "code": code,
        "request_id": request_id,
    }
    if detail:
        body["detail"] = detail
    body.update({k: v for k, v in extra.items() if v is not None})
    return body


def _rid(request: Request) -> str:
    return getattr(request.state, "request_id", None) or uuid.uuid4().hex


def install_error_handlers(app: FastAPI) -> None:
    @app.exception_handler(AppError)
    async def _app_error(request: Request, exc: AppError) -> JSONResponse:
        headers = {"Retry-After": str(exc.retry_after_seconds)} if exc.retry_after_seconds else None
        return JSONResponse(
            _body(exc.status, exc.code, _rid(request), exc.detail, retry_after_seconds=exc.retry_after_seconds),
            status_code=exc.status, headers=headers, media_type="application/problem+json",
        )

    @app.exception_handler(RequestValidationError)
    async def _validation(request: Request, exc: RequestValidationError) -> JSONResponse:
        errors = [
            {"field": ".".join(str(p) for p in e["loc"] if p != "body"), "message": str(e["msg"])}
            for e in exc.errors()
        ]
        return JSONResponse(
            _body(422, "validation_error", _rid(request), errors=errors),
            status_code=422, media_type="application/problem+json",
        )

    @app.exception_handler(StarletteHTTPException)
    async def _http(request: Request, exc: StarletteHTTPException) -> JSONResponse:
        return JSONResponse(
            _body(exc.status_code, f"http_{exc.status_code}", _rid(request)),
            status_code=exc.status_code, media_type="application/problem+json",
        )

    @app.exception_handler(Exception)
    async def _unhandled(request: Request, exc: Exception) -> JSONResponse:
        rid = _rid(request)
        log.exception("unhandled error request_id=%s", rid)  # details stay in the log only
        return JSONResponse(_body(500, "internal_error", rid), status_code=500, media_type="application/problem+json")
