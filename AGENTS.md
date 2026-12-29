# AGENTS.md: permanent engineering rules for ReelVani (by Gajera Innovations)

Follow these rules in every task. If a requirement is unclear, ask before building.
Newest explicit instruction wins when older docs conflict; keep `docs/PROMPT_REELVANI.md` change log in sync once conflicts are confirmed.

## Session startup and tracking
- Read `docs/PROMPT_REELVANI.md` (Part 1), `docs/STATUS.md`, `docs/HANDOFF.md`, and the top 5 entries of `docs/WORK_LOG.md` at the start of every session.
- Append every user instruction (verbatim, timestamped, formatted with actions, status, and verification results) to `docs/INSTRUCTIONS_LOG.md` in order from start to end. Never delete old entries.
- Update `docs/STATUS.md` at the end of every task with what was done and what is next.
- Keep `docs/HANDOFF.md` current when a step finishes or project state changes, and log exact verification command outputs in `docs/WORK_LOG.md`.

## Product scope
- **Phase 1 only**: onboarding (business details, logo, brand memory) + video editing (import/record, non-destructive editor, generate, progress, download, share).
- **Out of scope (do not add)**: Phases 2 to 4 (templates, scheduling, ads).

## Stack
- **Web**: Next.js (App Router, TypeScript strict, PWA) in `apps/web`.
- **API**: FastAPI + SQLAlchemy 2 + Alembic in `apps/api`.
- **Database**: MySQL 8.4 (InnoDB, utf8mb4).
- **Queue**: Redis queue.
- **Storage**: S3-compatible object storage (R2).
- **Workers**: FFmpeg (arg lists only) + Whisper workers in `segments/*`.
- **Local dev**: No Docker for local dev.

## Architecture rules
1. Videos never pass through the API. Upload and download use presigned URLs.
2. Local disk is scratch only. Durable files live in object storage.
3. Edits are an EDL JSON (non-destructive). Render only when the user taps Generate.
4. Every job is idempotent, retryable, and has states: `queued`, `running`, `partial`, `done`, `failed`, `cancelled`.
5. Every table has `tenant_id` (business) and every query filters by it (through `TenantRepo`). Add tests for cross-tenant access.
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
- Customer media is private and keyed by tenant prefix.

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
- **e. MySQL**: Every query has an index it uses (verify with `EXPLAIN` in tests for hot paths), no `SELECT *`, no queries inside loops, keyset pagination not `OFFSET` for large tables, short transactions, connection pooling, slow query log on, migrations safe for live traffic (add nullable column, backfill, then constrain).
- **f. Login and checkout**: OTP and payment endpoints are rate limited per phone, IP, and device, run in constant-time paths, never block on third parties (SMS and payment calls have timeouts and fallbacks), payments are idempotent and confirmed only by signed webhook, login/checkout success rate is a monitored metric.
- **g. Background tasks**: Anything slow or external (renders, transcription, SMS, emails, receipts, usage metering, cleanup, thumbnails) runs in workers, never inside a request. Use the transactional outbox pattern: write the event in the same DB transaction, a dispatcher enqueues it so nothing is lost or sent twice. Each task is idempotent, has retries, a dead-letter queue, and an alert.
- **h. Per-feature budget**: Every feature ships with its budget. Add a short `Performance` note to `docs/STATUS.md` (queries per request, cache keys, queue used).

## Workflow rules
- Work one step at a time.
- Small commits with conventional messages.
- Tests for every endpoint and worker.
- Never mark a step done without running the checks and showing the output.
- Update `docs/STATUS.md` at the end of every task with what was done and what is next.
- If a requirement is unclear, ask before building.
