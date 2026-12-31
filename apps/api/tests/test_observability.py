"""Step 14 observability tests: Prometheus metrics, autoscale signal, Sentry no-op, alerts, k6 files."""
from __future__ import annotations

from pathlib import Path

from fastapi.testclient import TestClient

from app.core.metrics import MetricsRegistry, registry
from app.core.sentry_init import init_sentry
from app.main import app


def test_prometheus_registry_exposes_all_required_families() -> None:
    r = MetricsRegistry()
    r.record_http_request("GET", "/v1/projects/123", 200, 0.12)
    r.set_queue_depth("render", 30)
    r.set_queue_depth("media", 2)
    r.record_job_stage_duration("rendering_reel_mp4", 12.5)
    r.record_render_failure("render_timeout")
    r.set_business_storage_bytes("biz-1", 1048576)
    r.record_ai_call("openai", cost_micro=250, ok=True)
    r.record_ai_call("openai", cost_micro=0, ok=False)
    r.record_cache_event("plans", hit=True)
    r.record_cache_event("plans", hit=False)

    text = r.render_prometheus()
    assert "reelvani_http_request_duration_seconds_bucket" in text
    assert 'path="/projects/:id"' in text
    assert 'reelvani_queue_depth{queue="render"} 30' in text
    assert 'reelvani_job_stage_duration_seconds_sum{stage="rendering_reel_mp4"} 12.500000' in text
    assert 'reelvani_render_failures_total{error_code="render_timeout"} 1' in text
    assert 'reelvani_storage_bytes_total{business_id="biz-1"} 1048576' in text
    assert 'reelvani_ai_cost_micro_total{provider="openai"} 250' in text
    assert 'reelvani_ai_requests_total{provider="openai",status="error"} 1' in text
    assert 'reelvani_cache_events_total{cache="plans",result="hit"} 1' in text


def test_metrics_and_autoscale_endpoints_plus_sentry_noop() -> None:
    registry.set_queue_depth("render", 26)
    client = TestClient(app)
    m = client.get("/metrics")
    assert m.status_code == 200
    assert m.headers["content-type"].startswith("text/plain")
    assert "reelvani_http_request_duration_seconds" in m.text

    auto = client.get("/metrics/autoscale")
    assert auto.status_code == 200
    assert auto.json()["scale_up_recommended"] is True
    assert auto.json()["queues"]["render"] == 26
    registry.set_queue_depth("render", 0)

    assert init_sentry("", "test") is False


def test_alert_rules_and_k6_scripts_exist() -> None:
    root = Path(__file__).resolve().parents[3]
    alerts = (root / "infra" / "prometheus" / "alerts.yml").read_text(encoding="utf-8")
    assert "ReelvaniQueueDepthHigh" in alerts
    assert "for: 5m" in alerts
    assert "> 0.05" in alerts
    assert "> 0.8" in alerts

    for name in ("browse_500.js", "uploads_100.js", "render_queue_200.js"):
        assert (root / "infra" / "k6" / name).exists(), f"missing k6 script {name}"
