# Observability: Metrics, Sentry, Dashboards, and Alerts

## 1. Prometheus metrics (`GET /metrics`)
Exposed in standard `text/plain; version=0.0.4` format (zero PII labels):
- `reelvani_http_requests_total{method,path,status}`
- `reelvani_http_request_duration_seconds{method,path,le}` (buckets up to 10 s)
- `reelvani_queue_depth{queue="media|asr|render"}` (autoscaling signal)
- `reelvani_job_stage_duration_seconds{stage}`
- `reelvani_render_failures_total{error_code}`
- `reelvani_storage_bytes_total{business_id}`
- `reelvani_ai_cost_micro_total{provider}`
- `reelvani_ai_requests_total{provider,status="ok|error"}`
- `reelvani_cache_events_total{cache,result="hit|miss"}`

## 2. Worker autoscaling signal (`GET /metrics/autoscale`)
Returns JSON `{queues: {media, asr, render}, total_pending, scale_up_recommended}` so host scripts or systemd timers can scale render worker count when queue depth exceeds `25` pending jobs.

## 3. Dashboards (Grafana panels)
1. **API Latency & Errors**: `histogram_quantile(0.95, sum(rate(reelvani_http_request_duration_seconds_bucket[5m])) by (le))` and 5xx ratio.
2. **Queue Depth & Wait**: `reelvani_queue_depth` grouped by `queue`.
3. **Render Health**: `reelvani_render_failures_total` by `error_code` and `reelvani_job_stage_duration_seconds` avg by `stage`.
4. **AI Spend & Reliability**: `increase(reelvani_ai_cost_micro_total[24h])` and error rate per `provider`.
5. **Storage Footprint**: `sum(reelvani_storage_bytes_total)` and top businesses.
6. **Cache Hit Rate**: `sum(rate(reelvani_cache_events_total{result="hit"}[5m])) / clamp_min(sum(rate(reelvani_cache_events_total[5m])), 1)`.

## 4. Alert rules (`infra/prometheus/alerts.yml`)
- `ReelvaniQueueDepthHigh`: `reelvani_queue_depth > 25` for `5m` (warning)
- `ReelvaniRenderFailureRateHigh`: failure rate `> 5%` for `5m` (critical)
- `ReelvaniApiLatencyP95High`: p95 API latency `> 800 ms` for `5m` (warning)
- `ReelvaniAiProviderFailureRateHigh`: AI provider failure rate `> 5%` for `5m` (warning)

## 5. Sentry error tracking
- Controlled strictly via env vars: `SENTRY_DSN` (API and worker), `NEXT_PUBLIC_SENTRY_DSN` (web).
- `send_default_pii=False` on all server SDK initializers. When unset, Sentry initialization is a clean no-op.
