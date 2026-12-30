"""Health and readiness endpoints (GET /health liveness, GET /ready dependencies)."""
import asyncio
import logging
import re

from fastapi import APIRouter, Response
from sqlalchemy import text

from app.core.config import get_settings
from app.core.redis import ping_redis
from app.db.session import AsyncSessionLocal
from app.schemas.health import DependencyStatus, HealthResponse, ReadinessResponse
from app.services.storage_health import check_storage_ready

router = APIRouter(tags=["health"])
log = logging.getLogger("reelvani.health")

_SECRET_URL_RE = re.compile(r"://([^:/\s]+):([^@/\s]+)@")
_PASSWORD_KV_RE = re.compile(r"(?i)(password|passwd|pwd|secret|token)=([^\s&;,'\"]+)")


def _redact_error(exc: BaseException) -> str:
    msg = _SECRET_URL_RE.sub(r"://\1:***@", str(exc))
    return _PASSWORD_KV_RE.sub(r"\1=***", msg)


async def _check_postgres() -> DependencyStatus:
    timeout = min(3.0, get_settings().http_timeout_seconds)

    async def _probe() -> None:
        async with AsyncSessionLocal() as session:
            await session.execute(text("SELECT 1"))

    try:
        await asyncio.wait_for(_probe(), timeout=timeout)
        return DependencyStatus(status="ok", detail="ok")
    except TimeoutError:
        log.warning("readiness check failed dependency=postgres error_class=TimeoutError error_message=probe timed out")
        return DependencyStatus(status="error", detail="timeout")
    except Exception as exc:  # noqa: BLE001
        log.warning(
            "readiness check failed dependency=postgres error_class=%s error_message=%s",
            type(exc).__name__,
            _redact_error(exc),
        )
        return DependencyStatus(status="error", detail="unreachable")


async def _check_redis() -> DependencyStatus:
    timeout = min(3.0, get_settings().redis_socket_timeout_seconds + 0.5)
    try:
        ok = await asyncio.wait_for(ping_redis(), timeout=timeout)
        if ok:
            return DependencyStatus(status="ok", detail="ok")
        log.warning("readiness check failed dependency=redis error_class=RedisError error_message=ping returned false")
        return DependencyStatus(status="error", detail="ping_failed")
    except TimeoutError:
        log.warning("readiness check failed dependency=redis error_class=TimeoutError error_message=probe timed out")
        return DependencyStatus(status="error", detail="timeout")
    except Exception as exc:  # noqa: BLE001
        log.warning(
            "readiness check failed dependency=redis error_class=%s error_message=%s",
            type(exc).__name__,
            _redact_error(exc),
        )
        return DependencyStatus(status="error", detail="unreachable")


async def _check_storage() -> DependencyStatus:
    ok, detail = await check_storage_ready()
    return DependencyStatus(status="ok" if ok else "error", detail=detail)


@router.get("/health", response_model=HealthResponse, summary="Liveness check")
async def health() -> HealthResponse:
    return HealthResponse(status="ok")


@router.get(
    "/ready",
    response_model=ReadinessResponse,
    responses={503: {"model": ReadinessResponse}},
    summary="Readiness check (PostgreSQL, Redis, storage)",
)
async def ready(response: Response) -> ReadinessResponse:
    postgres_check, redis_check, storage_check = await asyncio.gather(
        _check_postgres(),
        _check_redis(),
        _check_storage(),
    )
    checks = {
        "postgres": postgres_check,
        "redis": redis_check,
        "storage": storage_check,
    }
    all_ok = all(item.status == "ok" for item in checks.values())
    if not all_ok:
        response.status_code = 503
    s = get_settings()
    return ReadinessResponse(
        status="ok" if all_ok else "degraded",
        env=s.app_env,
        storage_driver=s.storage_driver,
        checks=checks,
    )
