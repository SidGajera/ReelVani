"""Versioned health aliases kept for backwards compatibility with /api/v1/health*."""
from fastapi import APIRouter, Response

from app.routers.health import health as liveness_health
from app.routers.health import ready as readiness_check
from app.schemas.health import HealthResponse, ReadinessResponse

router = APIRouter(tags=["health"])


@router.get("/health", response_model=HealthResponse)
async def health() -> HealthResponse:
    return await liveness_health()


@router.get("/health/deep", response_model=ReadinessResponse, responses={503: {"model": ReadinessResponse}})
async def health_deep(response: Response) -> ReadinessResponse:
    return await readiness_check(response)
