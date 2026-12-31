"""Prometheus /metrics exposition endpoint and JSON worker autoscaling signal."""
from __future__ import annotations

from fastapi import APIRouter, Response

from app.core.metrics import registry

router = APIRouter(tags=["observability"])


@router.get("/metrics", include_in_schema=False)
async def prometheus_metrics() -> Response:
    body = registry.render_prometheus()
    return Response(
        content=body,
        media_type="text/plain; version=0.0.4; charset=utf-8",
        headers={"Cache-Control": "no-store"},
    )


@router.get(
    "/metrics/autoscale",
    summary="Queue depth signal for host/systemd worker autoscaling",
)
async def autoscale_signal() -> dict[str, object]:
    depths = registry.get_queue_depths()
    total = sum(depths.values())
    return {
        "queues": depths,
        "total_pending": total,
        "scale_up_recommended": any(v > 25 for v in depths.values()),
    }
