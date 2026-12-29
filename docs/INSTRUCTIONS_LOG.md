# INSTRUCTIONS LOG (start to end, append-only)

A structured, chronological record of all project and session instructions for Reelvani.
Never delete old entries. Never record secrets, tokens, or personal data. No em dashes.

## Maintenance rules
- Record every new user instruction verbatim under **Chronological log** with its local timestamp (`IST`), scope, status, summary of actions, files touched, and exact verification outcome.
- Keep permanent engineering rules in `docs/PROMPT_REELVANI.md`, `CLAUDE.md`, and `AGENTS.md`.
- Keep implementation verification history in `docs/WORK_LOG.md` (newest first).
- Update this file in the same turn whenever a new instruction is received and executed.

## Permanent baseline rules (always active)
- Read `docs/PROMPT_REELVANI.md` (Part 1 applies to every change) and the top 5 entries of `docs/WORK_LOG.md` at the start of every session.
- Work one step at a time. Never mark a step done without running the checks and showing the output.
- No em dashes in copy or docs.
- Hard rules:
  1. Tenant isolation through `TenantRepo` (`apps/api/app/db/tenant_scope.py`).
  2. URLs only from config and urls files (`apps/api/app/core/config.py`, `urls.py`, `apps/web/src/lib/env.ts`, `urls.ts`).
  3. API calls only through `apps/web/src/lib/api-client.ts`.
  4. Customer media private and keyed by tenant (`tenants/<tenant_public_id>/...`).
  5. Workers call FFmpeg with arg lists only.
  6. Nothing secret in git or `NEXT_PUBLIC_` variables (checked by `scripts/check_env_names.py`).
- Protected files unless explicitly requested: existing Alembic migrations and `apps/api/app/core/security.py`, `config.py`, `errors.py`.

---

## Index

| # | Date (IST) | Title | Status | Key files |
|---|---|---|---|---|
| 0 | 2026-12-29 17:08 | Initial commit and Phase 1 repo scaffold | Done (prior) | Repo skeleton (`60bd2145`) |
| 0b | 2026-12-29 | Setup verification fixes | Done (prior) | `config.py`, `.env.example`, `dev.sh`, `README.md` |
| 1 | 2026-12-29 17:28 | Step 1: Web scaffold and P1-01 business details | Done (design diff pending Chrome) | `apps/web/**`, `docs/WORK_LOG.md` |
| 2 | 2026-12-29 17:29 | Persist all instructions in a formatted log | Done | `docs/INSTRUCTIONS_LOG.md`, `CLAUDE.md`, `AGENTS.md`, `docs/WORK_LOG.md` |
| 3 | 2026-12-29 17:47 | Architect role + structured resume handoff | Done | `docs/HANDOFF.md`, `docs/INSTRUCTIONS_LOG.md`, `docs/WORK_LOG.md`, `CLAUDE.md`, `AGENTS.md` |
| 4 | 2026-12-29 17:49 | Root `AGENTS.md` permanent rules + `docs/STATUS.md` (Steps 1 to 15) | Done (awaiting playbook titles & conflict confirmation) | `AGENTS.md`, `docs/STATUS.md`, `docs/INSTRUCTIONS_LOG.md`, `docs/WORK_LOG.md`, `docs/HANDOFF.md` |
| 5 | 2026-12-29 18:07 | Add SaaS Performance rules (a to h) to `AGENTS.md` + `docs/STATUS.md` | Done (awaiting playbook titles & delta confirmation) | `AGENTS.md`, `docs/STATUS.md`, `docs/INSTRUCTIONS_LOG.md`, `docs/WORK_LOG.md`, `docs/HANDOFF.md` |
| 6 | 2026-12-29 18:08 | Commit and push current work to `origin/main` | Done | `.gitignore`, 3 conventional commits pushed to `origin/main` |

---

## Chronological log

### Entry 0: Initial commit and Phase 1 repo scaffold (prior to session)
- **Date**: `2026-12-29 17:08:44 +0530` / `2026-12-29 17:10:00 +0530`
- **Commits**: `87f1ac93e1d2f3581f82c38dc154a57dff617719`, `60bd2145961c703ff187c814d2b9ff4c41160947`
- **Summary**: Created Phase 1 repository structure, frozen `packages/shared-contracts/` schemas (`job`, `captions`, `error`), `apps/api` FastAPI/SQLAlchemy/Alembic skeleton with migration `0001_initial.py`, `apps/web` lib starter files (`env.ts`, `urls.ts`, `routes.ts`, `api-client.ts`, `error-map.ts`, `tokens.css`), CI workflow, scripts, and baseline docs.
- **Status**: Done (recorded from `git log` and `docs/WORK_LOG.md`).

### Entry 0b: Setup verification fixes (prior to session)
- **Date**: `2026-12-29`
- **Source**: Recorded in `docs/WORK_LOG.md` (uncommitted local modifications present at session start).
- **Summary**: Fixed API `.env` path loading from repo root, filled dev-only placeholders for `JWT_SECRET`/`CSRF_SECRET` in `.env.example`, improved `scripts/dev.sh` missing-prereq errors, and documented local setup order in `README.md`.
- **Files**: `apps/api/app/core/config.py`, `.env.example`, `scripts/dev.sh`, `README.md`.
- **Status**: Done (prior verified: `pytest` in `apps/api` 18 passed, 1 skipped).

### Entry 1: Step 1 (web scaffold only, no API changes)
- **Date**: `2026-12-29 17:28:08 +0530`
- **Status**: Done (visual comparison against Claude artifact pending Chrome remote debugging)
- **Instruction (verbatim)**:
  > Read CLAUDE.md, docs/PROMPT_REELVANI.md, docs/DESIGN.md, docs/WORK_LOG.md (top 5) and packages/shared-contracts/. Do NOT modify existing Alembic migrations or core security files (apps/api/app/core/security.py, config.py, errors.py).
  >
  > STEP 1 (web scaffold only, no API changes).
  > 1. In apps/web scaffold Next.js latest stable (App Router, TypeScript strict, Tailwind, ESLint, src dir, PWA manifest). Keep the existing files in src/lib (env.ts, urls.ts, routes.ts, api-client.ts, error-map.ts) and src/styles/tokens.css. Add zod, vitest and Playwright (projects at 390 and 1440 px).
  > 2. Root layout with next/font: Nunito (headings, bold), Plus Jakarta Sans (body), Noto Sans Gujarati and Noto Sans Devanagari. Import tokens.css and map it into the Tailwind theme (85/10/5, #0B0F19 only around the video stage, ONE orange primary button per screen).
  > 3. UI kit: Button, Input, Select, Sheet, Badge, Container, Skeleton, Toast. Every route gets loading.tsx, error.tsx, not-found.tsx, plus global-error.tsx.
  > 4. Build the P1-01 business details screen at /start/business, mobile first at 390 px, matching the approved design: https://claude.ai/artifact/LVUqrKDV6JsHRLLnAzzSNP (board P1-01). Fields: business name, language (gu/hi/mr/en), tone, rules. Validate with zod, show per-field errors from error-map.ts, disable the button while submitting. The submit must call a typed function in api-client.ts but is NOT wired to a real endpoint yet: show a clear "not connected yet" developer message in development.
  > 5. Copy lives in message files for gu, hi, mr, en. No em dashes in copy.
  > 6. Run lint, typecheck, vitest, next build, and Playwright at 390 and 1440. Run python scripts/check_env_names.py. Update docs/WORK_LOG.md with exact command results.
  > Do not mark done unless the commands were run and the output is in your report.
- **Actions taken**:
  - Scaffolded `apps/web` with Next.js 16.5.3, React 19.3.1, TypeScript 5.9.3 (strict), Tailwind CSS 4.3.5, ESLint 9.39.5 (`eslint-config-next` 16.5.3), Zod 4.6.7, Vitest 5.1.2, Playwright 1.66.1 (`mobile-390` and `desktop-1440`), and PWA manifest (`src/app/manifest.ts`).
  - Configured `next/font/google` fonts (`Nunito`, `Plus Jakarta Sans`, `Noto Sans Gujarati`, `Noto Sans Devanagari`) and mapped `src/styles/tokens.css` into `@theme inline` in `src/app/globals.css`.
  - Built UI kit in `src/components/ui/`: `Button`, `Input`, `Select`, `Sheet`, `Badge`, `Container`, `Skeleton`, `Toast`, plus inline SVG `icons.tsx`.
  - Added `loading.tsx`, `error.tsx`, `not-found.tsx` for `/` and `/start/business`, plus `global-error.tsx`.
  - Created i18n message files in `src/i18n/` for `gu`, `hi`, `mr`, `en` with full key parity and zero em dashes.
  - Built `/start/business` (`src/components/onboarding/business-details-form.tsx`) with Zod schema (`src/lib/validation/business.ts`), `error-map.ts` error mapping, disabled submit spinner, and unwired typed `saveBusinessDetails()` in `src/lib/api-client.ts` displaying a developer "not connected yet" notice in development.
  - Fixed two defects caught by Playwright: (1) `src/lib/env.ts` switched to literal `process.env.NEXT_PUBLIC_*` reads for browser bundles while keeping `API_INTERNAL_URL` server-only; (2) `business_name` Zod validation switched to `superRefine` so empty input emits only `nameRequired`.
  - Did not modify Alembic migrations or `apps/api/app/core/security.py`, `config.py`, `errors.py`.
- **Verification**:
  - `npm run lint` (`eslint .`): exit 0
  - `npm run typecheck` (`tsc --noEmit`): exit 0
  - `npm run test` (`vitest run`): 3 files passed, 10 tests passed (813ms)
  - `npm run build` (`next build` with staging-style HTTPS env vars): exit 0; static routes `/`, `/_not-found`, `/manifest.webmanifest`, `/start/business`
  - `npm run test:e2e` (`playwright test`): 4 passed (12.7s) across `mobile-390` and `desktop-1440`
  - `python scripts/check_env_names.py`: `ok` (exit 0)
  - Hardcoded URL, direct `fetch(`, and em dash checks in `apps/web/src`, `apps/web/tests`, `docs`, `README.md`: clean
- **Open items**:
  - Could not inspect `https://claude.ai/artifact/LVUqrKDV6JsHRLLnAzzSNP` board P1-01 visually because Chrome remote debugging was unavailable (`DevToolsActivePort` ENOENT).
  - Next.js 16 auto-generated `apps/web/AGENTS.md` contains em dashes in framework boilerplate.

### Entry 2: Keep storing all instructions from start to end
- **Date**: `2026-12-29 17:29:59 +0530`
- **Status**: Done
- **Instruction (verbatim)**:
  > Keep storing all the instructions From starting to end in proper formated way
- **Actions taken**:
  - Created `docs/INSTRUCTIONS_LOG.md` as the append-only, chronologically formatted log of all project and session instructions from start to end (with index table, baseline rules, verbatim prompts, actions, verification results, and open items).
  - Updated `CLAUDE.md` and `AGENTS.md` to instruct AI coding agents to append every new user instruction to `docs/INSTRUCTIONS_LOG.md`.
  - Updated `docs/WORK_LOG.md` with the new entry.
- **Verification**:
  - Verified em dash check across `docs/INSTRUCTIONS_LOG.md`, `CLAUDE.md`, `AGENTS.md`, and `docs/WORK_LOG.md`.

### Entry 3: Architect role and structured resume handoff
- **Date**: `2026-12-29 17:47:10 +0530`
- **Status**: Done
- **Instruction (verbatim)**:
  > You are 15yr experienced the lead full-stack architect for Reelvani (by Gajera Innovations).
  >
  > Also store instructions/prompt and work done till now so that next time in formated and structured way when next time work resume it can have idea of work done till now
- **Actions taken**:
  - Created `docs/HANDOFF.md` as the structured resume snapshot covering reading order, Step 0 to 13 status, architecture snapshot, Step 1 fixes and gotchas, last verified command results, open items/blockers, and Step 2 quick start.
  - Updated `CLAUDE.md` and `AGENTS.md` to read `docs/HANDOFF.md` at session start and keep it current alongside `docs/WORK_LOG.md` and `docs/INSTRUCTIONS_LOG.md`.
  - Updated `docs/WORK_LOG.md` with the handoff entry and recorded this verbatim instruction in `docs/INSTRUCTIONS_LOG.md`.
- **Verification**:
  - Em dash check across `docs/HANDOFF.md`, `docs/INSTRUCTIONS_LOG.md`, `docs/WORK_LOG.md`, `CLAUDE.md`, `AGENTS.md`: clean.
  - `python scripts/check_env_names.py`: `ok` (exit 0).

### Entry 4: Root AGENTS.md permanent rules and docs/STATUS.md (Steps 1 to 15)
- **Date**: `2026-12-29 17:49:29 +0530`
- **Status**: Done (awaiting user clarification on 15-step playbook titles and rule conflicts with `docs/PROMPT_REELVANI.md`)
- **Instruction (verbatim)**:
  > You are the lead engineer on ReelVani by Gajera Innovations. Create AGENTS.md at the repo root with these permanent rules, and follow them in every later task.
  >
  > PRODUCT: Phase 1 only = onboarding (business details, logo, brand memory) + video editing (import/record, non-destructive editor, generate, progress, download, share). Phases 2 to 4 (templates, scheduling, ads) are OUT OF SCOPE. Do not add them.
  >
  > STACK: Next.js (App Router, TypeScript, PWA) web; FastAPI + SQLAlchemy 2 + Alembic API; MySQL 8.4; Redis queue; S3-compatible object storage (R2); FFmpeg + Whisper workers. No Docker for local dev.
  >
  > ARCHITECTURE RULES:
  > 1. Videos never pass through the API. Upload and download use presigned URLs.
  > 2. Local disk is scratch only. Durable files live in object storage.
  > 3. Edits are an EDL JSON (non-destructive). Render only when the user taps Generate.
  > 4. Every job is idempotent, retryable, and has states: queued, running, partial, done, failed, cancelled.
  > 5. Every table has tenant_id (business) and every query filters by it. Add tests for cross-tenant access.
  > 6. API and workers are stateless so they can be scaled by adding instances.
  > 7. Contracts live in packages/shared-contracts (OpenAPI generated). The web app uses generated types, never hand-written ones.
  >
  > SECURITY RULES: input validation on every endpoint, rate limits, short-lived access JWT + rotating refresh token, secrets only in env, no secrets in git, file type and size checks by magic bytes, signed URLs expire in 15 minutes, audit log for auth and export events, no PII in logs.
  >
  > PRODUCT RULES: Zero em dashes in any UI copy. No fake urgency timers. No customer-blame copy. Reassurance line where posting or exporting is mentioned: "Nothing posts without your approval. Easy undo anytime." Zero-AI Face Lock: never generate faces or voices, only edit what the user recorded. "Tailored for [Business]" appears in preview frames only, NEVER in exported MP4s (except the Free plan Reelvani mark).
  >
  > DESIGN RULES: stone #F6F6F4 canvas, white cards, ink #111827, one orange #F97316 primary CTA per screen, violet #6D28D9 for AI and Policy Shield accents, obsidian #0B0F19 only around the 9:16 video stage. Nunito headings, Plus Jakarta Sans body, Noto Sans Devanagari and Gujarati for regional text. Tap targets 44px minimum. Follow the design at https://claude.ai/artifact/LVUqrKDV6JsHRLLnAzzSNP screen by screen.
  >
  > WORKFLOW RULES: small commits with conventional messages, tests for every endpoint and worker, update docs/STATUS.md at the end of every task with what was done and what is next. If a requirement is unclear, ask before building.
  >
  > Also create docs/STATUS.md with a checklist of Steps 1 to 15 from this playbook, all unchecked.
- **Actions taken**:
  - Updated root `AGENTS.md` with the new permanent engineering rules while preserving non-conflicting repo tracking/safety rules (`docs/INSTRUCTIONS_LOG.md`, `docs/HANDOFF.md`, `docs/WORK_LOG.md`, `TenantRepo`, URLs/api-client single-source rules, FFmpeg arg lists, `check_env_names.py`).
  - Created `docs/STATUS.md` with Steps 1 to 15 unchecked as placeholders (because `docs/PROMPT_REELVANI.md` only defines Steps 0 to 13 and no 15-step playbook was found in the repo).
  - Updated `docs/HANDOFF.md` and `docs/WORK_LOG.md` to flag rule deltas and open clarifications.
- **Verification**:
  - Em dash check across `AGENTS.md`, `docs/STATUS.md`, `docs/HANDOFF.md`, `docs/INSTRUCTIONS_LOG.md`, `docs/WORK_LOG.md`: clean.
  - `python scripts/check_env_names.py`: `ok` (exit 0).
- **Open clarifications**:
  - Exact titles for Steps 1 to 15 of the referenced playbook.
  - Reconciling `docs/PROMPT_REELVANI.md` vs new `AGENTS.md` on Redis queue vs MySQL `jobs` table, JWT + rotating refresh token vs cookie-only session phrasing, and locking D1 (no AI voices).

### Entry 5: Add SaaS Performance rules (a to h) to AGENTS.md and STATUS.md
- **Date**: `2026-12-29 18:07:29 +0530`
- **Status**: Done (awaiting user clarification on 15-step playbook titles and rule deltas with `docs/PROMPT_REELVANI.md`)
- **Instruction (verbatim)**:
  > You are the lead engineer on ReelVani by Gajera Innovations. Create AGENTS.md at the repo root with these permanent rules, and follow them in every later task.
  >
  > PRODUCT: Phase 1 only = onboarding (business details, logo, brand memory) + video editing (import/record, non-destructive editor, generate, progress, download, share). Phases 2 to 4 (templates, scheduling, ads) are OUT OF SCOPE. Do not add them.
  >
  > STACK: Next.js (App Router, TypeScript, PWA) web; FastAPI + SQLAlchemy 2 + Alembic API; MySQL 8.4; Redis queue; S3-compatible object storage (R2); FFmpeg + Whisper workers. No Docker for local dev.
  >
  > ARCHITECTURE RULES:
  > 1. Videos never pass through the API. Upload and download use presigned URLs.
  > 2. Local disk is scratch only. Durable files live in object storage.
  > 3. Edits are an EDL JSON (non-destructive). Render only when the user taps Generate.
  > 4. Every job is idempotent, retryable, and has states: queued, running, partial, done, failed, cancelled.
  > 5. Every table has tenant_id (business) and every query filters by it. Add tests for cross-tenant access.
  > 6. API and workers are stateless so they can be scaled by adding instances.
  > 7. Contracts live in packages/shared-contracts (OpenAPI generated). The web app uses generated types, never hand-written ones.
  >
  > SECURITY RULES: input validation on every endpoint, rate limits, short-lived access JWT + rotating refresh token, secrets only in env, no secrets in git, file type and size checks by magic bytes, signed URLs expire in 15 minutes, audit log for auth and export events, no PII in logs.
  >
  > PRODUCT RULES: Zero em dashes in any UI copy. No fake urgency timers. No customer-blame copy. Reassurance line where posting or exporting is mentioned: "Nothing posts without your approval. Easy undo anytime." Zero-AI Face Lock: never generate faces or voices, only edit what the user recorded. "Tailored for [Business]" appears in preview frames only, NEVER in exported MP4s (except the Free plan Reelvani mark).
  >
  > DESIGN RULES: stone #F6F6F4 canvas, white cards, ink #111827, one orange #F97316 primary CTA per screen, violet #6D28D9 for AI and Policy Shield accents, obsidian #0B0F19 only around the 9:16 video stage. Nunito headings, Plus Jakarta Sans body, Noto Sans Devanagari and Gujarati for regional text. Tap targets 44px minimum. Follow the design at https://claude.ai/artifact/LVUqrKDV6JsHRLLnAzzSNP screen by screen.
  >
  > PERFORMANCE RULES (SaaS standard, apply to every task):
  > a. Concurrency: design for thousands of users active at the same moment. API is async and stateless, DB pool sized per instance, every external call has a timeout, retry with backoff and a circuit breaker.
  > b. Caching: static assets and signed media on a CDN with long cache and hashed filenames; public pages (landing, intro) cached at the edge; API reads cached in Redis with explicit keys, TTLs and invalidation on write; never cache anything per-user on the CDN; ETag and Cache-Control on GET endpoints.
  > c. Images: never serve originals. Generate variants on upload (logo 64/128/256, thumb 320, card 640, preview 1080) in WebP/AVIF with JPEG fallback, serve with width/height set, lazy loading and blur placeholders. Budget: no image above 150 KB on mobile lists.
  > d. Python API: async endpoints, no blocking calls in the event loop (ffmpeg, Whisper, image work run in workers), response models with only needed fields, pagination on every list (cursor based, max 50), gzip/brotli, no N+1 queries, p95 under 300 ms for reads and 500 ms for writes.
  > e. MySQL: every query has an index it uses (verify with EXPLAIN in tests for hot paths), no SELECT *, no queries inside loops, keyset pagination not OFFSET for large tables, short transactions, connection pooling, slow query log on, migrations safe for live traffic (add nullable column, backfill, then constrain).
  > f. Login and checkout: OTP and payment endpoints are rate limited per phone, IP and device, run in constant time paths, never block on third parties (SMS and payment calls have timeouts and fallbacks), payments are idempotent and confirmed only by signed webhook, login/checkout success rate is a monitored metric.
  > g. Background tasks: anything slow or external (renders, transcription, SMS, emails, receipts, usage metering, cleanup, thumbnails) runs in workers, never inside a request. Use the transactional outbox pattern: write the event in the same DB transaction, a dispatcher enqueues it, so nothing is lost or sent twice. Each task is idempotent, has retries, a dead-letter queue and an alert.
  > h. Every feature ships with its budget: add a short 'Performance' note to docs/STATUS.md (queries per request, cache keys, queue used).
  >
  > WORKFLOW RULES: small commits with conventional messages, tests for every endpoint and worker, update docs/STATUS.md at the end of every task with what was done and what is next. If a requirement is unclear, ask before building.
  >
  > Also create docs/STATUS.md with a checklist of Steps 1 to 15 from this playbook, all unchecked.
- **Actions taken**:
  - Updated root `AGENTS.md` to add Performance rules (a to h).
  - Updated `docs/STATUS.md` to add the `Performance` budget note section while keeping Steps 1 to 15 unchecked.
  - Updated `docs/HANDOFF.md` and `docs/WORK_LOG.md`.
- **Verification**:
  - Em dash check across `AGENTS.md`, `CLAUDE.md`, `docs/STATUS.md`, `docs/HANDOFF.md`, `docs/INSTRUCTIONS_LOG.md`, `docs/WORK_LOG.md`: clean.
  - `python scripts/check_env_names.py`: `ok` (exit 0).
- **Open clarifications**:
  - Exact titles for Steps 1 to 15 of the referenced playbook.
  - Reconciling `docs/PROMPT_REELVANI.md` vs `AGENTS.md` on Redis queue + outbox vs MySQL `jobs` table, JWT + rotating refresh token vs cookie-only session phrasing, phone OTP/SMS vs email-code-first v1, and locking D1 (no AI voices).

### Entry 6: Push current work to origin/main
- **Date**: `2026-12-29 18:08:58 +0530`
- **Status**: Done
- **Instruction (verbatim)**:
  > push
- **Actions taken**:
  - Added `test-results`, `playwright-report`, `*.tsbuildinfo`, and auto-generated `apps/web/AGENTS.md` (contains Next.js boilerplate em dashes) to `.gitignore`.
  - Created 3 conventional commits on `main` (`fix(api)`, `feat(web)`, `docs`) and pushed to `origin/main`.
  - Updated `docs/STATUS.md` and `docs/WORK_LOG.md`.
- **Verification**:
  - `python scripts/check_env_names.py`: `ok` (exit 0)
  - `git push origin main`: succeeded (exact hashes recorded in session report).
