# ReelVani Phase 1: Build Playbook (Antigravity prompts)

Owner: Siddharth Gajera, Gajera Innovations, Surat.
Last updated: 2026-12-30 (v3, reconciled with the setup guide and the RLS checklist).
Rule for resuming: read "Status log" at the bottom first, then continue from the first unchecked step.

Companion docs in this Project (if anything conflicts, the built code wins, then this playbook, then the companions):
- claude/reelvani-setup-connectivity-guide.md : local Windows setup, connectivity map, DBeaver, Hostinger order of work.
- claude/reelvani-db-postgres-decision.md : PostgreSQL role and row-level security checklist, gate before Prompt 2.

## 1. Where we are (facts only)

- Phase 1 design is DONE (mobile + web in one artifact): https://claude.ai/artifact/LVUqrKDV6JsHRLLnAzzSNP
  - 69 boards: 5 intro slides, auth + OTP, business details, logo, import, record, editor, 7 edit tools (trim dead air, jump cut, punch-in, swap clip, voiceover, captions, audio EQ), export quality, Policy Shield, hook fix, generate options, progress, cancel, failed + retry, ready + download, share sheet, Your Studio, gallery + folders, marketing landing page, flow map.
- Personalization spec applies to every screen: greet by name, brand chips ("Your memory"), concierge copy, "Tailored for [Business]" mark in PREVIEW frames only, never in exported MP4.
- Code: initial scaffold exists per Siddharth's notes (reelvani/ with apps/web, apps/api, segments, packages/shared-contracts). The build runs on PostgreSQL (Antigravity log entries 21 and 22). Nothing below is confirmed finished until its box in the status log is ticked.
- Canonical names (use these exactly): database `reelvani`, test database `reelvani_test`; roles `reelvani_owner` (migrations only), `reelvani_app` (API), `reelvani_worker` (workers), `dev_readonly` (LOCAL ONLY); RLS setting `app.business_id`; env vars DATABASE_URL, MIGRATION_DATABASE_URL, TEST_DATABASE_URL.
- Open decision: is watermark-free export free or paid? (affects pricing, export screen, quota code). Default used below: Free = 3 videos/month with Reelvani mark on export; Studio = watermark-free. Change in Step 12 if he decides otherwise.
- HOSTING DECISION (2026-12-30): everything starts on ONE Hostinger KVM VPS (Ubuntu, India region): PostgreSQL, API, web, Redis, workers and file storage on the same server, managed with systemd, no Docker. DBeaver connects through an SSH tunnel. KVM 2 (2 vCPU, 8 GB, 100 GB NVMe) is the minimum for a pilot, KVM 4 (4 vCPU, 16 GB, 200 GB) is recommended once rendering real videos. These specs and prices were not re-verified when written and Hostinger changes them often, so confirm on Hostinger's own plan page, including the renewal price, before buying. Shared or Business web hosting CANNOT run this stack. Storage sits behind an S3-compatible interface so moving files to Cloudflare R2 later is a config change.
- Phases 2, 3, 4 are NOT in scope until Phase 1 is live and used by real shop owners.

## 2. Scale architecture (what "any number of users and videos" really means)

No system handles "any number". It handles load by adding machines, and the bill grows with usage. Video rendering is the cost driver, not the web app. Design so that more users = add more workers, never rewrite.

| Layer | Choice | Why it scales |
|---|---|---|
| Web | Next.js (PWA, responsive, mobile + desktop in one codebase) | Stateless, put behind CDN |
| API | FastAPI, stateless, JWT, behind a load balancer | Add instances freely |
| DB | PostgreSQL 16+ + PgBouncer pooling, indexes on business_id, row-level security, read replica later | Metadata only, never video bytes |
| Storage | S3-compatible object storage: Garage or MinIO on the same Hostinger VPS to start, Cloudflare R2 later by changing env vars | Videos never touch the API process; moving storage later is a config change, not a rewrite |
| Upload | Browser/phone uploads straight to storage with presigned multipart URLs | API never carries video traffic |
| Queue | Redis + a worker framework (arq or Celery) | Jobs wait in line instead of crashing the server |
| Workers | Separate stateless processes: transcode, transcribe, render | Autoscale on queue depth, CPU workers first, GPU only if Whisper is too slow |
| AI | One internal AI Gateway, many providers behind it (Prompt 6b) | Swap or switch providers without touching features |
| Delivery | CDN + signed expiring URLs | Downloads never hit the API |
| Realtime | Server-sent events for progress | Cheap, works through proxies |
| Limits | Per-user concurrency + monthly quota + rate limits | Protects cost and fair use |

Rules that make this true:
1. Local disk is scratch only. Every durable file lives in object storage.
2. Edits are non-destructive: store an EDL (edit decision list, JSON). Render only on Generate.
3. Every job is idempotent, retryable, and has a state machine: queued, running, partial, done, failed, cancelled.
4. Every tenant row carries business_id (the business is the tenant). Every query filters on it, and PostgreSQL row-level security enforces it a second time.
5. No Docker for local dev (his choice). For deploy, containerize or use systemd, but keep workers stateless.

### Performance standards (checked at every step)

| Concern | ReelVani standard | Budget |
|---|---|---|
| Many users at the same time | Stateless API and workers, async IO, pooled DB, autoscale on CPU and queue depth | 1,000 concurrent users on 2 API instances before adding more |
| Page caching | CDN for web assets and public pages, Redis for API reads, Cache-Control and ETag, explicit invalidation | Landing and intro pages served from edge, 95%+ cache hit |
| Image sizes (logo, thumbnails, covers, gallery) | Variants generated at upload, WebP/AVIF, lazy load, fixed dimensions | List images under 150 KB, no layout shift |
| Python API efficiency | Async, thin responses, pagination, no N+1, heavy work in workers | p95 reads under 300 ms, writes under 500 ms |
| PostgreSQL queries | Indexed hot paths, EXPLAIN in tests, keyset pagination, short transactions, pg_stat_statements and slow query log | No query over 100 ms at 1M rows |
| Login and payment | Rate limits, timeouts on SMS and payment providers, idempotent webhooks | OTP send under 2 s, login success rate over 98% |
| Background tasks (render, SMS, emails, usage, cleanup) | Queue + worker, transactional outbox, retries, dead-letter, alerts | Queue wait under 60 s for media, under 5 min for render at normal load |

The budgets are starting targets from standard practice, not measured on ReelVani yet. Load tests in Prompt 14 replace them with real numbers.

## 2b. DECISION 2026-12-30 (v6): customer app is Flutter, backend first

- Customer app: Flutter (Android first, iOS later). Replaces the Next.js PWA for customers. Next.js stays ONLY for the landing page (SEO, Flutter web is poor at it) and the admin panel (Prompt 17).
- Build order: backend only until the gate below passes. No Flutter code before that. Prompts 4 and 11 build the API part only; their UI parts move to the Flutter phase.
- Backend gate: all of Prompts 0 to 3, 5, 6, 6b, 7 to 10, 12, 13, 14, 15, 16 pass their verify gates, and a script (curl or pytest) can run the full flow with no UI: OTP sign in, create business, upload, generate, poll progress, download, quota hit, ticket create.
- Mobile rules the backend must follow now:
  1. Token auth for the app: short access token plus rotating refresh token, device id on every session, revoke per device. Cookies and CSRF apply to the admin web only.
  2. OpenAPI is the contract. Generate the Dart client from it in CI so the app can never drift. API versioned under /v1, with a minimum supported app version endpoint and a forced-update response.
  3. Uploads: resumable (S3 multipart with presigned parts or tus), safe to resume after the app is killed or the network drops.
  4. Progress: polling every 3 s with backoff, plus push (FCM) when a render finishes. Store device push tokens in a table (add in Prompt 16 migration).
  5. Idempotency key on every write the app can retry.
  6. Account deletion must work from inside the app (Play and App Store both require it).
  7. Billing: digital subscriptions bought inside a store app normally have to use Google Play Billing or Apple in-app purchase, not Razorpay. [Likely] Billing is off in the pilot, so just keep plans and subscriptions provider-neutral (provider, external_id, receipt fields) and re-check the store rules before turning billing on.
  8. Small responses, ETags and pagination: the app is on mobile data.
- Open Flutter decisions (later): state management (Riverpod suggested), local video processing on device vs server only, Android first vs both.

## 3. Prompt 0 to 15c

How to use: run ONE prompt per Antigravity session, in order. After each, run the "Verify" commands. Do not start the next step until verify passes. Paste the Prompt 0 text into the repo as `AGENTS.md` first. If you already pasted an older Prompt 0, paste this one again (it replaces the old one).

Order of work: 0, 1, 1b, (gate: RLS checklist), 2, 3, 4, 5, 6, 6b, 7, 8, 9, 10, 11, 12, 13, 14, 15, 15b, 15c.

### Prompt 0: Project rules (one time)

```
You are the lead engineer on ReelVani by Gajera Innovations. Create AGENTS.md at the repo root with these permanent rules, and follow them in every later task.

PRODUCT: Phase 1 only = onboarding (business details, logo, brand memory) + video editing (import/record, non-destructive editor, generate, progress, download, share). Phases 2 to 4 (templates, scheduling, ads) are OUT OF SCOPE. Do not add them.

STACK: Next.js (App Router, TypeScript, PWA) web; FastAPI + SQLAlchemy 2 (async, asyncpg) + Alembic API; PostgreSQL 16 or newer; Redis queue; S3-compatible object storage (on the same Hostinger VPS to start, Cloudflare R2 later); FFmpeg + Whisper workers. No Docker for local dev. NO SQLITE anywhere: not for local dev, not for tests, not for caching. Everything, including the test suite and CI, runs on real PostgreSQL 16+ so behaviour matches production (row-level security, JSONB, CHECK constraints).

CANONICAL NAMES (use exactly, never invent variants): database reelvani, test database reelvani_test. Roles: reelvani_owner (owns schema, runs Alembic only), reelvani_app (API runtime), reelvani_worker (worker runtime), dev_readonly (LOCAL ONLY). RLS setting: app.business_id. Env vars: DATABASE_URL (runtime, reelvani_app), MIGRATION_DATABASE_URL (reelvani_owner, Alembic only), TEST_DATABASE_URL (reelvani_test). Local DB scripts: scripts/dev_db.ps1 (Windows) and scripts/dev_db.sh (Linux and VPS).

ARCHITECTURE RULES:
1. Videos never pass through the API. Upload and download use presigned URLs.
2. Local disk is scratch only. Durable files live in object storage.
3. Edits are an EDL JSON (non-destructive). Render only when the user taps Generate.
4. Every job is idempotent, retryable, has states: queued, running, partial, done, failed, cancelled.
5. Every tenant table has business_id and every query filters by it in app code AND PostgreSQL row-level security enforces it as a second lock (see TENANT ISOLATION RULES). Add tests for cross-tenant access.
6. API and workers are stateless so they can be scaled by adding instances.
7. Contracts live in packages/shared-contracts (OpenAPI generated). The web app uses generated types, never hand-written ones.

SECURITY RULES: input validation on every endpoint, rate limits, short-lived access JWT + rotating refresh token, secrets only in env, no secrets in git, file type and size checks by magic bytes, signed URLs expire in 15 minutes, audit log for auth and export events, no PII in logs. AI provider keys live only in the server env file (permissions 600), never in the database, the browser or git.

PRODUCT RULES: Zero em dashes in any UI copy. No fake urgency timers. No customer-blame copy. Reassurance line where posting or exporting is mentioned: "Nothing posts without your approval. Easy undo anytime." Zero-AI Face Lock: never generate faces or voices, only edit what the user recorded. "Tailored for [Business]" appears in preview frames only, NEVER in exported MP4s (except the Free plan Reelvani mark).

DESIGN RULES: stone #F6F6F4 canvas, white cards, ink #111827, one orange #F97316 primary CTA per screen, violet #6D28D9 for AI and Policy Shield accents, obsidian #0B0F19 only around the 9:16 video stage. Nunito headings, Plus Jakarta Sans body, Noto Sans Devanagari and Gujarati for regional text. Tap targets 44px minimum. Follow the design at https://claude.ai/artifact/LVUqrKDV6JsHRLLnAzzSNP screen by screen.

PERFORMANCE RULES (SaaS standard, apply to every task):
a. Concurrency: design for thousands of users active at the same moment. API is async and stateless, DB pool sized per instance, every external call has a timeout, retry with backoff and a circuit breaker.
b. Caching: static assets and signed media on a CDN with long cache and hashed filenames; public pages (landing, intro) cached at the edge; API reads cached in Redis with explicit keys, TTLs and invalidation on write; never cache anything per-user on the CDN; ETag and Cache-Control on GET endpoints.
c. Images: never serve originals. Generate variants on upload (logo 64/128/256, thumb 320, card 640, preview 1080) in WebP/AVIF with JPEG fallback, serve with width/height set, lazy loading and blur placeholders. Budget: no image above 150 KB on mobile lists.
d. Python API: async endpoints, no blocking calls in the event loop (ffmpeg, Whisper, image work run in workers), response models with only needed fields, pagination on every list (cursor based, max 50), gzip/brotli, no N+1 queries, p95 under 300 ms for reads and 500 ms for writes.
e. PostgreSQL: every query has an index it uses (verify with EXPLAIN in tests for hot paths), no SELECT *, no queries inside loops, keyset pagination not OFFSET for large tables, short transactions, connection pooling (PgBouncer in production), log_min_duration_statement and pg_stat_statements on, migrations safe for live traffic (add nullable column, backfill, then constrain; CREATE INDEX CONCURRENTLY).
f. Login and checkout: OTP and payment endpoints are rate limited per phone, IP and device, run in constant time paths, never block on third parties (SMS and payment calls have timeouts and fallbacks), payments are idempotent and confirmed only by signed webhook, login/checkout success rate is a monitored metric.
g. Background tasks: anything slow or external (renders, transcription, SMS, emails, receipts, usage metering, cleanup, thumbnails) runs in workers, never inside a request. Use the transactional outbox pattern: write the event in the same DB transaction, a dispatcher enqueues it, so nothing is lost or sent twice. Each task is idempotent, has retries, a dead-letter queue and an alert.
h. Every feature ships with its budget: add a short 'Performance' note to docs/STATUS.md (queries per request, cache keys, queue used).

PORTABILITY RULES (data must be easy to export and move):
p1. PostgreSQL is the system of record, but app code uses portable SQL through SQLAlchemy 2. No stored procedures, triggers, extensions required for core logic, or Postgres-only functions in app code. Business logic lives in Python. The only Postgres-specific features allowed are native UUID, TIMESTAMPTZ, JSONB, row-level security policies and CREATE INDEX CONCURRENTLY, each kept inside migrations or one db_compat module.
p2. UTF8 encoding. All timestamps are TIMESTAMPTZ stored in UTC. Email uniqueness through a unique index on lower(email).
p3. IDs are UUIDv7 generated in the app and stored in the native UUID type.
p4. No Postgres ENUM types. Use VARCHAR plus a CHECK constraint (read every 'enum[...]' in the schema as that). JSONB only for flexible blobs (EDL, options), never for data we query or join on.
p5. Every schema change is an Alembic migration in git. The database can always be rebuilt from migrations plus a data dump.
p6. Video, audio and images NEVER live in PostgreSQL. The DB stores metadata and storage keys only. Files live in S3-compatible storage (R2, S3, MinIO, Garage), so storage is movable by copying a bucket.
p7. Foreign keys explicit, table and column names lower_snake_case ASCII, no reserved words.
p8. Provide scripts for: full logical backup, restore test, per-business data export, and a provider-to-provider migration. A restore is only real once it has been tested.
p9. No secrets or provider-specific URLs stored in rows. Config in env.

TENANT ISOLATION RULES (PostgreSQL row-level security as a second lock):
t1. Every tenant table has business_id. ENABLE and FORCE ROW LEVEL SECURITY on each, with a policy USING and WITH CHECK on business_id = current_setting('app.business_id', true)::uuid. If the setting is empty or missing, the policy must return zero rows (use NULLIF so an empty string becomes NULL).
t2. The API connects as reelvani_app and workers as reelvani_worker: both non-owner, rolsuper = false, rolbypassrls = false, no CREATE, ALTER or DROP. Migrations run only as reelvani_owner through MIGRATION_DATABASE_URL.
t3. Each request and each job sets the active business inside its transaction with set_config('app.business_id', :id, true) (same as SET LOCAL). Never a session-level SET, because a pooled connection that keeps it would leak one customer's tenant into the next request. PgBouncer runs in transaction mode.
t4. Tests: with app.business_id set to A, a raw SELECT on every tenant table returns zero rows of business B; with nothing set, zero rows at all; INSERT with business B's id while A is set fails (WITH CHECK); reelvani_app and reelvani_worker cannot CREATE, ALTER or DROP; two requests on the same pooled connection never see each other's tenant. CI fails if a new tenant table has no policy.
t5. Cross-tenant jobs (outbox dispatcher, usage rollups, the admin AI panel) must NOT use a bypassrls role inside the app. Give them narrow policies for only the tables they need, or a separate low-privilege role, and list it in docs/SECURITY.md.
t6. Tables without business_id (users, plans, otp_codes, refresh_tokens, admin_users, ai_routes, ai_provider_settings, prompt_templates) get explicit policies or are reachable only through a checked code path. List each one in docs/SECURITY.md.
t7. RLS is the second lock, not the only one. Keep the app-level business_members check.

DATABASE TOOLING RULES:
d1. Local setup works offline from one command: scripts/dev_db.ps1 on Windows and scripts/dev_db.sh on Linux create the database reelvani and reelvani_test, the roles reelvani_owner, reelvani_app, reelvani_worker, and a LOCAL-ONLY dev_readonly role (SELECT only, BYPASSRLS so DBeaver can see all tenants on a developer machine), run migrations and seed. The scripts refuse to create dev_readonly when APP_ENV is not local. dev_readonly must never exist in staging or production.
d2. docs/DATABASE.md explains how to browse with DBeaver or pgAdmin: locally with dev_readonly; in staging or production only through an SSH tunnel with an audited, time-limited read-only role that is subject to RLS (set app.business_id in the session to look at one business) and a separate audited support role for exceptions. The database port is never exposed to the public internet. Never connect a GUI with the owner or app role, and never run manual UPDATE or DELETE from a GUI on production.
d3. Large append-only tables (usage_events, ai_usage, audit_log) get a scheduled job that archives rows older than 12 months to compressed files in storage. Declarative monthly partitioning is allowed later if needed, not in Phase 1.

DEPLOYMENT TARGET (phase one): a single Hostinger KVM VPS running Ubuntu LTS. Services run under systemd with resource limits, nginx as reverse proxy with TLS. PostgreSQL and Redis listen on localhost only. Only ports 22, 80 and 443 are open. Storage is accessed only through the S3-compatible storage interface so the backend can move to Cloudflare R2 by changing env vars. Nothing may assume the DB, files or workers share a machine beyond env configuration.

WORKFLOW RULES: small commits with conventional messages, tests for every endpoint and worker, update docs/STATUS.md at the end of every task with what was done and what is next. If a requirement is unclear, ask before building.

Also create docs/STATUS.md with a checklist of every step in this playbook (0, 1, 1b, 2, 3, 4, 5, 6, 6b, 7 to 14, 15, 15b, 15c), all unchecked.
```

Verify: AGENTS.md and docs/STATUS.md exist, committed.

### Prompt 1: Monorepo, config, shared contracts

```
Read AGENTS.md. Audit the existing reelvani/ scaffold and fix it to match this structure, keeping what already works:

reelvani/
  docs/ (STATUS.md, ARCHITECTURE.md, API.md)
  packages/shared-contracts/ (OpenAPI spec output + generated TypeScript types)
  apps/web/ (Next.js App Router, TS, Tailwind, PWA manifest)
  apps/api/ (FastAPI, app/{core,models,schemas,routers,services,deps}, alembic/, tests/)
  apps/worker/ (job framework, tasks/{transcribe,analyze,render,thumbnail})
  scripts/ (dev_db.ps1, dev_db.sh, dev.sh, openapi-sync.sh)
  .env.example

Tasks:
1. API settings via pydantic-settings with a single Settings class. No hard-coded secrets.
2. Health endpoints: GET /health (liveness) and GET /ready (checks PostgreSQL, Redis, storage).
3. Structured JSON logging with a request id on every log line.
4. A script that exports the FastAPI OpenAPI spec to packages/shared-contracts and generates TS types for apps/web.
5. Pytest setup, ruff, mypy, and a pre-commit config. GitHub Actions workflow that runs lint + tests on every push.
6. Write docs/ARCHITECTURE.md summarizing the scale rules from AGENTS.md.

Do not build any feature yet. Update docs/STATUS.md.
Performance add-on: configure async DB engine with pool size, pool_recycle, pool_pre_ping from env; Redis client pool; gzip/brotli middleware; default Cache-Control headers; timeouts on every outbound HTTP client; a request-timing middleware that logs slow requests over 500 ms.
```

Verify: `pytest` passes, `/health` and `/ready` respond, TS types generate.

### Prompt 1b: Switch the existing scaffold from MySQL to PostgreSQL

```
Read AGENTS.md. The database decision changed: PostgreSQL 16+ replaces MySQL 8.4. Migrate the existing scaffold. Do not build features.

1. Replace MySQL drivers and URLs with SQLAlchemy 2 async + asyncpg (and psycopg for Alembic if needed). Use the canonical env vars DATABASE_URL, MIGRATION_DATABASE_URL, TEST_DATABASE_URL. Update settings, .env.example, docs and CI.
2. Reset Alembic: delete old MySQL migrations (nothing is in production) and regenerate a clean baseline later in Prompt 2.
3. Remove SQLite completely: any sqlite URL, aiosqlite or sqlite3 dependency, test fixtures that use an in-memory SQLite database, and CI settings for it. Tests and CI must run against a real PostgreSQL service. Add a CI check that fails if 'sqlite' appears in the code or dependencies.
4. Remove any MySQL-only code (utf8mb4 settings, mysqldump scripts, AUTO_INCREMENT assumptions, backtick quoting, ON DUPLICATE KEY).
5. Add scripts/dev_db.ps1 (Windows) and scripts/dev_db.sh (Linux) for offline local setup: databases reelvani and reelvani_test; roles reelvani_owner, reelvani_app, reelvani_worker (all rolbypassrls = false, rolsuper = false) and a local-only dev_readonly role. Scripts refuse to run when APP_ENV=production and never print passwords.
6. Update /ready to check PostgreSQL. Document pg_stat_statements and log_min_duration_statement in the local config docs.
7. Update docs/ARCHITECTURE.md and docs/STATUS.md. Run lint and tests.
```

Verify, all of these before Prompt 2:
- `scripts\dev_db.ps1` ran, and `select rolname, rolbypassrls, rolsuper from pg_roles where rolname like 'reelvani%' or rolname='dev_readonly';` shows `reelvani_app` and `reelvani_worker` with rolbypassrls = f and rolsuper = f.
- `.env` uses PostgreSQL URLs only, `/ready` reports PostgreSQL healthy, `alembic upgrade head` passes on an empty database, CI has no sqlite.
- Follow the full step-by-step in claude/reelvani-setup-connectivity-guide.md sections 2 and 3.

### Prompt 2: Database schema and migrations

```
Using SQLAlchemy 2 (async) and Alembic on PostgreSQL 16+, create the Phase 1 schema. Primary keys are UUIDv7 in the native UUID type, created_at/updated_at as TIMESTAMPTZ on all tables, soft delete where noted.

Tables:
- users(id, first_name, last_name, email unique, phone_e164 unique, language, status, last_login_at)  // personal form
- businesses(id, owner_user_id, name, address_line1, address_line2, city, state, pincode, country, phone_e164, description, category, language_default, logo_asset_id null, brand_tint_hex, ai_assist_enabled bool default true, created_at, deleted_at null)  // the tenant. A user can own MANY businesses (limit set by plan)
- business_members(business_id, user_id, role enum[owner, editor, viewer], created_at)  // ready for teams later; Phase 1 uses owner only
- brand_memory(id, business_id, key, value_json, locked bool, source enum[user, last_approved_edit])  // tone, caption style, color grade, rules like "never blame customers"
- assets(id, business_id, kind enum[source_video, source_image, logo, audio, thumbnail, export], storage_key, bytes, mime, duration_ms, width, height, status enum[uploading, ready, rejected], sha256, created_at, deleted_at null)
- projects(id, business_id, title, status, edl_json, edl_version int, cover_asset_id null, created_at, updated_at, deleted_at null)
- project_assets(project_id, asset_id, position)
- render_jobs(id, business_id, project_id, state enum[queued, running, partial, done, failed, cancelled], progress_pct, stage, options_json, idempotency_key unique, attempt int, error_code null, started_at, finished_at)
- render_outputs(id, render_job_id, kind enum[reel_mp4, square_mp4, cover_jpg, captions_srt, audio_mp3, lang_variant, hook_variant], asset_id null, state, error_code null)
- policy_checks(id, project_id, result enum[clear, warn, block], findings_json)
- plans(id, code, monthly_videos, watermark_free bool, max_minutes_per_video)
- subscriptions(id, business_id, plan_id, status, period_start, period_end)
- usage_events(id, business_id, kind, units, created_at)  // append only
- ai_usage(id, business_id, task, provider, model, tokens_in, tokens_out, cost_micro, latency_ms, cache_hit bool, status, created_at)
- ai_routes(id, task, provider_order_json, enabled bool, max_cost_micro_per_call, updated_by)  // admin controlled
- ai_provider_settings(provider, enabled bool, updated_by, updated_at)  // admin on/off per provider
- admin_users(id, user_id, role, mfa_enabled, created_at)
- prompt_templates(id, task, version, body, schema_json, active bool)
- audit_log(id, user_id, business_id, action, ip, ua, created_at)
- otp_codes(id, phone_e164, code_hash, expires_at, attempts, consumed_at)
- refresh_tokens(id, user_id, token_hash, expires_at, revoked_at, device)

Add indexes for every business_id lookup and for render_jobs(state, created_at).
Performance add-on: composite indexes matching real queries (for example assets(business_id, kind, created_at), projects(business_id, updated_at)), an outbox_events table (id, topic, payload_json, status, created_at, dispatched_at) for background task delivery, and a test helper that runs EXPLAIN on hot queries and fails on full table scans. Enable log_min_duration_statement and pg_stat_statements in dev. Seed plans: free (3 videos per month, watermark on export), studio (unlimited, watermark free).
Portability add-on: follow the PORTABILITY RULES in AGENTS.md (native UUID, TIMESTAMPTZ, JSONB, VARCHAR + CHECK instead of enum, lower(email) unique index).
Tenant isolation add-on: follow TENANT ISOLATION RULES t1 to t7 exactly: enable and force row-level security with a policy on every table that has business_id using app.business_id, give explicit policies or checked code paths to the tables without business_id, grant reelvani_app and reelvani_worker only DML on the tables they need (no DDL, no BYPASSRLS), set app.business_id with set_config(..., true) in the request dependency and in each worker job, and write all the RLS tests from rule t4.
Tooling add-on: follow DATABASE TOOLING RULES (dev_db scripts, docs/DATABASE.md, local-only dev_readonly role).
Write the first Alembic migration plus a downgrade. Run upgrade head, downgrade base, upgrade head on an empty database.
```

Verify: `alembic upgrade head`, `downgrade base`, `upgrade head` all succeed, and every RLS test from rule t4 is green.

### Prompt 3: Authentication (phone OTP)

```
Implement auth in apps/api per the design screens P1-00 (Create your studio) and P1-00b (Enter code).

Endpoints: POST /auth/otp/request, POST /auth/otp/verify, POST /auth/refresh, POST /auth/logout, GET /me.
Rules:
- OTP: 6 digits, hashed in DB, expires in 5 minutes, max 5 attempts, resend cooldown 30 seconds, rate limit per phone and per IP.
- Create user and an empty business on first verify.
- Access JWT 15 minutes, refresh token 30 days, rotated on each refresh, stored hashed, revocable.
- SMS provider behind an interface (SmsSender) with a console implementation for dev and a pluggable real provider (MSG91 or Twilio) selected by env.
- Audit log entries for request, verify, logout.
- A FastAPI dependency get_current_business that every later endpoint uses. The active business comes from the X-Business-Id header and is checked against business_members for the logged-in user (404 if not a member), so tenant isolation is enforced in one place and one user can switch between many businesses. The same dependency runs set_config('app.business_id', :id, true) for the request transaction so PostgreSQL row-level security applies.
- On first verify create only the user (phone). The personal form and the business form come after login.

Add tests: wrong code, expired code, brute force lockout, refresh rotation, reuse of an old refresh token revokes the family.
Performance add-on: SMS sending happens in a worker through the outbox, never inside the request; the OTP endpoint returns immediately. Add provider timeout, one retry, and a fallback provider setting. Cache nothing sensitive. Track login success rate and OTP delivery time as metrics.
```

Verify: tests pass, OTP flow works with the console sender.

### Prompt 4: Business details, logo and brand memory (API + UI)

```
Build the onboarding data layer and UI from designs P1-01, P1-01b (logo), and W1-01, W1-01b.

API: GET/PUT /me/profile (personal form), GET/POST/PUT/DELETE /businesses (list, create, edit, archive), POST /businesses/{id}/logo (uses the upload flow from Step 5, so build only the endpoint contract now and wire it after Step 5), GET/PUT /brand-memory.
Behavior:
- TWO separate form sections. Section 1 Personal: first name, last name, email, mobile (mobile pre-filled and verified from OTP, email verified by a link). Section 2 Business details: business name, address (line 1, line 2, city, state, pincode), logo, business mobile, business description (max 500 chars, used later by AI for captions and tone). A user can add more businesses later from 'Your businesses' and switch with a business switcher in the header; each business has its own brand memory, projects, assets and quota counts.
- Business name, category (chips like Farm fresh, Home kitchen, Flour mill, Cold-pressed oil, Wholesale grain), language (Gujarati, Hindi, Marathi, English), city.
- Auto-pick ONE brand tint from the logo (dominant colour, contrast checked against WCAG AA) and store brand_tint_hex.
- Default brand memory rows seeded from category: tone, caption style, rule "Never blame customers" locked by default.

Web UI in apps/web: intro slider (5 slides, swipe + Next + Skip), auth screens, business details, logo step, all matching the design artifact exactly including the personalization spec: greeting by name, memory chips, "Your Studio" naming. Use generated types from shared-contracts only. Responsive: mobile layout under 768px, desktop layout above.
```

Verify: a new user can sign up, set business details, see the greeting with their own name, add a second business and switch to it.

### Prompt 5: Upload pipeline (presigned, resumable)

```
Implement media upload so video bytes never touch the API.

API:
- POST /assets/uploads  -> validates declared mime and size (max 500 MB, max 3 minutes for source video, jpg/png/webp for images), creates an assets row in status uploading, returns S3 multipart upload id plus presigned part URLs.
- POST /assets/uploads/{id}/complete -> completes multipart, verifies size, magic bytes and ffprobe metadata in a worker, sets status ready or rejected, enqueues thumbnail + waveform + proxy transcode.
- DELETE /assets/{id} soft delete.
- GET /assets and GET /assets/{id}/url (signed GET, 15 minutes).

Storage: S3-compatible client with endpoint from env. Phase one runs an S3-compatible server on the same VPS (choose one of Garage or MinIO at this step and check its current licence and maintenance status before choosing), later Cloudflare R2 with only env changes. The server listens on localhost, nginx exposes only the presigned-URL path over HTTPS. Add a disk guard: refuse new uploads above 85 percent disk use and alert at 70 percent. Keys: {business_id}/{asset_id}/original, /proxy.mp4, /thumb.jpg.
Client (apps/web): chunked uploader with progress, pause/resume, retry, and 'record with guide' using MediaRecorder with the 9:16 safe-zone overlay (design P1-07, P1-07b).
Also: gallery and folders screens (P1-24, P1-24b, W1-24).
Create a proxy transcode (720p, 9:16 friendly, low bitrate) so editing is smooth on cheap phones.
Performance add-on: image pipeline. For every logo, cover and thumbnail create variants (64, 128, 256, 320, 640, 1080 wide) in WebP and AVIF with JPEG fallback, store with immutable hashed keys, serve through the CDN with Cache-Control: public, max-age=31536000, immutable. Lists use the 320 variant only. Return width and height in API responses. Gallery uses lazy loading and blur placeholders. Add a test that no list response references an image variant over 150 KB.

Tests: reject a renamed .exe, reject oversize, resume an interrupted upload, tenant A cannot sign URLs for tenant B.
```

Verify: upload a 100 MB video from the browser, see thumbnail and proxy appear.

### Prompt 6: Job queue and worker framework

```
Build the job system that all heavy work runs on.

- Redis queue using arq (or Celery if you justify it). Separate queues: media (fast, ffprobe, thumbs), asr (transcription), render (heavy).
- Worker process in apps/worker, stateless, config via env, runs as reelvani_worker, graceful shutdown that requeues running jobs.
- Job table is the source of truth (render_jobs). Redis only carries the work.
- State machine with allowed transitions only. Idempotency key on creation so a double tap cannot create two jobs.
- Retries with exponential backoff, max attempts 3, error codes mapped to the friendly messages in the design (for example low storage, bad file).
- Progress reporting: workers write progress_pct and stage to the DB and publish to Redis pub/sub.
- GET /jobs/{id}/events as Server-Sent Events streaming progress. Falls back to polling GET /jobs/{id}.
- Cancel: POST /jobs/{id}/cancel sets a flag the worker checks between stages, keeps files already made (matches design P1-20).
- Per-business concurrency cap (default 2 running jobs) and a global cap via env.
- Dead-letter handling and a admin CLI to requeue.
- Every job sets app.business_id for its own transaction before touching tenant tables.

Tests with fakeredis: transitions, retry, cancel mid-run, idempotency, SSE stream.
Performance add-on: implement the outbox dispatcher (polls outbox_events, enqueues, marks dispatched, safe to run on multiple instances using SKIP LOCKED, with a narrow policy per rule t5, never a bypassrls role). Move these to background tasks: SMS and email sending, usage metering, receipts, storage cleanup, thumbnail and variant generation, ZIP building. Add dead-letter queue, retry counters, and an alert when the dead-letter count is above zero.
```

Verify: enqueue a dummy 30-second job, watch progress over SSE, cancel works.

### Prompt 6b: AI Gateway (central AI layer)

Decision: ONE internal AI gateway, many providers behind it. Users never pick ChatGPT, Gemini or Claude. The main admin decides which provider is on, per task. Users only get one switch per business: "AI suggestions" on or off. Start with one primary provider and one fallback per task, not three at once: more providers means more keys, more cost surface and more prompts to test. The eval harness (item 11) tells you with numbers whether a third is worth enabling.

```
Build the AI Gateway in apps/api/app/ai (shared by API and workers). Read AGENTS.md first.

1. Capabilities, not providers. Define one interface per task: transcribe, clean_captions, translate, hook_suggest, claim_check, edit_instruction_to_ops (typed instruction -> EDL operations), caption_style_suggest, tts. Each task has a pydantic input and output schema.
2. Provider adapters behind a single LLMProvider/AsrProvider/TtsProvider interface. Adapters for OpenAI, Google Gemini and Anthropic Claude for text tasks. Whisper (faster-whisper, self-hosted) for transcribe. API keys only from env (OPENAI_API_KEY, GEMINI_API_KEY, ANTHROPIC_API_KEY), never in the DB or logs.
3. Router: ai_routes table (admin controlled) gives an ordered provider list per task. Try provider 1, fall back to 2 and 3 on timeout, rate limit, error or invalid output. Circuit breaker per provider (open after 5 failures in 60 s, retry after 60 s). Timeout 20 s per call.
4. Structured output only: ask for JSON matching the task schema, validate with pydantic, retry once with the validation error, then fall back to the next provider. Never trust model output as code or as an EDL without schema validation and range checks.
5. Prompt registry: prompt_templates versioned per task, with the active version selectable, so prompts change without a deploy. Log the prompt version in ai_usage.
6. Cost and abuse control: ai_usage row on every call (tokens, cost, latency, cache hit). Per-business daily and monthly AI budget by plan; over budget returns a friendly degraded response (rule-based suggestion) instead of an error. Global monthly cap with an alert at 80 percent.
7. Cache: Redis cache keyed by hash(task, prompt version, normalized input) with TTL, so repeated requests cost nothing.
8. Privacy: never send video or audio files to LLM providers. Send transcript text only, with phone numbers and emails redacted. Respect businesses.ai_assist_enabled: if false, skip all optional AI features and use rule-based fallbacks. Zero-AI Face Lock: no face or voice generation or cloning anywhere in the gateway.
9. Business context: build a compact context from businesses.description, category, language and brand_memory (tone, locked rules like 'Never blame customers') and inject it into every text task, so output feels made for this shop.
10. Admin panel (apps/web /admin/ai, API under /admin, separate admin role in a table admin_users with two-step login, never the normal user role). Controls: enable or disable each provider (OpenAI, Gemini, Claude) with immediate effect and no deploy; test-connection button; show only 'key set' and last 4 characters, keys stay in env or a secrets manager; per-task provider order and per-task enable; per-plan task access and daily and monthly AI budget per business; global AI kill switch (AI_GLOBAL_ENABLED plus a database flag) that forces rule-based fallbacks; warning banner when a task has no enabled provider ('rule-based fallback will be used'); dashboard of cost per task per day, failure rate and latency per provider, alert at 80 percent of the monthly cap. Every change writes an audit_log row (admin, what, old value, new value, time). The admin cost dashboards read ai_usage through narrow policies per rule t5, never a bypassrls role. No customer-facing provider picker; customers only get the per-business 'AI suggestions' on/off.
11. Eval harness: scripts/ai_eval with 50 fixture cases (Gujarati, Hindi, Marathi, English captions and claims). Command prints accuracy, cost and latency per provider so provider choice is decided by numbers.

Tests with fake providers: fallback order, circuit breaker, invalid JSON retry, budget exceeded, cache hit, ai_assist_enabled=false path, global kill switch, redaction.
```

Verify: kill the primary provider key and confirm the fallback answers; budget limit returns the rule-based response; turning every provider off in the admin panel still lets the app work.

### Prompt 7: Edit engine (EDL) and analysis

```
Create the non-destructive edit engine. The editor never changes the source; it produces an EDL JSON saved on projects.edl_json with optimistic locking (edl_version).

EDL schema (versioned, validated by pydantic and exported to shared-contracts): tracks for video clips (source_asset_id, in_ms, out_ms, speed, crop/punch-in keyframes), captions (words with timings, style preset, language), audio (voiceover asset, music asset, ducking, EQ preset), overlays (logo position, 'Tailored for' preview mark flag preview_only=true), output settings.

Analysis tasks (workers, queue asr/media):
1. Transcribe with Whisper (faster-whisper) through the AI Gateway transcribe task, word timestamps, languages gu/hi/mr/en, store transcript JSON.
2. Dead-air detection: silence ranges via ffmpeg silencedetect, plus filler-gap logic, returns suggested cuts.
3. Jump-cut suggestions at sentence boundaries.
4. Punch-in suggestions on emphasis words (loudness peaks).
5. Hook check on first 3 seconds: returns a score and a plain-language fix (design P1-16), using the gateway hook_suggest task with a rule-based fallback.
6. Typed instruction box ('cut the pauses', 'zoom on the price') goes through edit_instruction_to_ops, then the result is validated and shown as a preview the user approves before it is applied.

API: GET/PUT /projects/{id}/edl, POST /projects/{id}/analyze, GET /projects/{id}/suggestions, POST /projects/{id}/suggestions/{sid}/apply.
Web editor UI (P1-03, P1-08 to P1-13, W1-03 and W1-08 to W1-13): timeline, preview player on the obsidian 9:16 stage, one-tap apply for each tool, undo/redo stack, typed instruction box ("cut the pauses"), 'Tailored for [Business]' visible in preview only.
Preview must play from the proxy video client-side applying the EDL, no server render.
```

Verify: upload a talking clip, run analyze, apply Trim Dead Air, undo it, EDL versions increment.

### Prompt 8: Voiceover, captions and audio

```
Add the audio features from designs P1-04, P1-12, P1-13.

- Captions: styles (including the gold Kesar style), Gujarati/Hindi/Marathi/English, editable words, saved into EDL, exportable as SRT. Use Noto Sans Devanagari and Gujarati fonts for burn-in.
- Voiceover: record in browser OR text to speech. TTS behind an interface (TtsProvider) with one real provider chosen by env. Zero-AI Face Lock: TTS is only allowed when the user explicitly picks it for narration and the UI labels it. Never clone anyone's voice.
- Audio EQ and loudness: presets (voice clarity, warm), loudness normalized to -14 LUFS, ducking music under voice, using ffmpeg filters, previewed client-side with Web Audio.
- Music: only from a licensed library table (music_tracks with licence_id). No uploads of unknown music without a Policy Shield warning.

Tests for caption timing, SRT output, loudness target within 1 LU.
```

### Prompt 9: Render pipeline (FFmpeg from EDL)

```
Build the render worker that turns an EDL into outputs.

POST /projects/{id}/generate with options (reel 9:16 always on; square 1:1; cover with logo; SRT; MP3; Hindi and English versions; 3 hook variants). Creates one render_job and one render_output row per option. Checks quota (Step 12) and Policy Shield (Step 10) first.

Worker:
1. Download sources to scratch dir, never the proxy.
2. Build one ffmpeg filter graph from the EDL (cuts, speed, crop/punch-in, captions burn-in with libass, logo overlay, audio chain). Final: H.264 high profile, AAC, 1080x1920, 30 fps, faststart, CRF 20, preset veryfast.
3. Parse ffmpeg -progress output to update progress_pct (this drives the progress ring).
4. Each output renders independently so one failing leaves others done = state partial (design P1-21, retry only the failed ones).
5. Upload outputs to storage, create assets (kind export), clean scratch even on failure.
6. Export never contains 'Tailored for' text. On Free plan add the Reelvani mark.
7. Time and memory limits per job, kill runaway ffmpeg.

Tests: golden-file test rendering a 5 second fixture and checking duration, resolution, loudness; partial failure test; cancel test.
Performance add-on: render workers pull jobs fairly (round robin per business so one heavy user cannot block others), cap ffmpeg threads per job, and expose queue wait time as a metric. Target: a 30 second reel renders in under 2 minutes on one CPU worker.
```

Verify: generate a real 30 second reel from a real clip, play it on a phone.

### Prompt 10: Policy Shield and Face Lock

```
Implement Policy Shield (design P1-15) as a pre-export checker returning clear, warn, or block with plain-language findings:
- Music licence check against music_tracks.
- Risky claims in captions/transcript (health cures, guaranteed results, "100% organic" style claims without proof), as a configurable rules file plus an LLM-free keyword/regex first pass.
- Customer-blame language (matches the product copy rule).
- Face Lock: verify that no generated faces/voices are in the EDL (flags on TTS or any AI-generated visual asset).
User can fix and re-check; warn does not block, block does. Store policy_checks rows. Unit tests for each rule with Gujarati, Hindi and English samples.
```

### Prompt 11: Progress, download and share screens

```
Build designs P1-17 to P1-22 and W1-17 to W1-22.

- Generate options screen with the output checkboxes and the plan-aware default.
- Progress screen: percentage ring, stage checklist (Checked Policy Shield, Applied your edits, Rendering, Writing captions and cover), per-output bars, 'Keep editing while it renders', cancel dialog. Powered by the SSE endpoint, with polling fallback and reconnect.
- Ready screen: preview, per-file download buttons (signed URLs with Content-Disposition), Download all as a streamed ZIP built by a worker for large sets.
- Share sheet: WhatsApp, Instagram, Facebook, YouTube Shorts, LinkedIn, Telegram, Copy link, More. Use the Web Share API with files where supported, else a signed short link that expires in 7 days. NOTHING posts automatically. Show 'Nothing posts without your approval. Easy undo anytime.'
- Partial success and retry screen.
- Your Studio (P1-23) with recent videos and memory chips.

Add Playwright end-to-end tests for: upload, edit, generate, progress, download.
Performance add-on: web bundle budget (under 200 KB JS on the first load of intro, auth and Your Studio), code splitting for the editor, server-rendered public pages, prefetch for the next intro slide, Lighthouse CI with mobile score of 90 or more on the landing page and intro.
```

### Prompt 12: Plans, quota and usage metering

```
Implement plans and metering. Defaults (change only if Siddharth decides otherwise): Free = 3 videos per month, export carries the Reelvani mark; Studio = unlimited videos, watermark-free 1080p. Prices are placeholders, do not hard-code.
- usage_events appended on each successful generate.
- GET /usage returns used, limit, resets_on.
- Quota check inside POST /generate returns a clear 402 with a friendly upgrade payload.
- Payment: add Razorpay behind a PaymentProvider interface (subscriptions, webhook with signature verification, idempotent webhook handling). Webhook updates subscriptions. No card data touches our servers.
- Feature flag so billing can be switched off during pilot.
Performance add-on: checkout is a short path. Create the payment order in one request, never call the provider inside a DB transaction, confirm only by signed webhook, process webhooks in a worker with idempotency keys, and cache plan data in Redis (invalidate on change). Track checkout start, success and failure rates.
Tests for quota edge cases and webhook replay.
```

### Prompt 13: Security hardening and abuse protection

```
Run a security pass.
- Add rate limits (per IP, per user, per endpoint) with Redis.
- CORS locked to the web origin. Security headers (CSP, HSTS, X-Content-Type-Options, frame-ancestors).
- Validate every request body with strict pydantic models, reject unknown fields.
- Tenant isolation test suite: for every endpoint, user B must get 404 on user A's resources. Re-run every RLS test from rule t4 and confirm CI fails when a tenant table has no policy.
- Signed URL scope and expiry test. Storage bucket private, no public listing.
- Dependency audit (pip-audit, npm audit) in CI. Secret scanning in CI.
- Antivirus scan hook on uploads (ClamAV optional via env).
- Data rights: DELETE /me removes user, assets, and storage objects through a worker; export my data endpoint.
- Write docs/SECURITY.md with threat model summary, the list of tables without business_id and how each is protected (rule t6), every cross-tenant job role (rule t5), and a launch checklist.
```

### Prompt 14: Observability and load testing

```
Add production readiness.
- Metrics (Prometheus format): request latency, queue depth per queue, job duration per stage, render failures by error_code, storage bytes per business, AI cost and failure rate per provider.
- Error tracking (Sentry via env) in API, worker and web.
- Dashboards doc and alert rules: queue depth over threshold for 5 min, failure rate above 5 percent, p95 API latency above 800 ms.
- Load tests with k6: 500 concurrent users browsing, 100 concurrent uploads, 200 render jobs queued. Record results in docs/LOAD_TEST.md and fix the top bottlenecks found.
- Worker autoscaling signal: expose queue depth so the host can scale worker count.
- Performance gate: the load test must show your budgets from the Performance standards table. For every miss, fix and re-test. Include a cache hit rate report, slow query report from pg_stat_statements (top 10 queries), and an image weight report. Write results in docs/LOAD_TEST.md.
```

### Prompt 15: Deployment on one Hostinger VPS

Plan facts: Hostinger KVM plans are 1 vCPU/4 GB/50 GB, 2 vCPU/8 GB/100 GB (KVM 2), 4 vCPU/16 GB/200 GB (KVM 4), 8 vCPU/32 GB/400 GB (KVM 8) NVMe. Intro prices are low but renewal prices are much higher, so check the renewal price before paying for 12 or 24 months. Hostinger's weekly backup or snapshot is a bonus, never your backup plan.

Resource budget on KVM 4 (starting point, measure in Prompt 14): PostgreSQL about 3 to 4 GB, Redis under 0.5 GB, API and web 2 to 3 GB, workers the rest, at most 2 render jobs at once. On KVM 2 allow 1 render job at a time. Workers get systemd limits (CPUQuota, MemoryMax, Nice) so a render can never starve PostgreSQL or the API.

```
Prepare deployment for ONE Hostinger KVM VPS (Ubuntu LTS). Read AGENTS.md (DEPLOYMENT TARGET and CANONICAL NAMES). Deliver scripts and docs, no Docker.

1. scripts/server_bootstrap.sh (idempotent): create a non-root deploy user, SSH key login only, disable root and password login, ufw allow 22, 80, 443 only, fail2ban, unattended security upgrades, time sync, swap file, journald size limit, logrotate.
2. Install and configure: PostgreSQL 16+ (listen_addresses=localhost, scram-sha-256, pg_stat_statements, log_min_duration_statement=200ms, tuned for the VPS RAM using a documented formula), PgBouncer (transaction mode), Redis (localhost, password, persistence), nginx, Node LTS, Python venv, ffmpeg, the S3-compatible storage server.
3. Create the database roles from the tenant rules: reelvani_owner (migrations), reelvani_app, reelvani_worker, and an audited read-only support role subject to RLS. NO dev_readonly role in production.
4. systemd units with Restart=always and resource limits: reelvani-api (gunicorn + uvicorn workers), reelvani-web (Next.js), reelvani-worker-media, reelvani-worker-asr, reelvani-worker-render (CPUQuota, MemoryMax, Nice=10, concurrency from env), reelvani-outbox, reelvani-storage.
5. nginx: TLS via Let's Encrypt with auto-renew, HTTP to HTTPS redirect, gzip/brotli, long cache for hashed static assets, security headers, request size limits, rate limiting on /auth, proxy to API and web, SSE support for /jobs/*/events (proxy_buffering off), and a path for presigned storage URLs. Block direct access to PostgreSQL, Redis and the storage admin port.
6. scripts/deploy.sh: git pull, install, build web, run alembic upgrade as reelvani_owner (MIGRATION_DATABASE_URL), restart services one by one with a health check, auto-rollback to the previous release if /ready fails. Keep the last 3 releases. Take a pg_dump before every migration.
7. Environments: production on the VPS; staging as a second database and second set of systemd units on different ports (same VPS, only while small); local on developer machine. Separate env files and storage buckets or prefixes. Secrets only in root-owned env files with 600 permissions, including the three AI provider keys.
8. docs/DBEAVER.md: how to connect with DBeaver through an SSH tunnel to localhost:5432 using the audited read-only role (subject to RLS), never the owner or app role, never saved production passwords, never manual writes.
9. Monitoring: external uptime check on /health, node_exporter or netdata, alerts for disk over 70 percent, RAM over 85 percent, load over CPU count for 10 minutes, failed systemd units, dead-letter queue above zero, backup older than 26 hours.
10. docs/RUNBOOK.md: deploy, rollback, restore a backup on a second machine, resize the VPS, drain workers, handle a stuck queue, full-disk emergency steps, rotate secrets (including AI keys).
11. docs/COST.md: monthly cost now (VPS intro and renewal price, domain, SMS, AI APIs, offsite storage) and the point at which each part moves out.
```

Verify: fresh VPS goes from empty to running app with the two scripts; port scan shows only 22, 80, 443; killing a service restarts it; deploy with a broken migration rolls back.

### Prompt 15b: Export, backup and portability kit

```
Build the data portability kit. Read the PORTABILITY RULES in AGENTS.md.

1. scripts/db_backup.sh: pg_dump --format=custom (also a plain .sql variant on request), timestamped, uploaded to a separate backup bucket. Keep 7 daily, 4 weekly, 12 monthly.
2. scripts/db_restore.sh: pg_restore into an empty database and run a verification script that compares row counts per table and runs foreign key checks. Add a CI job that restores the latest dump into a scratch PostgreSQL nightly and fails if verification fails.
3. Per-business export: POST /businesses/{id}/export starts a worker that builds one ZIP: JSON files for business, brand_memory, projects (with EDL), assets metadata and usage; plus the media files (originals and exports) streamed from storage; plus a README.txt describing the schema. Delivered by signed URL, expires in 7 days. Also expose the same for the user's personal data (GET /me/export).
4. Per-business import: scripts/import_business.py reads that ZIP into a fresh database or another environment (used for staging copies and for customer migrations).
5. Storage migration script: scripts/migrate_storage.py copies a bucket to another S3-compatible provider with checksum verification and a dry-run mode.
6. Database migration guide in docs/PORTABILITY.md: how to move to another managed PostgreSQL (RDS, Cloud SQL, Neon, Supabase-style), or to MySQL/MariaDB, listing exactly what to change (UUID, TIMESTAMPTZ, JSONB, RLS policies, CHECK syntax) and a tested checklist.
7. Test: export a business, wipe it, import it, and assert every table row and file checksum matches.
```

Verify: backup, wipe, restore, and the verification script passes; a business export imports cleanly on a second machine.

### Prompt 15c: Offsite backups and the move-out plan

One server means one disk failure can erase the business. Backups must live somewhere else.

```
Build backups that do not live on the VPS.
1. Nightly: pg_dump --format=custom, encrypt with age or gpg, upload to a bucket at a different provider than Hostinger (Cloudflare R2 or Backblaze B2). Keep 7 daily, 4 weekly, 12 monthly. Optional: continuous WAL archiving to the same bucket for point-in-time recovery.
2. Storage sync: rclone (or the S3 client) copies new and changed media to the offsite bucket every night with checksum verification, delete-protected for 30 days.
3. Before every deploy and migration: take a Hostinger snapshot AND a pg_dump.
4. Monthly restore drill: restore the latest backup to a second machine (a laptop is fine) and run the verification script from Prompt 15b. Log the date and result in docs/BACKUP_LOG.md.
5. Alert if the latest offsite backup is older than 26 hours or the restore drill is more than 35 days old.
6. docs/MOVE_OUT.md: written triggers and steps to move parts off the VPS in this order: (a) media storage to Cloudflare R2, (b) render and ASR workers to a second VPS, (c) PostgreSQL to a managed service, (d) a second API instance behind a load balancer. Triggers: disk over 60 percent, render queue wait over 5 minutes at normal load, CPU over 70 percent for an hour, first paying customers needing uptime guarantees.
```

Verify: delete the local database on the test machine, restore from the offsite bucket, verification script passes.

### Prompt 16: Data model v2 (admin, subscription and ticket fields)

The admin panel and the Help screens read fields the first schema did not have. Run this right after Prompt 2 and before any admin code. The reference schema is `claude/reelvani-phase1-data-model.md` in the Project (also `docs/schema/phase1-schema.sql` in the repo).

```
Read AGENTS.md and docs/schema/phase1-schema.sql. The SQL file is the target data model.

1. Turn it into Alembic migrations in small steps: people (users, user_sessions, otp_challenges, admins), businesses, assets and content (assets, videos, video_jobs, exports, content_counters), plans and subscriptions (plans, subscriptions, subscription_events, invoices), tickets (ticket_sections, tickets, ticket_messages, ticket_attachments, ticket_events, canned_replies), AI gateway and policy (ai_providers, ai_task_routes, ai_calls partitioned by month, policy_rules), settings and audit (feature_flags, admin_audit_log).
2. If a table already exists from Prompt 2, write an ALTER migration that adds the missing columns. Do not drop data. Keep the canonical names from Prompt 0.
3. Roles: add reelvani_admin (separate DATABASE_URL_ADMIN and its own connection pool). It never shares a pool with reelvani_app. RLS settings: app.business_id for business tables, app.user_id for user tables.
4. Revoke UPDATE and DELETE on admin_audit_log from every role.
5. users.last_active_at: the API writes to Redis on each request, a worker flushes to PostgreSQL every 5 minutes. Never write it on every request.
6. content_counters: workers add 1 in the same transaction that finishes the job. The admin profile reads counters, never counts videos or assets.
7. Seed: plans (free, studio) with the limits from the Plans screen, ticket_sections (account, business, editing, export, ai, billing, policy, other), ai_providers and ai_task_routes (the 8 tasks), feature_flags (signups_open, ai_global, billing_on, maintenance_banner), 3 policy rules.
8. Tests: RLS isolation for every new table, a user cannot read another user's tickets, customer endpoints never return is_internal messages, one live subscription per user, webhook event id is unique.
```

Verify: migrations run on an empty database and on the Prompt 2 database; the RLS tests pass; EXPLAIN on the users list (sorted by last_active_at) and the tickets queue uses indexes.

### Prompt 17: Admin panel and support tickets

Design reference: the Admin panel section and the Help and tickets section of the Phase 1 design link (boards A1-00 to A1-12b, P1-25 to P1-25c, W1-25).

```
Build the admin panel as a separate Next.js app at admin.<domain> with its own FastAPI router prefix /admin-api and its own session cookie. Customers can never reach it.

1. Auth: email and password, then a required 6-digit authenticator code. Five wrong tries lock the account for 15 minutes. Roles: super_admin, support (read-only, one shop at a time, access that expires), engineer (logs only, no customer data). Every request checks the role on the server.
2. Screens, one per board: Overview, AI control (global switch, provider switches, task routing editor), AI usage and cost, Users and businesses (list with businesses column and last active date and time), User profile (businesses, content counts, subscription, tickets), Subscriptions, Tickets (sections, list, detail), Jobs and queue, Plans and quotas, Policy rules, Audit log, System health, Settings.
3. Every write calls one helper that updates the row and inserts into admin_audit_log in the same transaction, with the admin id and a typed reason for risky actions (turn off AI, suspend, refund, plan change).
4. AI keys are never stored in or shown by the panel. The panel shows key_last4 and a Test connection button that calls the gateway.
5. Phone numbers are masked in lists. A support admin sees the full number only in the profile, and that view is logged.
6. Customer side: Help and support (sections, raise a ticket, my tickets, reply). The form sends context (app version, device, last job id) and never media. Customers never receive internal notes.
7. Ticket rules: new ticket sets first_reply_due_at from the section goal; an admin reply moves status to waiting_on_user; a customer reply moves it back to open; resolve asks for a 1 to 5 rating. Notify the customer by in-app badge and, if allowed, WhatsApp template.
8. All lists are server-side paginated with indexes from the schema. No list loads more than 50 rows.
9. Tests: role checks for every route, support access expiry, audit row written for every write, customer cannot see another customer's ticket, internal notes never leak.
```

Verify: sign in as each of the three roles and confirm what each can and cannot see; turn a provider off and see the audit row; raise a ticket as a customer, reply as admin, resolve, and confirm the customer thread hides the internal note.

### Prompt 18: Production-readiness audit (run before the first real user, and again before billing)

Source of truth: claude/reelvani-production-readiness-map.md (the checklist of 186 items, filtered). Do not implement all 186 items. P0 first. Add nothing that is not in the map.

```
You are a senior reviewer. Audit this repo against docs/PRODUCTION_READINESS.md (copy of the map). Do not rewrite working code. For each P0 and P1 row give: PASS, FAIL or NOT BUILT, the file or test that proves it, and the smallest fix. Then fix only FAIL items marked P0, one commit each.

Check these specifically:
1. Quota reservation is atomic: 20 parallel Generate calls from a Free user create at most the plan limit. Show the test.
2. Deadlock and serialization failures are retried with backoff on counters and quota writes.
3. Workers: SIGTERM finishes or requeues the job, systemd MemoryMax and CPUQuota set, ffmpeg thread cap, per-job timeout, temp files cleaned, runs as an unprivileged user.
4. Backpressure: one active render per user, per-user queue cap, global queue cap, friendly queue position message.
5. Admin login: Argon2id, 2-step, HttpOnly Secure SameSite=Strict cookie, CSRF token on every write, separate DATABASE_URL_ADMIN pool.
6. Security headers: CSP, HSTS, X-Content-Type-Options, frame-ancestors, referrer policy. CORS allows only our origins.
7. Sessions: refresh token rotation, revoke on suspend, revoke on account deletion.
8. CI: pip-audit, npm audit, gitleaks, dependency updates, migration check, bundle budget (landing first load JS 200 KB gzipped).
9. Request id travels API to queue to worker to AI call to logs, and is stored on tickets.
10. Account deletion and data export work end to end, with a grace period. Audit and invoice rows are kept as the law requires.
11. Post-deploy smoke script: sign in with a test number, upload a tiny clip, generate 5 seconds, download. Exit code fails the deploy.
12. No mock or seed data is imported in production code (CI grep check).
13. UI: every screen has loading (skeleton), empty, error and success states, buttons disable after first tap, editor autosaves and warns on unsaved changes, uploads resume after a dropped connection, search is debounced.
14. Landing page: server-rendered, per-page title and description, Open Graph image, sitemap, robots, LCP 2.5 s or less on a mid-range phone on 4G. App pages are noindex.
15. RLS: tests prove a user from business A cannot read business B in every table, including tickets and ai_calls.
16. Backup restore drill done in staging with a stopwatch. Record RPO and RTO in docs/RUNBOOK.md.
17. Targets table from the map is shown on the admin Health board with real numbers.

Output: docs/AUDIT_<date>.md with the table, then a short list of what blocks launch. Add no new features.
```

Verify gate: zero FAIL on P0 rows, and the load test numbers match the targets table. Run again before turning billing on, with the payment rows (server-side verification by signed webhook, integer paise, duplicate refund guard, daily reconciliation, subscription expiry without data loss).

## 4. Verify gates before real users

1. Tenant isolation tests green, including every RLS test from rule t4.
2. 30-second reel generated end to end on a mid-range Android phone.
3. Kill a worker mid-render, the job resumes or fails cleanly, no orphan files.
4. Load test targets met and written down.
5. Backup restore tested once, and a per-business export imported on a second machine (Prompt 15b).
6. Every AI provider switched off in the admin panel and the app still works with rule-based fallbacks.
7. Pilot with 10 real Surat shop owners before opening signup. Track: videos generated per user in week 1, export rate, Free to Studio conversion.

## 5. Status log (update at the end of every session)

- [x] 2026-12-29: Phase 1 design complete and published at the link above (69 boards, mobile + web, landing page, personalization spec applied).
- [x] 2026-12-29: Build playbook written (this file).
- [x] 2026-12-30: Added two-section profile (personal + business), multiple businesses per user with business switcher (Prompts 2, 3, 4) and a central AI Gateway (new Prompt 6b). Decision: no user-facing ChatGPT/Gemini/Claude switch; admin routes per task, user gets one 'AI suggestions' on/off per business.
- [x] 2026-12-30: Added portability rules and Prompt 15b export/backup kit (now the PostgreSQL version).
- [x] 2026-12-29: Added SaaS performance standards (concurrency, caching, image sizes, Python API, database, login and checkout, background tasks) to AGENTS.md rules and to Prompts 1, 2, 3, 5, 6, 9, 11, 12 and 14.
- [x] 2026-12-30: DECISION: database is PostgreSQL 16+ (not MySQL). Reasons: row-level security as a second tenant lock, JSONB, better complex queries; switched before any feature code. Prompt 1b migrates the scaffold.
- [x] 2026-12-30: Hostinger Web and Cloud plans cannot run PostgreSQL or Redis, only a VPS can. Storage lives on the same VPS for the pilot.
- [x] 2026-12-30: SQLite removed from the plan entirely (rule in Prompt 0 STACK, removal task in Prompt 1b).
- [x] 2026-12-30: DECISION: PostgreSQL + DBeaver (via SSH tunnel) on ONE Hostinger KVM VPS holding code, DB, workers and file storage for now. Prompt 15, Prompt 15c and storage note in Prompt 5.
- [x] 2026-12-30 (v3): Reconciled this playbook with the setup guide and the RLS checklist. Canonical names now fixed in Prompt 0 (roles reelvani_owner, reelvani_app, reelvani_worker, dev_readonly; setting app.business_id; env vars DATABASE_URL, MIGRATION_DATABASE_URL, TEST_DATABASE_URL). The old name app.current_business_id is gone from every prompt. Added RLS rules t5 to t7 (cross-tenant jobs never use bypassrls, tables without business_id get explicit policies), Windows script dev_db.ps1 next to dev_db.sh, a hard gate after Prompt 1b, AI kill-switch and keys-in-env rules, and an AI-off verify gate. RE-PASTE Prompt 0 into AGENTS.md before Prompt 1b.
- [x] 2026-12-30 (v4): Admin panel UI designed (A1-00 to A1-12b), customer Help screens (P1-25 to P1-25c, W1-25), full data model written (claude/reelvani-phase1-data-model.md). New Prompt 16 (data model v2) and Prompt 17 (admin panel and tickets).
- [x] 2026-12-30 (v5): Production checklist (186 items) filtered into claude/reelvani-production-readiness-map.md. New Prompt 18 (audit). Availability target set to 99.5% on one VPS, capacity planned in renders per hour, not users. Missing P0 items added: Argon2id, CSRF, security headers, deadlock retry, atomic quota, backpressure, graceful shutdown, resource limits, account deletion, correlation ids, smoke test, dependency scanning, DPDP basics.
- [x] 2026-12-30 (v6): DECISION customer app is Flutter, backend first (section 2b). Web stays only for landing page and admin panel.
- [x] Step 0 rules (AGENTS.md) (checked 2026-12-30)
- NOTE 2026-12-30: code for Steps 1 to 9 is reported built but NOT verified, so those boxes stay unticked. Backed up on branch wip/uncommitted-work (commit 3148af1). Next action: live verification per docs/VERIFY_LOG.md (run scripts\dev_db.ps1, move .env to PostgreSQL URLs, install Redis or Memurai, run migrations and tests). The repo's AGENTS.md already says Flutter, so do not paste Prompt 0 over it.
- UPDATE 2026-12-30 18:32: database set up, .env (repo root) moved to PostgreSQL, alembic upgrade head passed, apps/api tests 66 passed against real PostgreSQL. Still open: Redis or Memurai install, live worker and queue check, worker tests re-run, downgrade and upgrade cycle, Step 16.
- UPDATE 2026-12-30 18:47: Memurai installed and reachable. Code review found the queue is NOT connected: arq_app.py job functions are stubs that return done, the outbox dispatcher has no running process and pushes to plain Redis lists that arq does not read, and transcribe, analyze and thumbnail tasks are stubs. Next: wire outbox to arq to real handlers and prove one real render (Steps 6 and 9 are not done).
- UPDATE 2026-12-30 19:00: reelvani_outbox role created, OUTBOX_DATABASE_URL set, dispatcher --once exit 0, pipeline integration test 1 passed (outbox row dispatched to arq, real FFmpeg render against PostgreSQL). The test seeds the job itself and calls run_render_job directly. Still unproven: Generate through the API with a running dispatcher and arq worker producing a video file. Steps 6 and 9 stay unticked. transcribe, analyze and thumbnail still return not_implemented.
- UPDATE 2026-12-31 10:17: asset.verify_and_process wired (size, magic bytes, ffprobe). Antigravity reports a live HTTP-only run passing: OTP, business, upload (valid ready, renamed .exe rejected), Generate, progress, MP4 download (3s test clip); worker suite 25 passed. Verify code reviewed, run not repeated independently. Steps 6 and 9 stay unticked: Step 9 gate is a real 30s clip played on a phone; Step 6 cancel, retry and progress events not checked live. Open: the live run is not saved as a repeatable smoke script; a temporary download or ffprobe failure marks an upload rejected instead of retrying.
- [ ] Step 1 monorepo and contracts
- [ ] Step 1b switch scaffold from MySQL to PostgreSQL (gate: RLS checklist and setup guide sections 2 and 3)
- [ ] Step 2 database
- [ ] Step 3 auth
- [ ] Step 4 business and brand memory + onboarding UI
- [ ] Step 5 upload pipeline
- [ ] Step 6 queue and workers
- [ ] Step 6b AI Gateway
- [ ] Step 7 edit engine and analysis
- [ ] Step 8 voiceover, captions, audio
- [ ] Step 9 render pipeline
- [ ] Step 10 Policy Shield
- [ ] Step 11 progress, download, share UI
- [ ] Step 12 plans and quota
- [ ] Step 13 security
- [ ] Step 14 observability and load tests
- [ ] Step 18 production-readiness audit (zero FAIL on P0 rows)
- [ ] Step 15 deployment on Hostinger VPS
- [ ] Step 15b export, backup and portability kit
- [ ] Step 15c offsite backups and move-out plan
- [ ] Step 16 data model v2 (admin, subscription and ticket fields)
- [ ] Step 17 admin panel and support tickets

Open decisions: which Hostinger plan (KVM 2 pilot vs KVM 4) and which term given the renewal price; domain name; offsite backup provider (R2 or B2); Garage vs MinIO for local S3; watermark-free export free or paid; Studio price; SMS provider (MSG91 vs Twilio); TTS provider; which AI provider is primary and which is fallback per task (decide with the Prompt 6b eval harness); whether Phase 1 mobile ships as PWA first (recommended) or native.