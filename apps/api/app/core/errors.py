"""One central error handler with canonical mobile error shape + RFC 9457 fields.

No stack traces, SQL or internals ever leave the API.
Every error code is declared in `ErrorCode` so OpenAPI and Dart clients can switch exhaustively.
"""
import logging
import uuid
from enum import StrEnum
from typing import Any

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from pydantic import BaseModel
from starlette.exceptions import HTTPException as StarletteHTTPException

log = logging.getLogger("reelvani.errors")


class ErrorCode(StrEnum):
    VALIDATION_ERROR = "validation_error"
    INTERNAL_ERROR = "internal_error"
    RATE_LIMITED = "rate_limited"
    NOT_AUTHENTICATED = "not_authenticated"
    TOKEN_EXPIRED = "token_expired"  # noqa: S105
    TOKEN_INVALID = "token_invalid"  # noqa: S105
    SESSION_REVOKED = "session_revoked"
    ACCOUNT_INACTIVE = "account_inactive"
    APP_UPDATE_REQUIRED = "app_update_required"
    BUSINESS_HEADER_REQUIRED = "business_header_required"
    BUSINESS_NOT_FOUND = "business_not_found"
    PROJECT_NOT_FOUND = "project_not_found"
    ASSET_NOT_FOUND = "asset_not_found"
    JOB_NOT_FOUND = "job_not_found"
    SESSION_NOT_FOUND = "session_not_found"
    IDEMPOTENCY_KEY_CONFLICT = "idempotency_key_conflict"
    QUOTA_EXCEEDED = "quota_exceeded"
    POLICY_SHIELD_BLOCKED = "policy_shield_blocked"
    BILLING_DISABLED = "billing_disabled"
    INVALID_PLAN = "invalid_plan"
    PAYMENT_PROVIDER_UNAVAILABLE = "payment_provider_unavailable"
    INVALID_WEBHOOK_SIGNATURE = "invalid_webhook_signature"
    INVALID_WEBHOOK_PAYLOAD = "invalid_webhook_payload"
    MISSING_EVENT_ID = "missing_event_id"
    INVALID_OTP = "invalid_otp"
    OTP_EXPIRED = "otp_expired"
    OTP_LOCKED = "otp_locked"
    OTP_COOLDOWN = "otp_cooldown"
    EDL_VERSION_CONFLICT = "edl_version_conflict"
    INVALID_JOB_TRANSITION = "invalid_job_transition"
    NO_FAILED_OUTPUTS = "no_failed_outputs"
    SHARE_LINK_INVALID = "share_link_invalid"
    HTTP_404 = "http_404"
    HTTP_405 = "http_405"


class FieldError(BaseModel):
    field: str
    message: str


class ApiErrorResponse(BaseModel):
    code: ErrorCode
    message: str
    request_id: str
    field_errors: list[FieldError] | None = None


_TITLES = {
    400: "Bad request", 401: "Sign in needed", 403: "Not allowed", 404: "Not found",
    409: "Conflict", 410: "Gone", 422: "Check the highlighted fields", 426: "Update required",
    429: "Too many tries", 500: "Something went wrong", 503: "Temporarily unavailable",
}


class AppError(Exception):
    def __init__(
        self,
        status: int,
        code: str,
        detail: str = "",
        retry_after_seconds: int | None = None,
        extra: dict[str, Any] | None = None,
    ):
        self.status = status
        self.code = code
        self.detail = detail
        self.retry_after_seconds = retry_after_seconds
        self.extra = extra or {}


def _body(status: int, code: str, request_id: str, detail: str = "", **extra: Any) -> dict[str, Any]:
    message = detail or _TITLES.get(status, "Error")
    body: dict[str, Any] = {
        "type": f"urn:reelvani:error:{code}",
        "title": _TITLES.get(status, "Error"),
        "status": status,
        "code": code,
        "message": message,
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
        payload = _body(
            exc.status,
            exc.code,
            _rid(request),
            exc.detail,
            retry_after_seconds=exc.retry_after_seconds,
            **exc.extra,
        )
        return JSONResponse(payload, status_code=exc.status, headers=headers, media_type="application/problem+json")

    @app.exception_handler(RequestValidationError)
    async def _validation(request: Request, exc: RequestValidationError) -> JSONResponse:
        errors = [
            {"field": ".".join(str(p) for p in e["loc"] if p != "body"), "message": str(e["msg"])}
            for e in exc.errors()
        ]
        return JSONResponse(
            _body(422, ErrorCode.VALIDATION_ERROR.value, _rid(request), errors=errors, field_errors=errors),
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
        return JSONResponse(
            _body(500, ErrorCode.INTERNAL_ERROR.value, rid),
            status_code=500,
            media_type="application/problem+json",
        )
