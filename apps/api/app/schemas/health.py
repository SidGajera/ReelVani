"""Pydantic response schemas for liveness and readiness endpoints."""
from typing import Literal

from pydantic import BaseModel


class HealthResponse(BaseModel):
    status: Literal["ok"] = "ok"


class DependencyStatus(BaseModel):
    status: Literal["ok", "error"]
    detail: str = "ok"


class ReadinessResponse(BaseModel):
    status: Literal["ok", "degraded"]
    env: str
    storage_driver: str
    checks: dict[str, DependencyStatus]
