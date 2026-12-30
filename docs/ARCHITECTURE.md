# Architecture and Scale Rules

ReelVani (by Gajera Innovations) Phase 1 architecture. Every feature must follow the permanent rules in `AGENTS.md`.

```mermaid
flowchart LR
  Browser["Next.js PWA (apps/web)"] -->|"Presigned PUT/GET (<=15m)"| Storage["S3-compatible Storage (VPS first, R2 later)"]
  Browser -->|"HTTPS JSON + generated types"| Proxy["nginx + TLS / CDN (public pages & static assets)"]
  Proxy --> API["FastAPI async (apps/api)"]
  API -->|"App filter + RLS SET LOCAL"| PG["PostgreSQL 16+ (PgBouncer in prod)"]
  API -->|"Read cache & rate limits"| Redis["Redis Pool / Queue"]
  PG -->|"Transactional Outbox"| Dispatcher["Outbox Dispatcher"]
  Dispatcher --> Redis
  Redis --> Worker["Stateless Workers (apps/worker)"]
  Worker -->|"FFmpeg args list / Whisper"| Scratch["Ephemeral Scratch Disk"]
  Worker -->|"Uploads variants & MP4"| Storage
  Worker -->|"Exhausted retries"| DLQ["Dead-Letter Queue + Alert"]
```

## Repository layout
- `apps/web/`: Next.js App Router (TypeScript strict, Tailwind, PWA manifest, `src/lib/api-client.ts`, generated `src/lib/api-types.ts`)
- `apps/api/`: FastAPI async API (`app/{core,models,schemas,routers,services,deps}`, `alembic/`, `tests/`; existing `app/db/*` and `app/api/*` kept working)
- `apps/worker/`: Stateless job runner (`worker/{job.py,logging.py,runner.py}`, `worker/tasks/{transcribe,analyze,render,thumbnail}.py`, `tests/`)
- `packages/shared-contracts/`: JSON Schemas (`job`, `captions`, `error`) + exported `openapi.json` + generated `api-types.ts`
- `scripts/`: `dev_db.ps1`, `dev_db.sh`, `dev.sh`, `openapi-sync.sh`, `export_openapi.py`, `check_env_names.py`, `verify_media.py`, `backup-postgres.sh`
- `docs/`: `STATUS.md`, `ARCHITECTURE.md`, `API.md`, `DATABASE.md`, `MEDIA.md`, `SECURITY.md`, `DESIGN.md`, `PRODUCTION_READINESS.md`, `BUILD_PLAYBOOK.md`, `HANDOFF.md`, `WORK_LOG.md`, `INSTRUCTIONS_LOG.md`

## Core architecture principles
1. **Media never passes through the API**: Uploads and downloads use presigned URLs expiring in 15 minutes maximum. Local disk is scratch only; durable files live in S3-compatible object storage (Hostinger VPS first, Cloudflare R2 later).
2. **Non-destructive editing**: User edits are stored as EDL JSON. Rendering runs in workers only when the user taps Generate.
3. **Two-lock tenant isolation (PostgreSQL RLS)**: Every tenant table has `business_id`. App queries filter by `business_id` AND PostgreSQL enforces `ROW LEVEL SECURITY` + `FORCE ROW LEVEL SECURITY` using transaction-scoped `set_config('app.business_id', :id, true)`. Non-owner API/worker roles have NO `BYPASSRLS`.
4. **NO SQLite anywhere**: Local dev, tests, and CI all run on real PostgreSQL 16+ so RLS, `JSONB`, and `CHECK` constraints match production.
5. **Stateless horizontal scale**: API and worker processes hold no durable local state so instances can scale horizontally.
6. **Zero-AI Face Lock**: Never generate faces or voices; workers only edit what the user recorded. `"Tailored for [Business]"` appears only in preview frames, never exported MP4s (except the Free plan Reelvani mark).
7. **Generated contracts**: FastAPI publishes OpenAPI; `scripts/openapi-sync.sh` exports `packages/shared-contracts/openapi.json` and generates TypeScript types for `apps/web`.

## SaaS performance and scale rules (from AGENTS.md)

### 1. Concurrency and resilience
- Async, stateless FastAPI endpoints sized for thousands of concurrent active users.
- Async PostgreSQL connection pool (`asyncpg`) configured per instance via env (`DB_POOL_SIZE`, `DB_MAX_OVERFLOW`, `DB_POOL_RECYCLE`, `DB_POOL_PRE_PING`, `DB_POOL_TIMEOUT`), behind PgBouncer in production.
- Shared Redis connection pool (`REDIS_MAX_CONNECTIONS`, `REDIS_SOCKET_TIMEOUT_SECONDS`).
- Every outbound HTTP client enforces explicit connect/read/write/pool timeouts (`HTTP_TIMEOUT_SECONDS`) via `app/core/http_client.py`, plus retry with exponential backoff and jitter (circuit breaker added when external services are wired).

### 2. Caching and compression
- Static assets and signed media served via CDN with long cache and hashed filenames; public pages (landing, intro) cached at the edge.
- Never cache per-user responses on the CDN. Default API `Cache-Control` is `no-store`; safe GETs emit explicit `Cache-Control` and `ETag`.
- API read caching uses Redis with explicit namespaced keys, TTLs, and invalidation on write.
- Response compression middleware (`BrotliOrGZipMiddleware`) compresses eligible responses >= 500 bytes with Brotli (`br`) or GZip (`gzip`).

### 3. Images
- Never serve original uploads. Generate variants in workers on upload: logo (`64`/`128`/`256`), thumbnail (`320`), card (`640`), preview (`1080`) in WebP/AVIF with JPEG fallback.
- Render with explicit `width`/`height`, lazy loading, and blur placeholders.
- Budget: no image above 150 KB on mobile lists.

### 4. Python API targets
- No blocking work in the event loop (FFmpeg, Whisper, image transforms, and storage checks run off-loop or in workers).
- Response models include only required fields. Every list endpoint uses cursor-based pagination (max 50).
- Latency targets: p95 under 300 ms for reads, p95 under 500 ms for writes.
- Request-timing middleware emits structured JSON logs with `request_id` on every line and warns on slow requests over `SLOW_REQUEST_THRESHOLD_MS` (default 500 ms).

### 5. PostgreSQL 16+ rules
- Every query must use an index (`EXPLAIN` verified in tests for hot paths).
- No `SELECT *`, no queries inside loops (prevent N+1), keyset pagination rather than `OFFSET` on large tables.
- Short transactions, connection pooling (`PgBouncer` in prod), `log_min_duration_statement` and `pg_stat_statements` enabled.
- Live-safe migrations: add nullable column, backfill, then constrain; `CREATE INDEX CONCURRENTLY`.

### 6. Login and checkout
- Rate limit auth/OTP and payment endpoints per phone, IP, and device.
- Constant-time verification paths. Never block indefinitely on SMS/payment providers (timeouts and fallbacks).
- Payments are idempotent and confirmed only via signed webhooks. Monitor login and checkout success rates.

### 7. Background tasks (outbox, retries, DLQ)
- All slow or external work (renders, transcription, analysis, thumbnails, emails, SMS, receipts, usage metering, cleanup) runs in `apps/worker` (never inside an HTTP request).
- **Transactional outbox**: write domain state and outbox event in one DB transaction; a dispatcher enqueues the event to Redis so work is neither lost nor double-sent.
- Every job is idempotent, retryable with exponential backoff, and tracks states: `queued`, `running`, `partial`, `done`, `failed`, `cancelled`.
- Exhausted retries land in a dead-letter queue (DLQ) with alerting.

### 8. Per-feature budget
- Every feature records a `Performance` note in `docs/STATUS.md` covering queries per request, cache keys, and queue used.

## Portability, AI Gateway, multi-business, and Phase 1 VPS target
- **Portability (p1 to p9)**: portable SQL via SQLAlchemy 2 (only native `UUID`, `TIMESTAMPTZ`, `JSONB`, RLS policies, and `CREATE INDEX CONCURRENTLY` isolated in migrations or `db_compat`); UTF8, UTC `TIMESTAMPTZ`, unique index on `lower(email)`; app-generated UUIDv7 IDs; `VARCHAR` + `CHECK` instead of Postgres `ENUM`; metadata/storage keys only in PostgreSQL; backup, tested restore, per-business export, and storage migration scripts; no secrets or provider URLs in rows.
- **Database tooling (d1 to d3)**: `scripts/dev_db.ps1` (Windows) and `scripts/dev_db.sh` (Linux and VPS) create `reelvani` and `reelvani_test`, roles (`reelvani_owner`, `reelvani_app`, `reelvani_worker`), and local-only `dev_readonly` (`APP_ENV=local` guard); staging/prod GUI access only via SSH tunnel with audited RLS-bound read-only role; 12-month archive job for `usage_events`, `ai_usage`, and `audit_log`.
- **AI Gateway**: all AI calls go through `apps/api/app/ai` (tasks, provider adapters, ordered routing, fallback, circuit breaker, schema-validated JSON output, caching, per-business budgets, `ai_usage` log). Admin-only provider toggles (OpenAI, Gemini, Claude); customers toggle only per-business AI suggestions on/off; redacted transcript text only.
- **Multi-business**: one user can own many businesses (`tenant = business`). Active business from `X-Business-Id`, verified against `business_members` on every request; personal and business profiles are separate forms.
- **Deployment target (phase one)**: single Hostinger KVM VPS running Ubuntu LTS, `systemd` services with resource limits, `nginx` TLS reverse proxy, PostgreSQL and Redis on `localhost` only, only ports `22`, `80`, and `443` open.
