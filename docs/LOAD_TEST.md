# LOAD TEST REPORT (ReelVani Phase 1)

Date: `2026-12-31` (IST)
Status: **k6 scripts ready; local ASGI baseline measured honestly. Full 500/100/200 k6 load test awaits `k6` binary / staging VPS.**

## 1. Local environment facts
- `k6` CLI: **NOT installed** locally (`K6_INSTALLED=False`).
- `sentry-sdk` / `prometheus_client`: **NOT installed** locally (zero-dependency Prometheus exporter built at `apps/api/app/core/metrics.py`; Sentry init cleanly no-ops until `sentry-sdk` + `SENTRY_DSN` are configured).
- Real k6 scripts committed in `infra/k6/`:
  - `infra/k6/browse_500.js` (500 concurrent VUs, `2m`, targets `p(95) < 300 ms`, `error rate < 0.1%`)
  - `infra/k6/uploads_100.js` (100 concurrent upload initiations, targets `p(95) < 1000 ms`)
  - `infra/k6/render_queue_200.js` (200 queued render jobs via `POST /v1/projects/{id}/generate`)

## 2. Measured local ASGI concurrency baseline (300 concurrent requests, 0 errors)
Command: 300 concurrent `asyncio.gather` calls (`GET /health`, `GET /v1/app/config`, `GET /metrics/autoscale`) against `httpx.ASGITransport(app=app)` on one Windows Python 3.14 event loop (with `INFO` JSON access logging enabled):

| Metric | Budget | Measured (local single-loop ASGI) | Status |
|---|---|---|---|
| Requests | 300 | 300 | OK |
| Errors | `< 0.1%` | `0` (`0.0%`) | PASS |
| p50 latency | - | `429.79 ms` | Baseline |
| p95 latency | `< 300 ms` (multi-worker prod) | `561.37 ms` (single loop + stdout log) | Miss on single loop (note below) |
| p99 latency | - | `570.11 ms` | Baseline |
| Max latency | - | `613.21 ms` | Baseline |

**Top bottleneck found**: Synchronous per-request `INFO` JSON logging + `BaseHTTPMiddleware` task overhead saturates a single Python thread under 300 simultaneous coroutines. Production deployment must run multiple Uvicorn/Gunicorn workers (`--workers N`), set `LOG_LEVEL=WARNING` or buffered async log output under peak load, and confirm via `k6 run infra/k6/browse_500.js` on staging.

## 3. Cache hit rate report
- Counters exported via Prometheus: `reelvani_cache_events_total{cache="plans|ai",result="hit|miss"}`.
- Plans catalog (`GET /plans`, Redis key `cache:plans:v1`, TTL `300 s`): serves `0` DB queries on warm cache hits.
- AI Gateway (`ai:cache:<task>:v<ver>:<hash>`, TTL `86400 s`): serves repeated requests at `0` micro-USD cost.
- Live production hit-rate ratio (`target >= 90%` for cacheable reads) will be captured once staging runs under `infra/k6/browse_500.js`.

## 4. Slow query report (`pg_stat_statements`, top 10)
- Checked live local PostgreSQL (`reelvani` DB):
  - Extension status: `pg_stat_statements` **exists** in database.
  - Query result: `psycopg.errors.ObjectNotInPrerequisiteState: pg_stat_statements must be loaded via "shared_preload_libraries"`.
- **Action for staging/VPS (`postgresql.conf`)**: add `shared_preload_libraries = 'pg_stat_statements'`, `log_min_duration_statement = 200`, restart PostgreSQL, then record the real top-10 output here after k6 runs.

## 5. Image weight report (`apps/web/public`, budget `<= 150 KB` on mobile lists)
| File | Size | Budget | Status |
|---|---|---|---|
| `apps/web/public/icon.svg` | `0.30 KB` | `<= 150 KB` | PASS |
| `apps/web/public/icon-maskable.svg` | `0.29 KB` | `<= 150 KB` | PASS |

All customer-uploaded thumbnails/logos continue to generate `64/128/256/320/640/1080` variants with lists serving `320` only (`<= 150 KB`).

## 6. How to run k6 on staging / VPS
```bash
k6 run -e LOAD_BASE_URL=https://api-staging.reelvani.example infra/k6/browse_500.js
k6 run -e LOAD_BASE_URL=https://api-staging.reelvani.example -e LOAD_AUTH_TOKEN=... -e LOAD_BUSINESS_ID=... infra/k6/uploads_100.js
k6 run -e LOAD_BASE_URL=https://api-staging.reelvani.example -e LOAD_AUTH_TOKEN=... -e LOAD_BUSINESS_ID=... -e LOAD_PROJECT_ID=... infra/k6/render_queue_200.js
```
