# AGENTS.md: permanent engineering rules for ReelVani (by Gajera Innovations)

Follow these rules in every task. If a requirement is unclear, ask before building.
Newest explicit instruction wins when older docs conflict; keep `docs/PROMPT_REELVANI.md` and `docs/BUILD_PLAYBOOK.md` in sync once conflicts are confirmed.

## Session startup and tracking
- Read `docs/STATUS.md`, `docs/HANDOFF.md`, `docs/PROMPT_REELVANI.md` (Part 1), and the top 5 entries of `docs/WORK_LOG.md` at the start of every session.
- Append every user instruction (verbatim, timestamped, formatted with actions, status, and verification results) to `docs/INSTRUCTIONS_LOG.md` in order from start to end. Never delete old entries.
- Update `docs/STATUS.md` at the end of every task with what was done, what is next, and its `Performance` note.
- Keep `docs/HANDOFF.md` current when a step finishes or project state changes, and log exact verification command outputs in `docs/WORK_LOG.md`.

## Product scope
- **Phase 1 only**: onboarding (business details, logo, brand memory) + video editing (import/record, non-destructive editor, generate, progress, download, share).
- **Out of scope (do not add)**: Phases 2 to 4 (templates, scheduling, ads).

## Stack
- **Web (Phase 1 customer app, landing, and admin)**: Next.js (App Router, TypeScript strict, Tailwind, PWA) in `apps/web`, mobile-first at 390 px and responsive to 1440 px. Customer screens, landing page, and admin panel all live in `apps/web` for Phase 1. Flutter (`apps/mobile`) is deferred (not rejected) as a later option once real users ask for a store app; do not create `apps/mobile` now.
- **API**: FastAPI + SQLAlchemy 2 (async, `asyncpg`) + Alembic in `apps/api`. Every feature is finished and tested through the API first.
- **Database**: PostgreSQL 16 or newer (UTF8, `TIMESTAMPTZ` UTC, `JSONB`, RLS).
- **Queue**: Redis queue.
- **Storage**: S3-compatible object storage (on the same Hostinger VPS to start, Cloudflare R2 later).
- **Workers**: FFmpeg (arg lists only) + Whisper workers (`apps/worker` / `segments/*`).
- **Local dev**: No Docker for local dev.
- **NO SQLITE anywhere**: not for local dev, not for tests, not for caching. Everything, including the test suite and CI, runs on real PostgreSQL 16+ so behavior matches production (row-level security, `JSONB`, `CHECK` constraints).

## Canonical names (use exactly, never invent variants)
- **Databases**: `reelvani`, `reelvani_test`.
- **Roles**: `reelvani_owner` (owns schema, runs Alembic only), `reelvani_app` (API runtime), `reelvani_worker` (worker runtime), `dev_readonly` (LOCAL ONLY).
- **RLS setting**: `app.business_id`.
- **Env vars**: `DATABASE_URL` (runtime, `reelvani_app`), `MIGRATION_DATABASE_URL` (`reelvani_owner`, Alembic only), `TEST_DATABASE_URL` (`reelvani_test`).
- **Local DB scripts**: `scripts/dev_db.ps1` (Windows) and `scripts/dev_db.sh` (Linux and VPS).

## Architecture rules
1. Videos never pass through the API. Upload and download use presigned URLs.
2. Local disk is scratch only. Durable files live in object storage.
3. Edits are an EDL JSON (non-destructive). Render only when the user taps Generate.
4. Every job is idempotent, retryable, and has states: `queued`, `running`, `partial`, `done`, `failed`, `cancelled`.
5. Every tenant table has `business_id` and every query filters by it in app code AND PostgreSQL row-level security enforces it as a second lock (see **Tenant isolation rules**). Add tests for cross-tenant access.
6. API and workers are stateless so they can be scaled by adding instances.
7. Contracts live in `packages/shared-contracts` (OpenAPI generated). The web app uses generated types, never hand-written ones.
8. URLs are built only in `apps/api/app/core/config.py`, `apps/api/app/core/urls.py`, `apps/web/src/lib/env.ts`, and `apps/web/src/lib/urls.ts`. All browser API calls go through `apps/web/src/lib/api-client.ts`.

## Security rules
- Input validation on every endpoint.
- Rate limits on auth, upload, generate, and webhooks.
- Short-lived access JWT + rotating refresh token.
- Secrets only in env; no secrets in git or `NEXT_PUBLIC_` variables (`scripts/check_env_names.py`).
- File type and size checks by magic bytes (not file extension).
- Signed URLs expire in 15 minutes maximum.
- Audit log for auth and export events.
- No PII in logs.
- Customer media is private and keyed by business/tenant prefix.
- AI provider keys live only in the server env file (permissions `600`), never in the database, the browser, or git.

## Product rules
- Zero em dashes in any UI copy or docs.
- No fake urgency timers.
- No customer-blame copy.
- Reassurance line where posting or exporting is mentioned: `"Nothing posts without your approval. Easy undo anytime."`
- Zero-AI Face Lock: never generate faces or voices, only edit what the user recorded.
- `"Tailored for [Business]"` appears in preview frames only, NEVER in exported MP4s (except the Free plan Reelvani mark).

## Design rules
- Canvas: stone `#F6F6F4`; cards: white `#FFFFFF`; ink: `#111827`.
- Primary CTA: ONE orange `#F97316` button per screen.
- Accents: violet `#6D28D9` for AI and Policy Shield accents; green `#059669` for brand tint accents where needed.
- Obsidian `#0B0F19` ONLY around the 9:16 video stage.
- Fonts: Nunito (headings), Plus Jakarta Sans (body), Noto Sans Devanagari and Noto Sans Gujarati (regional text).
- Tap targets: 44px minimum.
- Follow the approved design at https://claude.ai/artifact/LVUqrKDV6JsHRLLnAzzSNP screen by screen.

## Performance rules (SaaS standard, apply to every task)
- **a. Concurrency**: Design for thousands of users active at the same moment. API is async and stateless, DB pool sized per instance, every external call has a timeout, retry with backoff, and a circuit breaker.
- **b. Caching**: Static assets and signed media on a CDN with long cache and hashed filenames; public pages (landing, intro) cached at the edge; API reads cached in Redis with explicit keys, TTLs, and invalidation on write; never cache anything per-user on the CDN; `ETag` and `Cache-Control` on GET endpoints.
- **c. Images**: Never serve originals. Generate variants on upload (logo 64/128/256, thumb 320, card 640, preview 1080) in WebP/AVIF with JPEG fallback, serve with `width`/`height` set, lazy loading, and blur placeholders. Budget: no image above 150 KB on mobile lists.
- **d. Python API**: Async endpoints, no blocking calls in the event loop (FFmpeg, Whisper, image work run in workers), response models with only needed fields, cursor-based pagination on every list (max 50), gzip/brotli, no N+1 queries, p95 under 300 ms for reads and 500 ms for writes.
- **e. PostgreSQL**: Every query has an index it uses (verify with `EXPLAIN` in tests for hot paths), no `SELECT *`, no queries inside loops, keyset pagination not `OFFSET` for large tables, short transactions, connection pooling (`PgBouncer` in production), `log_min_duration_statement` and `pg_stat_statements` on, migrations safe for live traffic (add nullable column, backfill, then constrain; `CREATE INDEX CONCURRENTLY`).
- **f. Login and checkout**: OTP and payment endpoints are rate limited per phone, IP, and device, run in constant-time paths, never block on third parties (SMS and payment calls have timeouts and fallbacks), payments are idempotent and confirmed only by signed webhook, login/checkout success rate is a monitored metric.
- **g. Background tasks**: Anything slow or external (renders, transcription, SMS, emails, receipts, usage metering, cleanup, thumbnails) runs in workers, never inside a request. Use the transactional outbox pattern: write the event in the same DB transaction, a dispatcher enqueues it so nothing is lost or sent twice. Each task is idempotent, has retries, a dead-letter queue, and an alert.
- **h. Per-feature budget**: Every feature ships with its budget. Add a short `Performance` note to `docs/STATUS.md` (queries per request, cache keys, queue used).

## Portability rules (data must be easy to export and move)
- **p1. Portable SQL**: PostgreSQL is the system of record, but app code uses portable SQL through SQLAlchemy 2. No stored procedures, triggers, extensions required for core logic, or Postgres-only functions in app code. Business logic lives in Python. The only Postgres-specific features allowed are native `UUID`, `TIMESTAMPTZ`, `JSONB`, row-level security policies, and `CREATE INDEX CONCURRENTLY`, each kept inside migrations or one `db_compat` module.
- **p2. Encoding, timestamps, email uniqueness**: UTF8 encoding. All timestamps are `TIMESTAMPTZ` stored in UTC. Email uniqueness through a unique index on `lower(email)`.
- **p3. Portable IDs**: IDs are UUIDv7 generated in the app and stored in the native `UUID` type.
- **p4. No Postgres ENUM types**: Use `VARCHAR` plus a `CHECK` constraint (read every `enum[...]` in the schema as that). `JSONB` only for flexible blobs (EDL, options), never for data we query or join on.
- **p5. Reproducible schema**: Every schema change is an Alembic migration in git. The database can always be rebuilt from migrations plus a data dump.
- **p6. No media blobs in DB**: Video, audio, and images NEVER live in PostgreSQL. The DB stores metadata and storage keys only. Files live in S3-compatible storage (R2, S3, MinIO, Garage), so storage is movable by copying a bucket.
- **p7. Clean naming**: Foreign keys explicit, table and column names `lower_snake_case` ASCII, no reserved words.
- **p8. Backup and export scripts**: Provide scripts for full logical backup, restore test, per-business data export, and provider-to-provider migration. A restore is only real once it has been tested.
- **p9. No secrets or provider URLs in rows**: Store secrets and provider-specific URLs in env config, never in database rows.

## Tenant isolation rules (PostgreSQL row-level security as a second lock)
- **t1. RLS enabled and forced**: Every tenant table has `business_id`. `ENABLE` and `FORCE ROW LEVEL SECURITY` on each, with a policy `USING` and `WITH CHECK` on `business_id = NULLIF(current_setting('app.business_id', true), '')::uuid`. If the setting is empty or missing, the policy must return zero rows.
- **t2. Roles**: The API connects as `reelvani_app` and workers as `reelvani_worker`: both non-owner, `rolsuper = false`, `rolbypassrls = false`, no `CREATE`, `ALTER`, or `DROP`. Migrations run only as `reelvani_owner` through `MIGRATION_DATABASE_URL`.
- **t3. Transaction-scoped setting**: Each request and each job sets the active business inside its transaction with `set_config('app.business_id', :id, true)` (same as `SET LOCAL`). Never a session-level `SET`, because a pooled connection that keeps it would leak one customer's tenant into the next request. PgBouncer runs in transaction mode.
- **t4. Isolation tests & CI**: With `app.business_id` set to A, a raw `SELECT` on every tenant table returns zero rows of business B; with nothing set, zero rows at all; `INSERT` with business B's id while A is set fails (`WITH CHECK`); `reelvani_app` and `reelvani_worker` cannot `CREATE`, `ALTER`, or `DROP`; two requests on the same pooled connection never see each other's tenant. CI fails if a new tenant table has no policy.
- **t5. Cross-tenant jobs**: Outbox dispatcher, usage rollups, and the admin AI panel must NOT use a `bypassrls` role inside the app. Give them narrow policies for only the tables they need, or a separate low-privilege role, and list it in `docs/SECURITY.md`.
- **t6. Non-tenant tables**: Tables without `business_id` (`users`, `plans`, `otp_codes`, `refresh_tokens`, `admin_users`, `ai_routes`, `ai_provider_settings`, `prompt_templates`) get explicit policies or are reachable only through a checked code path. List each one in `docs/SECURITY.md`.
- **t7. Two locks**: RLS is the second lock, not the only one. Keep the app-level `business_members` check.

## Database tooling rules
- **d1. Local setup**: Local setup works offline from one command: `scripts/dev_db.ps1` on Windows and `scripts/dev_db.sh` on Linux create the databases `reelvani` and `reelvani_test`, the roles `reelvani_owner`, `reelvani_app`, `reelvani_worker`, and a LOCAL-ONLY `dev_readonly` role (`SELECT` only, `BYPASSRLS` so DBeaver can see all tenants on a developer machine), run migrations and seed. The scripts refuse to create `dev_readonly` when `APP_ENV` is not `local`. `dev_readonly` must never exist in staging or production.
- **d2. GUI browsing (`docs/DATABASE.md`)**: Explains how to browse with DBeaver or pgAdmin: locally with `dev_readonly`; in staging or production only through an SSH tunnel with an audited, time-limited read-only role that is subject to RLS (set `app.business_id` in the session to look at one business) and a separate audited support role for exceptions. The database port is never exposed to the public internet. Never connect a GUI with the owner or app role, and never run manual `UPDATE` or `DELETE` from a GUI on production.
- **d3. Archiving**: Large append-only tables (`usage_events`, `ai_usage`, `audit_log`) get a scheduled job that archives rows older than 12 months to compressed files in storage. Declarative monthly partitioning is allowed later if needed, not in Phase 1.

## Deployment target (phase one)
- Single Hostinger KVM VPS running Ubuntu LTS.
- Services run under `systemd` with resource limits, `nginx` as reverse proxy with TLS.
- PostgreSQL and Redis listen on `localhost` only. Only ports `22`, `80`, and `443` are open.
- Storage is accessed only through the S3-compatible storage interface so the backend can move to Cloudflare R2 by changing env vars.
- Nothing may assume the DB, files, or workers share a machine beyond env configuration.

## AI, multi-business, and outbox rules
- AI: all AI calls go through one AI Gateway (`apps/api/app/ai`) with tasks, provider adapters, ordered routing, fallback, circuit breaker, schema-validated JSON output, caching, per-business budgets and an `ai_usage` log. Providers (OpenAI, Gemini, Claude) are enabled or disabled only by an admin in an admin panel (separate admin role, two-step login, audit log). Customers never choose a provider; they only get a per-business "AI suggestions" on/off. Never send video or audio to an LLM, only redacted transcript text.
- Multi-business: one user can own many businesses. Tenant = business (`business_id`). The active business comes from the `X-Business-Id` header and is checked against `business_members` on every request. Personal profile (first name, last name, email, mobile) and business profile (name, address, logo, mobile, description) are separate forms.
- Background tasks use a transactional outbox, never inline in requests.

## Scope and production readiness
- Before building any feature, read `docs/PRODUCTION_READINESS.md`.
- Build only the P0 rows in the phase you are on. Do not build P2 or Skip rows.
- Add nothing that is not in the current prompt.
- Quota writes are atomic. Admin writes need a CSRF token. No mock data in production code.

## Workflow rules
- Work one step at a time.
- Small commits with conventional messages.
- Tests for every endpoint and worker.
- Never mark a step done without running the checks and showing the output.
- Update `docs/STATUS.md` at the end of every task with what was done and what is next.
- If a requirement is unclear, ask before building.
