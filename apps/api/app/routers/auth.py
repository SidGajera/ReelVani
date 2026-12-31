"""Phone OTP authentication endpoints (screens P1-00 and P1-00b) and GET /me."""
from __future__ import annotations

from fastapi import APIRouter, Depends, Request, Response
from sqlalchemy.ext.asyncio import AsyncSession

from app.db.models.user import User
from app.db.session import get_async_db
from app.deps.auth import get_current_user, get_rate_limiter
from app.schemas.auth import (
    BusinessSummary,
    LogoutBody,
    LogoutResponse,
    MeResponse,
    OtpRequestBody,
    OtpRequestResponse,
    OtpVerifyBody,
    RefreshBody,
    TokenPairResponse,
)
from app.services.auth import (
    list_user_businesses,
    logout,
    request_otp,
    rotate_refresh_token,
    verify_otp,
)
from app.services.rate_limit import RateLimiter

router = APIRouter(tags=["auth"])


def _no_store(response: Response) -> None:
    response.headers["Cache-Control"] = "no-store"
    response.headers["Pragma"] = "no-cache"


def _client_meta(request: Request) -> tuple[str | None, str | None, str]:
    ip = request.client.host if request.client else None
    ua = request.headers.get("user-agent")
    rid = getattr(request.state, "request_id", "-")
    return ip, ua, rid


@router.post(
    "/auth/otp/request",
    response_model=OtpRequestResponse,
    status_code=202,
    summary="Request a 6-digit phone OTP (queued via transactional outbox)",
)
async def otp_request(
    body: OtpRequestBody,
    request: Request,
    response: Response,
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
    limiter: RateLimiter = Depends(get_rate_limiter),  # noqa: B008
) -> OtpRequestResponse:
    _no_store(response)
    ip, ua, rid = _client_meta(request)
    outcome = await request_otp(
        db,
        phone_e164=body.phone_e164,
        ip=ip,
        user_agent=ua,
        request_id=rid,
        rate_limiter=limiter,
    )
    return OtpRequestResponse(
        expires_in_seconds=outcome.expires_in_seconds,
        resend_after_seconds=outcome.resend_after_seconds,
    )


@router.post(
    "/auth/otp/verify",
    response_model=TokenPairResponse,
    summary="Verify a 6-digit phone OTP and issue access + refresh tokens",
)
async def otp_verify(
    body: OtpVerifyBody,
    request: Request,
    response: Response,
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> TokenPairResponse:
    _no_store(response)
    ip, ua, rid = _client_meta(request)
    tokens = await verify_otp(
        db,
        phone_e164=body.phone_e164,
        code=body.code,
        device=body.device,
        device_id=body.device_id,
        platform=body.platform,
        app_version=body.app_version,
        ip=ip,
        user_agent=ua,
        request_id=rid,
    )
    return TokenPairResponse(
        access_token=tokens.access_token,
        refresh_token=tokens.refresh_token,
        expires_in_seconds=tokens.expires_in_seconds,
        is_new_user=tokens.is_new_user,
    )


@router.post(
    "/auth/refresh",
    response_model=TokenPairResponse,
    summary="Rotate refresh token and issue a new 15-minute access JWT",
)
async def auth_refresh(
    body: RefreshBody,
    request: Request,
    response: Response,
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> TokenPairResponse:
    _no_store(response)
    ip, ua, _rid = _client_meta(request)
    tokens = await rotate_refresh_token(
        db,
        refresh_token=body.refresh_token,
        device=body.device,
        device_id=body.device_id,
        platform=body.platform,
        app_version=body.app_version,
        ip=ip,
        user_agent=ua,
    )
    return TokenPairResponse(
        access_token=tokens.access_token,
        refresh_token=tokens.refresh_token,
        expires_in_seconds=tokens.expires_in_seconds,
        is_new_user=False,
    )


@router.post(
    "/auth/logout",
    response_model=LogoutResponse,
    summary="Revoke refresh token and record logout audit event",
)
async def auth_logout(
    body: LogoutBody,
    request: Request,
    response: Response,
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> LogoutResponse:
    _no_store(response)
    ip, ua, _rid = _client_meta(request)
    await logout(
        db,
        refresh_token=body.refresh_token,
        ip=ip,
        user_agent=ua,
    )
    return LogoutResponse()


@router.get(
    "/me",
    response_model=MeResponse,
    summary="Get signed-in user profile and accessible businesses (supports ETag / If-None-Match)",
)
async def get_me(
    request: Request,
    response: Response,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> MeResponse | Response:
    from app.core.http_cache import compute_etag, etag_matches

    _no_store(response)
    rows = await list_user_businesses(db, user.id)
    businesses = [BusinessSummary(id=bid, name=name, role=role) for bid, name, role in rows]
    payload = MeResponse(
        id=user.id,
        phone_e164=user.phone_e164,
        first_name=user.first_name,
        last_name=user.last_name,
        email=user.email,
        language=user.language,
        status=user.status,
        last_login_at=user.last_login_at,
        businesses=businesses,
    )
    etag = compute_etag(payload.model_dump_json().encode("utf-8"))
    if etag_matches(request.headers.get("If-None-Match"), etag):
        return Response(status_code=304, headers={"ETag": etag, "Cache-Control": "no-store"})
    response.headers["ETag"] = etag
    return payload
