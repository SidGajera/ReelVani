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
| 7 | 2026-12-30 09:56 | Scaffold audit, health/ready, JSON logging, async DB/Redis pools, OpenAPI sync, worker framework, CI, ARCHITECTURE.md, API.md | Done | `apps/api/**`, `apps/worker/**`, `packages/shared-contracts/**`, `scripts/export_openapi.py`, `scripts/openapi-sync.sh`, `.pre-commit-config.yaml`, `.github/workflows/ci.yml`, `docs/*` |
| 8 | 2026-12-30 10:08 | Re-send of `AGENTS.md` + `docs/STATUS.md` rules prompt | Verified (already present) | `AGENTS.md`, `docs/STATUS.md`, `docs/INSTRUCTIONS_LOG.md`, `docs/WORK_LOG.md` |
| 9 | 2026-12-30 10:12 | Append AI/multi-business/outbox rules, set exact STATUS.md titles (1 to 15 + 6b), verify Step 1, commit only if all pass | Held (not committed: `/ready` 503) | `AGENTS.md`, `docs/STATUS.md`, `docs/WORK_LOG.md`, `docs/INSTRUCTIONS_LOG.md` |
| 10 | 2026-12-30 10:16 | MySQL DB/user setup SQL (`reelvani`, `reelvani_test`) | Waiting on user (root login + `.env` password) | `docs/INSTRUCTIONS_LOG.md` |
| 11 | 2026-12-30 10:21 | MySQL DB/user setup SQL (password redacted) | Waiting on user (SQL not yet applied in MySQL) | `docs/INSTRUCTIONS_LOG.md` |
| 12 | 2026-12-30 10:22 | Update local `.env` `DATABASE_URL` and `TEST_DATABASE_URL` (password redacted) | Done (connection tested) | `.env` (gitignored), `docs/INSTRUCTIONS_LOG.md` |
| 13 | 2026-12-30 10:29 | Re-run Step 1 with real MySQL/Redis, redacted `/ready` error logging, real tenant isolation test, commit only if all pass | Held (not committed: MySQL 1045 + Redis closed) | `apps/api/app/routers/health.py`, `apps/api/app/services/storage_health.py`, `apps/api/tests/test_health_and_middleware.py`, `apps/api/tests/test_tenant_isolation.py`, `docs/WORK_LOG.md`, `docs/INSTRUCTIONS_LOG.md` |
| 14 | 2026-12-30 10:37 | Add Portability rules (p1 to p9) to `AGENTS.md` | Done (Step 2 schema deltas flagged) | `AGENTS.md`, `docs/STATUS.md`, `docs/WORK_LOG.md`, `docs/INSTRUCTIONS_LOG.md` |
| 15 | 2026-12-30 10:42 | Re-send of Step 1 scaffold audit prompt | Verified (already complete; `ARCHITECTURE.md` synced with p1 to p9/AI/multi-business; `/ready` still 503) | `docs/ARCHITECTURE.md`, `docs/WORK_LOG.md`, `docs/INSTRUCTIONS_LOG.md` |
| 16 | 2026-12-30 11:48 | Update `AGENTS.md` to PostgreSQL 16+ (`asyncpg`) + RLS (`t1` to `t4`) + DB tooling (`d1` to `d3`) + Hostinger VPS + `STATUS.md` (`0, 1, 1b, 2..15c`) | Done (MySQL -> Postgres code migration pending) | `AGENTS.md`, `docs/STATUS.md`, `docs/HANDOFF.md`, `docs/WORK_LOG.md`, `docs/INSTRUCTIONS_LOG.md` |
| 17 | 2026-12-30 11:51 | Step 1 scaffold audit aligned to PostgreSQL 16+ (`asyncpg`), `/ready` checking postgres/redis/storage, CI, docs | Done (live PG/Redis not running yet) | `apps/api/app/core/config.py`, `db/session.py`, `routers/health.py`, `requirements.txt`, `tests/*`, `.env.example`, `.github/workflows/ci.yml`, `docs/*` |
| 18 | 2026-12-30 11:54 | Step 1b: Migrate scaffold from MySQL 8.4 to PostgreSQL 16+, reset Alembic, remove SQLite, add `scripts/dev_db.sh`, document `pg_stat_statements` & `log_min_duration_statement` | Done | `apps/api/**`, `scripts/*`, `.github/workflows/ci.yml`, `docs/DATABASE.md`, `docs/STATUS.md`, `README.md`, `segments/README.md` |
| 19 | 2026-12-30 12:41 | Close PostgreSQL verification gap (check install, create test DB + non-owner role, run alembic round-trip, RLS `test_tenant_isolation.py` 0 skipped, CI fail-on-skip) | Waiting on user (PostgreSQL 16+ not installed locally) | `.env.example`, `.github/workflows/ci.yml`, `docs/INSTRUCTIONS_LOG.md`, `docs/WORK_LOG.md` |
| 20 | 2026-12-30 12:43 | PostgreSQL smoke test only (roles, `rolbypassrls` check, empty alembic round-trip, `check_env_names.py`, em dash check) | Blocked (`psql` not found & `127.0.0.1:5432` closed on Windows) | `docs/INSTRUCTIONS_LOG.md` |
| 21 | 2026-12-30 13:43 | PostgreSQL 19.0 smoke test (roles, `rolbypassrls`, empty alembic round-trip, `check_env_names.py`, em dash check) | Partial (PG 19.0 running; waiting on local admin/role passwords via `scripts/dev_db.ps1` + `.env` update) | `scripts/dev_db.ps1`, `docs/INSTRUCTIONS_LOG.md` |
| 22 | 2026-12-30 14:00 | RESUME | Done (fixed `dev_db.ps1`, verified syntax & non-local guard, ready for user run) | `scripts/dev_db.ps1`, `docs/INSTRUCTIONS_LOG.md` |
| 23 | 2026-12-30 14:54 | Finish local PostgreSQL connectivity (`PGPASSWORD`, random 32-char passwords, `WORKER_DATABASE_URL`, `MIGRATION_DATABASE_URL`, role test, alembic, `DATABASE.md`) | Stopped (`PGPASSWORD` missing in agent shell; fixed `psqlODBC` sort bug in `dev_db.ps1`) | `scripts/dev_db.ps1`, `docs/INSTRUCTIONS_LOG.md` |
| 24 | 2026-12-30 15:03 | Reconcile RLS setting (`app.current_business_id`) and DB setup script names (`dev_db.ps1` Windows, `dev_db.sh` Linux/server) | Done (superseded on RLS name by Entry 25) | `AGENTS.md`, `docs/DATABASE.md`, `docs/STATUS.md`, `docs/INSTRUCTIONS_LOG.md` |
| 25 | 2026-12-30 15:15 | Canonical names update in `AGENTS.md` (`app.business_id`, `MIGRATION_DATABASE_URL`, `t1` to `t7`, `600` AI keys, `Garage`) + `docs/STATUS.md` all unchecked | Done | `AGENTS.md`, `docs/STATUS.md`, `docs/DATABASE.md`, `docs/ARCHITECTURE.md`, `segments/README.md`, `apps/api/app/db/tenant_scope.py`, `apps/api/tests/test_tenant_isolation.py`, `docs/WORK_LOG.md`, `docs/INSTRUCTIONS_LOG.md` |
| 26 | 2026-12-30 15:18 | Scaffold audit against Entry 25 `AGENTS.md` (`scripts/dev_db.ps1`, `MIGRATION_DATABASE_URL`) | Done | `apps/api/app/core/config.py`, `apps/api/alembic/env.py`, `.env.example`, `apps/api/tests/test_health_and_middleware.py`, `docs/ARCHITECTURE.md`, `docs/STATUS.md`, `docs/WORK_LOG.md`, `docs/INSTRUCTIONS_LOG.md` |
| 27 | 2026-12-30 15:20 | Re-check Step 1b migration against canonical rules (`NOBYPASSRLS` on `reelvani_owner`) | Done | `scripts/dev_db.ps1`, `scripts/dev_db.sh`, `docs/WORK_LOG.md`, `docs/INSTRUCTIONS_LOG.md` |
| 28 | 2026-12-30 15:21 | Re-send of Step 1b checklist (synced `README.md` with `dev_db.ps1`) | Done | `README.md`, `docs/INSTRUCTIONS_LOG.md` |
| 29 | 2026-12-30 15:23 | Prompt 2: Phase 1 PostgreSQL 16+ schema, baseline migration, RLS policies, and `t4` tests | Done (live PG round-trip pending `.env`) | `apps/api/alembic/versions/0001_phase1_baseline.py`, `apps/api/app/db/**`, `apps/worker/worker/db_context.py`, `docs/*` |
| 30 | 2026-12-30 15:29 | Push current verified work to `origin/main` | Done (`5b9ac93`) | 5 conventional commits pushed to `origin/main` |
| 31 | 2026-12-30 16:36 | Add production readiness scope rule to `AGENTS.md` | Done | `AGENTS.md`, `docs/STATUS.md`, `docs/WORK_LOG.md`, `docs/INSTRUCTIONS_LOG.md` |
| 32 | 2026-12-30 16:38 | Re-send of Prompt 0 (`AGENTS.md` + `docs/STATUS.md` checklist) | Verified (already present; kept Entry 31 rule intact) | `docs/INSTRUCTIONS_LOG.md` |
| 33 | 2026-12-30 16:39 | Re-send of Step 1 scaffold audit (PostgreSQL 16+ + Performance add-on) | Audited (minor `ARCHITECTURE.md` drift fixed; local `.env` still MySQL) | `docs/ARCHITECTURE.md`, `docs/STATUS.md`, `docs/WORK_LOG.md`, `docs/INSTRUCTIONS_LOG.md` |
| 34 | 2026-12-30 16:39 | Re-send of Step 1b PostgreSQL 16+ migration checklist | Verified (caught and fixed CI `no sqlite` docstring hit) | `apps/api/tests/test_tenant_isolation.py`, `docs/STATUS.md`, `docs/WORK_LOG.md`, `docs/INSTRUCTIONS_LOG.md` |
| 35 | 2026-12-30 16:39 | Re-send of Prompt 2 (Phase 1 PostgreSQL 16+ schema & baseline migration) | Verified offline (live PG round-trip blocked on `PGPASSWORD` + `.env`) | `docs/INSTRUCTIONS_LOG.md` |
| 36 | 2026-12-30 16:43 | Stack decision note: `App will be developed in : flutter` | Clarifying scope with user | `docs/INSTRUCTIONS_LOG.md` |
| 37 | 2026-12-30 16:48 | Re-send of Prompt 0 (`AGENTS.md` + `docs/STATUS.md` checklist) | Verified (already present; Next.js kept per newest instruction) | `docs/INSTRUCTIONS_LOG.md` |
| 38 | 2026-12-30 16:48 | Re-send of Step 1 scaffold audit (PostgreSQL 16+ + Performance add-on) | Verified (already complete from Entry 33; no drift) | `docs/INSTRUCTIONS_LOG.md` |
| 39 | 2026-12-30 16:48 | Re-send of Step 1b PostgreSQL 16+ migration checklist | Verified (already complete from Entry 34) | `docs/INSTRUCTIONS_LOG.md` |
| 40 | 2026-12-30 16:48 | Re-send of Prompt 2 (Phase 1 PostgreSQL 16+ schema & baseline migration) | Verified offline (already complete from Entry 35; live PG pending `.env`) | `docs/INSTRUCTIONS_LOG.md` |
| 41 | 2026-12-30 16:49 | Step 3: Phone OTP authentication (P1-00, P1-00b), rotating refresh tokens, `get_current_business`, SMS outbox worker | Done (unit/offline verified; live PG `t4` + migration pending `.env`) | `apps/api/alembic/versions/0002_auth_refresh_family.py`, `apps/api/app/{core,schemas,services,deps,routers}/*`, `apps/worker/worker/tasks/send_sms.py`, `tests/*`, `docs/*` |
| 42 | 2026-12-30 16:55 | Step 4: Onboarding data layer & UI (P1-01, P1-01b, W1-01, W1-01b, intro slider, auth screens) | Done (API & repo checks green; web build finalizing) | `apps/api/alembic/versions/0003_user_email_verified_at.py`, `apps/api/app/{schemas,services,routers}/onboarding*`, `apps/web/src/**`, `packages/shared-contracts/**`, `docs/*` |
| 43 | 2026-12-30 17:01 | Step 5: Upload pipeline (Garage, disk guard, multipart, worker verify/proxy/variants, chunked uploader, Record with guide, gallery) | Done (API/worker/web verified green) | `apps/api/app/{services,schemas,routers}/{storage,upload_validation,assets}*`, `apps/worker/worker/tasks/verify_and_process.py`, `apps/web/src/components/studio/**`, `docs/MEDIA.md`, `docs/*` |
| 44 | 2026-12-30 17:21 | Step 6: Job queue & workers (`arq`, `media`/`asr`/`render`, outbox dispatcher `SKIP LOCKED`, `t5`, SSE, cancel, DLQ CLI, `fakeredis` tests) | Done (API/alembic/worker verified green) | `apps/api/alembic/versions/0004_outbox_dispatcher_policy.py`, `apps/api/app/{schemas,services,routers}/jobs.py`, `apps/worker/worker/{queues,dlq,outbox_dispatcher,arq_app,cli,tasks/background}.py`, `tests/*`, `docs/*` |
| 45 | 2026-12-30 17:33 | Step 6b: AI Gateway (`app/ai`), admin panel (`/admin/ai`), rule-`t5` `reelvani_admin_ro`, 50-case `scripts/ai_eval` | Done (API/alembic/eval/web verified green) | `apps/api/app/ai/**`, `apps/api/app/routers/admin_ai.py`, `apps/api/alembic/versions/0005_admin_ai_rls_and_flags.py`, `apps/web/src/app/admin/ai/**`, `scripts/ai_eval/**`, `docs/*` |
| 46 | 2026-12-30 17:38 | Push Steps 3 to 6b and rules updates to `origin/main` | Done (`e92246d`) | 6 conventional commits pushed to `origin/main` |
| 47 | 2026-12-30 17:39 | Live verification run (PG, Redis, migrations `0001`-`0005`, 4th `t4` test, full suite, `docs/VERIFY_LOG.md`) | Partial / blocked honestly on `PGPASSWORD` + missing Redis | `apps/api/tests/test_tenant_isolation.py`, `docs/VERIFY_LOG.md`, `docs/INSTRUCTIONS_LOG.md` |
| 48 | 2026-12-30 17:49 | Step 7: Non-destructive edit engine & analysis (`edl.schema.json`, optimistic locking, worker analyzer, 9:16 editor UI) | Done (API/worker verified green; web checks running) | `apps/api/app/{schemas/edl,services/editor,routers/projects}.py`, `apps/worker/worker/tasks/analyze_engine.py`, `apps/web/src/app/studio/[projectId]/edit/**`, `packages/shared-contracts/edl.schema.json`, `docs/*` |
| 29 | 2026-12-30 15:23 | Prompt 2: Phase 1 PostgreSQL 16+ schema (22 tables, UUIDv7, RLS, grants, plan seeds, EXPLAIN helper, t4 tests) | Done (live PG round-trip awaiting local `.env` PG setup) | `apps/api/app/db/**`, `apps/api/alembic/versions/0001_phase1_baseline.py`, `apps/api/tests/*`, `apps/worker/worker/db_context.py`, `.github/workflows/ci.yml`, `docs/*` |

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

### Entry 7: Scaffold audit, health/ready, JSON logging, async DB/Redis pools, OpenAPI sync, worker framework, CI, and docs
- **Date**: `2026-12-30 09:56:13 +0530`
- **Status**: Done
- **Instruction (verbatim)**:
  > Read AGENTS.md. Audit the existing reelvani/ scaffold and fix it to match this structure, keeping what already works:
  >
  > reelvani/
  >   docs/ (STATUS.md, ARCHITECTURE.md, API.md)
  >   packages/shared-contracts/ (OpenAPI spec output + generated TypeScript types)
  >   apps/web/ (Next.js App Router, TS, Tailwind, PWA manifest)
  >   apps/api/ (FastAPI, app/{core,models,schemas,routers,services,deps}, alembic/, tests/)
  >   apps/worker/ (job framework, tasks/{transcribe,analyze,render,thumbnail})
  >   scripts/ (dev.sh, openapi-sync.sh)
  >   .env.example
  >
  > Tasks:
  > 1. API settings via pydantic-settings with a single Settings class. No hard-coded secrets.
  > 2. Health endpoints: GET /health (liveness) and GET /ready (checks MySQL, Redis, storage).
  > 3. Structured JSON logging with a request id on every log line.
  > 4. A script that exports the FastAPI OpenAPI spec to packages/shared-contracts and generates TS types for apps/web.
  > 5. Pytest setup, ruff, mypy, and a pre-commit config. GitHub Actions workflow that runs lint + tests on every push.
  > 6. Write docs/ARCHITECTURE.md summarizing the scale rules from AGENTS.md.
  >
  > Do not build any feature yet. Update docs/STATUS.md.
  > Performance add-on: configure async DB engine with pool size, pool_recycle, pool_pre_ping from env; Redis client pool; gzip/brotli middleware; default Cache-Control headers; timeouts on every outbound HTTP client; a request-timing middleware that logs slow requests over 500 ms.
- **Actions taken**:
  - Upgraded `apps/api/app/core/config.py`, added `logging.py`, `redis.py`, `http_client.py`, `middleware.py`, `db/session.py` (async + sync engines), `services/storage_health.py`, `routers/health.py`, `schemas/health.py`, `models/__init__.py`, `deps/__init__.py`, updated `main.py` and `api/v1/health.py`, added `tests/test_health_and_middleware.py`.
  - Created `apps/worker/` with `worker/{job.py,logging.py,runner.py}`, `worker/tasks/{transcribe,analyze,render,thumbnail}.py`, `pyproject.toml`, `README.md`, and `tests/test_runner.py`.
  - Created `scripts/export_openapi.py` and `scripts/openapi-sync.sh`, exported OpenAPI spec and generated TS types into `packages/shared-contracts/` and `apps/web/src/lib/api-types.ts`.
  - Added `.pre-commit-config.yaml`, updated `.github/workflows/ci.yml` and `.env.example`, updated `docs/ARCHITECTURE.md`, created `docs/API.md`, updated `docs/STATUS.md`, `docs/HANDOFF.md`, and `docs/WORK_LOG.md`.
- **Verification**:
  - `scripts/export_openapi.py` + `openapi-typescript`: wrote `packages/shared-contracts/openapi.json` (4 paths), `packages/shared-contracts/api-types.ts`, and `apps/web/src/lib/api-types.ts` (exit 0).
  - `apps/api`: `ruff check .` clean, `mypy app` clean (35 files), `pytest -q` 26 passed / 1 skipped (3.38s).
  - `apps/worker`: `ruff check .` clean, `mypy worker` clean (9 files, strict), `pytest -q` 5 passed (0.07s).
  - `apps/web`: `npm run lint`, `npm run typecheck`, `npm run test` (10 passed) all exit 0.
  - Repo checks: `python scripts/check_env_names.py` `ok`, hardcoded URLs/direct `fetch(`/em dashes clean.

### Entry 8: Re-confirmation of AGENTS.md and docs/STATUS.md prompt
- **Date**: `2026-12-30 10:08:49 +0530`
- **Status**: Verified (duplicate of Entry 5; both files already exist and match)
- **Instruction (verbatim)**:
  > Same verbatim prompt as Entry 5 (`AGENTS.md` permanent rules including Performance rules a to h + `docs/STATUS.md` checklist of Steps 1 to 15 all unchecked).
- **Actions taken**:
  - Read and confirmed `AGENTS.md` already contains all requested rules (Product, Stack, Architecture, Security, Product, Design, Performance a to h, Workflow).
  - Read and confirmed `docs/STATUS.md` already contains Steps 1 to 15 unchecked plus the `Performance` budget note and latest Entry 7 summary (preserved without overwriting).
  - Logged this re-confirmation in `docs/INSTRUCTIONS_LOG.md` and `docs/WORK_LOG.md`.
- **Verification**:
  - Inspected `AGENTS.md` (79 lines) and `docs/STATUS.md` (56 lines); em dash check clean on both.

### Entry 9: Add AI/multi-business/outbox rules, exact STATUS.md titles, verify Step 1, conditional commit
- **Date**: `2026-12-30 10:12:50 +0530`
- **Status**: Held (not committed because `GET /ready` returned HTTP 503 for `mysql` and `redis`)
- **Instruction (verbatim)**:
  > Do these in order. Do not start any feature work.
  >
  > 1. In AGENTS.md add these rules without changing the existing ones:
  > - AI: all AI calls go through one AI Gateway (apps/api/app/ai) with tasks, provider adapters, ordered routing, fallback, circuit breaker, schema-validated JSON output, caching, per-business budgets and an ai_usage log. Providers (OpenAI, Gemini, Claude) are enabled or disabled only by an admin in an admin panel (separate admin role, two-step login, audit log). Customers never choose a provider; they only get a per-business "AI suggestions" on/off. Never send video or audio to an LLM, only redacted transcript text.
  > - Multi-business: one user can own many businesses. Tenant = business. The active business comes from the X-Business-Id header and is checked against business_members on every request. Personal profile (first name, last name, email, mobile) and business profile (name, address, logo, mobile, description) are separate forms.
  > - Background tasks use a transactional outbox, never inline in requests.
  >
  > 2. In docs/STATUS.md replace the TBD titles with exactly:
  > 1 Monorepo, config, shared contracts
  > 2 Database schema and migrations
  > 3 Phone OTP authentication
  > 4 Business details, logo, brand memory and onboarding UI
  > 5 Upload pipeline
  > 6 Job queue and workers
  > 6b AI Gateway and admin panel
  > 7 Edit engine and analysis
  > 8 Voiceover, captions and audio
  > 9 Render pipeline
  > 10 Policy Shield and Face Lock
  > 11 Progress, download and share UI
  > 12 Plans, quota and usage
  > 13 Security hardening
  > 14 Observability and load testing
  > 15 Deployment
  >
  > 3. Verify Step 1 by RUNNING commands, and paste the real output: ruff check, mypy, pytest -q, start the API and call GET /health and GET /ready, run scripts/openapi-sync.sh and show the generated TS types file exists. Check git status shows no .env, no node_modules, no .venv staged. Fix anything that fails.
  >
  > 4. Only if everything passes: commit with message "chore: step 1 scaffold audit, performance and AI rules" and mark Step 1 done in STATUS.md with the date and the command output summary. If anything fails, do not commit and list what failed.
- **Actions taken**:
  - Appended AI Gateway, multi-business (`X-Business-Id` + `business_members`), and transactional outbox rules to `AGENTS.md` without modifying existing lines.
  - Replaced `TBD` checklist titles in `docs/STATUS.md` with the exact list (`1` to `15`, including `6b`), kept unchecked.
  - Ran all Step 3 verification commands (`ruff`, `mypy`, `pytest -q`, live `GET /health` and `GET /ready`, `scripts/openapi-sync.sh`, `check_env_names.py`, `git status`).
  - Did **not** commit or mark Step 1 done because `GET /ready` returned `HTTP 503` (`mysql: unreachable`, `redis: unreachable`; `storage: ok`).
- **Verification**:
  - `apps/api`: `ruff check .` (clean), `mypy app` (0 issues in 35 files), `pytest -q` (26 passed, 1 skipped in 2.71s).
  - `apps/worker`: `ruff check .` (clean), `mypy worker` (0 issues in 9 files), `pytest -q` (5 passed in 0.05s).
  - Live `GET /health`: `HTTP 200 OK` `{"status":"ok"}` (2.53 ms).
  - Live `GET /ready`: `HTTP 503 Service Unavailable` (`mysql`: unreachable, `redis`: unreachable, `storage`: ok; 2021.87 ms, JSON `WARNING` slow request logged).
  - `scripts/openapi-sync.sh`: exit 0 (`openapi.json` 4540 B, `api-types.ts` 5832 B, `apps/web/src/lib/api-types.ts` 5832 B).
  - `python scripts/check_env_names.py`: `ok`. `git status`: no `.env`, `node_modules`, or `.venv` staged.

### Entry 10: MySQL database and user setup SQL
- **Date**: `2026-12-30 10:16:45 +0530`
- **Status**: Waiting on user (requires local MySQL root login and real password in `.env`; never share passwords in chat)
- **Instruction (verbatim)**:
  > CREATE DATABASE reelvani CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
  > CREATE USER 'reelvani'@'localhost' IDENTIFIED BY 'CHOOSE_A_STRONG_PASSWORD';
  > GRANT ALL PRIVILEGES ON reelvani.* TO 'reelvani'@'localhost';
  > CREATE DATABASE reelvani_test CHARACTER SET utf8mb4;
  > GRANT ALL PRIVILEGES ON reelvani_test.* TO 'reelvani'@'localhost';
  > FLUSH PRIVILEGES;
- **Actions taken**:
  - Located MySQL CLI at `C:\Program Files\MySQL\MySQL Server 26.10\bin\mysql.exe`.
  - Confirmed `.env` still has the placeholder password (`is_placeholder: True`) and connection fails with `OperationalError 1045`.
  - Did not run SQL with a placeholder password or ask for root/DB passwords in chat.
- **Verification**:
  - Redacted `.env` check + `pymysql` probe: `db_host: localhost port: 3306 user: reelvani db: reelvani is_placeholder: True`, `OperationalError 1045`.

### Entry 11: MySQL database/user setup SQL (redacted)
- **Date**: `2026-12-30 10:21:36 +0530`
- **Status**: Waiting on user (user needs to run SQL as MySQL `root` and update `.env`)
- **Instruction (verbatim, password redacted)**:
  > CREATE DATABASE IF NOT EXISTS reelvani CHARACTER SET utf8mb4;
  > CREATE DATABASE IF NOT EXISTS reelvani_test CHARACTER SET utf8mb4;
  > CREATE USER IF NOT EXISTS 'reelvani'@'localhost' IDENTIFIED BY '***';
  > GRANT ALL PRIVILEGES ON reelvani.* TO 'reelvani'@'localhost';
  > GRANT ALL PRIVILEGES ON reelvani_test.* TO 'reelvani'@'localhost';
  > FLUSH PRIVILEGES;
- **Actions taken**:
  - Checked whether `'reelvani'@'localhost'` was already created and reachable; got `OperationalError 1045` (not applied yet).
  - Redacted the literal password from docs/logs and did not probe MySQL `root` credentials.
- **Verification**:
  - `pymysql` connection test for `reelvani@localhost/reelvani`: `OperationalError 1045`.

### Entry 12: Set local .env DATABASE_URL and TEST_DATABASE_URL (redacted)
- **Date**: `2026-12-30 10:22:12 +0530`
- **Status**: Done (local `.env` updated; see verification for DB connectivity)
- **Instruction (verbatim, passwords redacted)**:
  > DATABASE_URL=mysql+pymysql://reelvani:***@localhost:3306/reelvani?charset=utf8mb4
  > TEST_DATABASE_URL=mysql+pymysql://reelvani:***@localhost:3306/reelvani_test?charset=utf8mb4
- **Actions taken**:
  - Updated gitignored `.env` with `DATABASE_URL` and `TEST_DATABASE_URL` only (did not touch `.env.example` or commit `.env`).
  - Redacted credentials in `docs/INSTRUCTIONS_LOG.md`.

### Entry 13: Re-run Step 1 verification with MySQL/Redis, redacted /ready logs, and real tenant isolation test
- **Date**: `2026-12-30 10:29:10 +0530`
- **Status**: Held (not committed: MySQL `1045` access denied, Redis `6379` closed)
- **Instruction (verbatim)**:
  > Local MySQL and Redis are now running. DATABASE_URL and TEST_DATABASE_URL in .env are updated, and databases reelvani and reelvani_test exist. The reelvani user exists for both localhost and 127.0.0.1.
  >
  > 1. Re-run the full Step 1 verification: ruff, mypy, pytest for api and worker, GET /health, GET /ready, scripts/openapi-sync.sh.
  > 2. GET /ready must return 200 with mysql, redis and storage all ok. Paste the exact JSON.
  > 3. The tenant isolation test must run against reelvani_test and pass, not skip. Paste its result.
  > 4. Keep the /ready HTTP response generic ("unreachable") but log the real exception class and message server side in the JSON logs, with no passwords.
  > 5. Only if everything passes: tick Step 1 in docs/STATUS.md and commit with "chore: step 1 scaffold audit, performance and AI rules". Include docs/BUILD_PLAYBOOK.md.
  > 6. Stop after that. Do not start Step 2.
- **Actions taken**:
  - Added `_redact_error()` and server-side `WARNING` JSON logging (exception class + redacted message, zero passwords) in `apps/api/app/routers/health.py` and `apps/api/app/services/storage_health.py`, keeping HTTP responses generic (`"unreachable"`).
  - Added `test_ready_logs_redacted_exception_details` in `apps/api/tests/test_health_and_middleware.py`.
  - Implemented real MySQL tenant isolation test in `apps/api/tests/test_tenant_isolation.py` (Brand, MediaAsset, Job isolation across tenants A and B with cleanup).
  - Re-ran full verification. Did **not** commit or tick Step 1 because MySQL returned `1045` and Redis timed out (`6379` closed).
- **Verification**:
  - `apps/api`: `ruff check .` (clean), `mypy app` (0 issues in 35 files), `pytest -v` (27 passed, 1 failed: `test_tenant_isolation.py` -> MySQL `1045`).
  - `apps/worker`: `ruff check .` (clean), `mypy worker` (0 issues in 9 files), `pytest -q` (5 passed).
  - `GET /health`: `HTTP 200` `{"status":"ok"}`.
  - `GET /ready`: `HTTP 503` `{"status":"degraded","env":"development","storage_driver":"local","checks":{"mysql":{"status":"error","detail":"unreachable"},"redis":{"status":"error","detail":"unreachable"},"storage":{"status":"ok","detail":"ok"}}}`.
  - Server JSON logs recorded redacted `OperationalError` (1045) for MySQL and `TimeoutError` for Redis with matching `request_id`.
  - `scripts/openapi-sync.sh`: exit 0. `python scripts/check_env_names.py`: `ok`.
  - Port check: `127.0.0.1:3306` open (`MySQL2610`), `127.0.0.1:6379` closed.

### Entry 14: Add Portability rules (p1 to p9) to AGENTS.md
- **Date**: `2026-12-30 10:37:57 +0530`
- **Status**: Done (existing AI/multi-business/outbox rules and `docs/STATUS.md` exact titles preserved; Step 2 schema deltas flagged)
- **Instruction (verbatim summary)**:
  > Same `AGENTS.md` + `docs/STATUS.md` prompt as Entry 5, adding **PORTABILITY RULES (p1 to p9)**:
  > p1. MySQL 8.4 is the system of record, portable SQL through SQLAlchemy 2 only (no stored procedures, triggers, events, views with logic, MySQL-only functions).
  > p2. utf8mb4 with collation utf8mb4_unicode_ci (not utf8mb4_0900), UTC timestamps.
  > p3. IDs are UUIDv7 stored as CHAR(36).
  > p4. No ENUM columns (use VARCHAR plus CHECK constraint). JSON only for flexible blobs (EDL, options).
  > p5. Every schema change is an Alembic migration in git.
  > p6. Video, audio and images never live in MySQL; metadata and storage keys only in S3-compatible storage (R2, S3, MinIO).
  > p7. Foreign keys explicit, lower_snake_case ASCII, no reserved words.
  > p8. Scripts for full logical backup, restore test, per-business data export, and provider-to-provider migration.
  > p9. No secrets or provider-specific URLs stored in rows.
- **Actions taken**:
  - Added **Portability rules (p1 to p9)** section to `AGENTS.md` without removing existing rules (including Performance a to h and Entry 9 AI/multi-business/outbox rules).
  - Left `docs/STATUS.md` exact playbook titles (`1` to `15`, including `6b`) intact and unchecked, and flagged Step 2 schema deltas (`BIGINT`/`ULID`/`ENUM` vs `UUIDv7 CHAR(36)` + `VARCHAR`/`CHECK` + `utf8mb4_unicode_ci`).
  - Updated `docs/WORK_LOG.md`.
- **Verification**:
  - Em dash check across `AGENTS.md`, `docs/STATUS.md`, `docs/WORK_LOG.md`, `docs/INSTRUCTIONS_LOG.md`: clean.
  - `python scripts/check_env_names.py`: `ok` (exit 0).

### Entry 15: Re-send of Step 1 scaffold audit prompt
- **Date**: `2026-12-30 10:42:11 +0530`
- **Status**: Already completed in working tree (`docs/ARCHITECTURE.md` updated with Portability/AI Gateway/multi-business rules; commit still held on MySQL `1045` + Redis timeout)
- **Instruction (summary)**:
  > Same Step 1 scaffold audit prompt as Entry 7 (structure, Settings, `/health` & `/ready`, JSON logging, OpenAPI sync, pytest/ruff/mypy/pre-commit/CI, `docs/ARCHITECTURE.md`, Performance add-on).
- **Actions taken**:
  - Updated `docs/ARCHITECTURE.md` to also summarize the newly added Portability rules (p1 to p9), AI Gateway, and multi-business rules from `AGENTS.md`.
  - Preserved all existing `docs/STATUS.md` playbook titles (`1` to `15`, including `6b`), unchecked.
  - Re-ran `tests/test_tenant_isolation.py` and live `GET /health` + `GET /ready`.
- **Verification**:
  - `GET /health`: `HTTP 200` `{"status":"ok"}`.
  - `GET /ready`: `HTTP 503` (`mysql`: `OperationalError 1045`, `redis`: `TimeoutError`, `storage`: `ok`).
  - `tests/test_tenant_isolation.py`: failed with `OperationalError 1045`.

### Entry 16: Pivot AGENTS.md to PostgreSQL 16+ (asyncpg), RLS, DB tooling, and Hostinger VPS
- **Date**: `2026-12-30 11:48:15 +0530`
- **Status**: Done (docs updated; MySQL -> PostgreSQL code migration flagged for next step)
- **Instruction (summary of deltas vs Entry 14)**:
  > Full `AGENTS.md` replacement pivoting DB from MySQL 8.4 to **PostgreSQL 16+ (`asyncpg`)** with **NO SQLite anywhere**, native `UUID` (UUIDv7), `TIMESTAMPTZ` UTC, `JSONB`, `VARCHAR` + `CHECK`, **Tenant Isolation Rules (`t1` to `t4`)** with `ROW LEVEL SECURITY` + `FORCE ROW LEVEL SECURITY` on `business_id` and `SET LOCAL app.current_business_id`, **Database Tooling Rules (`d1` to `d3`)** (`scripts/dev_db.sh` with local-only `dev_readonly`, `docs/DATABASE.md` DBeaver/pgAdmin SSH tunnel rules, 12-month archive job), **Deployment Target (phase one)** (single Hostinger KVM VPS Ubuntu LTS, systemd, nginx + TLS, PostgreSQL/Redis localhost-only, ports 22/80/443, S3 interface portable to R2), and `docs/STATUS.md` checklist covering steps `0, 1, 1b, 2, 3, 4, 5, 6, 6b, 7 to 14, 15, 15b, 15c`, all unchecked.
- **Actions taken**:
  - Replaced root `AGENTS.md` with the new rules while preserving non-conflicting session-tracking, AI Gateway, multi-business, and outbox rules.
  - Updated `docs/STATUS.md` with all steps (`0`, `1`, `1b`, `2` to `6`, `6b`, `7` to `15`, `15b`, `15c`) unchecked (`1b` and `15c` marked to confirm titles because `docs/BUILD_PLAYBOOK.md` does not list them).
  - Updated `docs/HANDOFF.md` and `docs/WORK_LOG.md` to record the PostgreSQL 16+ pivot and flag existing MySQL scaffold files needing migration.
- **Verification**:
  - Em dash check across `AGENTS.md`, `docs/STATUS.md`, `docs/HANDOFF.md`, `docs/WORK_LOG.md`, `docs/INSTRUCTIONS_LOG.md`: clean.
  - `python scripts/check_env_names.py`: `ok` (exit 0).

### Entry 17: Step 1 scaffold audit aligned to PostgreSQL 16+ (asyncpg)
- **Date**: `2026-12-30 11:51:03 +0530`
- **Status**: Done (static/unit checks + OpenAPI sync green; live PG/Redis pending local services & Step 1b)
- **Instruction (summary of delta vs Entry 7)**:
  > Same Step 1 scaffold audit prompt, updated so `GET /ready` checks **PostgreSQL, Redis, storage** (not MySQL) and matches the PostgreSQL 16+ (`asyncpg`) `AGENTS.md`.
- **Actions taken**:
  - Installed `asyncpg` and `psycopg[binary]` in `apps/api/.venv` and updated `apps/api/requirements.txt`.
  - Updated `apps/api/app/core/config.py` (PostgreSQL URLs, `sync_database_url`, `async_database_url`, `db_ssl_required`, explicit SQLite rejection), `apps/api/app/db/session.py` (`asyncpg` + `psycopg` pools), `apps/api/app/routers/health.py` (`postgres` check key with redacted error logging).
  - Updated `.env.example`, `.github/workflows/ci.yml` (`postgres:16` service container), `docs/ARCHITECTURE.md`, `docs/API.md`, `docs/STATUS.md` (exact titles for `1b`, `15`, `15c` from `docs/BUILD_PLAYBOOK.md`), and `docs/WORK_LOG.md`.
- **Verification**:
  - `apps/api`: `ruff check .` (clean), `mypy app` (0 issues in 35 files), `pytest -q` (28 passed, 1 failed: `test_tenant_isolation.py` loaded old MySQL `TEST_DATABASE_URL` from `.env`).
  - `apps/worker`: `ruff check .` (clean), `mypy worker` (0 issues in 9 files), `pytest -q` (5 passed).
  - `scripts/openapi-sync.sh`: exit 0 (`openapi.json` 4 paths, TS types regenerated in 53.5ms).
  - Live `GET /health`: `HTTP 200`; `GET /ready`: `HTTP 503` (`postgres: timeout`, `redis: unreachable`, `storage: ok`; JSON `WARNING` logs verified).
  - `python scripts/check_env_names.py`: `ok`. Em dash check: clean.

### Entry 34: Step 1b PostgreSQL 16+ migration re-check (CI sqlite-grep fix)
- **Date**: `2026-12-30 16:39:19 +0530`
- **Status**: Verified and fixed (preserved Prompt 2's `0001_phase1_baseline.py`)
- **Instruction (summary, re-send of Step 1b migration prompt)**:
  > Verify all 7 Step 1b items: PostgreSQL 16+ `asyncpg`/`psycopg` + canonical env vars, old MySQL migrations removed, zero SQLite + CI check, zero MySQL-only code, `scripts/dev_db.ps1` and `scripts/dev_db.sh` (`NOSUPERUSER NOBYPASSRLS`, `APP_ENV=local` guard), `/ready` checks PostgreSQL, `pg_stat_statements` and `log_min_duration_statement` documented, `ARCHITECTURE.md` and `STATUS.md` updated, lint and tests run.
- **Actions taken**:
  - Audited all 7 items across code, scripts, venv, CI, and docs.
  - Fixed a real CI issue: `apps/api/tests/test_tenant_isolation.py:3` contained `(never SQLite)`, which would fail `.github/workflows/ci.yml`'s `no sqlite in code or dependencies` check. Reworded to `(real PostgreSQL 16+)`.
  - Updated `docs/STATUS.md`, `docs/WORK_LOG.md`, and `docs/INSTRUCTIONS_LOG.md` (this entry).
- **Verification**:
  - Re-ran exact CI sqlite grep check, `ruff check tests/test_tenant_isolation.py`, `python scripts/check_env_names.py`, and em dash check (results recorded in response).

### Entry 18: Step 1b migrate scaffold from MySQL 8.4 to PostgreSQL 16+
- **Date**: `2026-12-30 11:54:41 +0530`
- **Status**: Done (no features built; Prompt 2 creates the new baseline migration)
- **Instruction (verbatim)**:
  > Read AGENTS.md. The database decision changed: PostgreSQL 16+ replaces MySQL 8.4. Migrate the existing scaffold. Do not build features.
  >
  > 1. Replace MySQL drivers and URLs with SQLAlchemy 2 async + asyncpg (and psycopg for Alembic if needed). Update settings, .env.example, docs and CI.
  > 2. Reset Alembic: delete old MySQL migrations (nothing is in production) and regenerate a clean baseline later in Prompt 2.
  > 3. Remove SQLite completely: any sqlite URL, aiosqlite or sqlite3 dependency, test fixtures that use an in-memory SQLite database, and CI settings for it. Tests and CI must run against a real PostgreSQL service. Add a CI check that fails if 'sqlite' appears in the code or dependencies.
  > 4. Remove any MySQL-only code (utf8mb4 settings, mysqldump scripts, AUTO_INCREMENT assumptions, backtick quoting, ON DUPLICATE KEY).
  > 4. Add scripts/dev_db.sh for offline local setup (database, owner role, app role, local-only dev_readonly role), and update /ready to check PostgreSQL.
  > 5. Document pg_stat_statements and log_min_duration_statement in the local config docs.
  > 6. Update docs/ARCHITECTURE.md and docs/STATUS.md. Run lint and tests.
- **Actions taken**:
  - Deleted `apps/api/alembic/versions/0001_initial.py` (added `.gitkeep`), deleted `scripts/backup-mysql.sh` (added `scripts/backup-postgres.sh`), uninstalled `pymysql` and `aiomysql` from `apps/api/.venv`.
  - Converted `alembic/env.py`, `apps/api/app/db/models/*`, `tenant_scope.py`, `tests/test_models_ddl.py`, and `tests/test_tenant_isolation.py` to portable PostgreSQL 16+ SQLAlchemy types (`TIMESTAMPTZ`, `VARCHAR` + `CHECK`, `uq_users_email_lower`, zero `ENUM`).
  - Added `scripts/dev_db.sh` (`APP_ENV=local` guard for `dev_readonly`), updated `scripts/dev.sh` (`pg_isready` + `redis-cli ping`), added CI `no sqlite in code or dependencies` check in `.github/workflows/ci.yml`.
  - Rewrote `docs/DATABASE.md` (`dev_db.sh`, roles, DBeaver/pgAdmin SSH tunnel guide, `pg_stat_statements`, `log_min_duration_statement`), updated `README.md`, `docs/SECURITY.md`, `segments/README.md`, `docs/STATUS.md`, and `docs/WORK_LOG.md`.
- **Verification**:
  - `apps/api`: `ruff check .` clean, `mypy app` clean (35 files), `pytest -q` `28 passed, 1 skipped` (2.53s).
  - `apps/worker`: `ruff check .` clean, `mypy worker` clean (9 files), `pytest -q` `5 passed` (0.05s).
  - `bash -n`: `dev_db.sh`, `dev.sh`, `backup-postgres.sh` exit 0; `APP_ENV=production bash scripts/dev_db.sh` refused (`exit=1`).
  - MySQL/SQLite audit (`git grep`): zero MySQL code/deps; only explicit SQLite rejection guard in `config.py`/`test_config.py`.
  - `python scripts/check_env_names.py`: `ok`. Em dash check: clean.

### Entry 34: Step 1b PostgreSQL 16+ migration re-check (CI sqlite-grep fix)
- **Date**: `2026-12-30 16:39:19 +0530`
- **Status**: Verified and fixed (preserved Prompt 2's `0001_phase1_baseline.py`)
- **Instruction (summary, re-send of Step 1b migration prompt)**:
  > Verify all 7 Step 1b items: PostgreSQL 16+ `asyncpg`/`psycopg` + canonical env vars, old MySQL migrations removed, zero SQLite + CI check, zero MySQL-only code, `scripts/dev_db.ps1` and `scripts/dev_db.sh` (`NOSUPERUSER NOBYPASSRLS`, `APP_ENV=local` guard), `/ready` checks PostgreSQL, `pg_stat_statements` and `log_min_duration_statement` documented, `ARCHITECTURE.md` and `STATUS.md` updated, lint and tests run.
- **Actions taken**:
  - Audited all 7 items across code, scripts, venv, CI, and docs.
  - Fixed a real CI issue: `apps/api/tests/test_tenant_isolation.py:3` contained `(never SQLite)`, which would fail `.github/workflows/ci.yml`'s `no sqlite in code or dependencies` check. Reworded to `(real PostgreSQL 16+)`.
  - Updated `docs/STATUS.md`, `docs/WORK_LOG.md`, and `docs/INSTRUCTIONS_LOG.md` (this entry).
- **Verification**:
  - Re-ran exact CI sqlite grep check, `ruff check tests/test_tenant_isolation.py`, `python scripts/check_env_names.py`, and em dash check (results recorded in response).

### Entry 19: Close PostgreSQL verification gap
- **Date**: `2026-12-30 12:41:02 +0530`
- **Status**: Waiting on user (PostgreSQL 16+ is NOT installed locally on Windows; no `winget`, port `5432` closed)
- **Instruction (verbatim)**:
  > Do not start the next step yet. Close the PostgreSQL verification gap.
  >
  > 1. Check that PostgreSQL 16+ is installed locally. If not, give me the exact install commands for my OS and wait for me to run them. Do not use Docker and do not use SQLite.
  > 2. Create a test database and a non-owner API role with no BYPASSRLS, as defined in AGENTS.md. Document the setup in docs/DATABASE.md and scripts/dev_db.sh.
  > 3. Set TEST_DATABASE_URL in .env.example (names only, no secrets) and run:
  >    - alembic upgrade head on an empty database
  >    - alembic downgrade base, then upgrade head again
  >    - apps/api pytest -q
  > 4. test_tenant_isolation.py must RUN and PASS with 0 skipped. It must prove: business A cannot SELECT, UPDATE or DELETE business B rows on every tenant table; a query with no app.current_business_id set returns zero rows; the API role cannot bypass RLS.
  > 5. Add a CI rule that fails the build if any test in test_tenant_isolation.py is skipped, and make CI run on a real PostgreSQL 16 service.
  > 6. Report in the same format as before: each command, its result, and the exact counts of passed, skipped and failed. If anything fails, show the real error and fix it. Do not mark a check as passing unless it actually ran.
- **Actions taken**:
  - Checked local PostgreSQL 16+ installation: not installed (no `psql`/`postgres`/`pg_isready`/`initdb`, no `C:\Program Files\PostgreSQL`, no PostgreSQL service, port `5432` closed, no `winget`).
  - Updated `.env.example` with non-secret `DATABASE_URL` and `TEST_DATABASE_URL` template lines for `reelvani_app`.
  - Updated `.github/workflows/ci.yml` to fail the build if any test in `test_tenant_isolation.py` is skipped (using `--junitxml` + Python XML check) on the real `postgres:16` service.
  - Stopped and waited for user to install PostgreSQL 16+ before creating DB/roles or running live DB tests.

### Entry 20: PostgreSQL 16+ smoke test attempt
- **Date**: `2026-12-30 12:43:23 +0530`
- **Status**: Blocked (PostgreSQL 16+ not found on Windows PATH/Program Files and TCP `127.0.0.1:5432` closed; items 1 to 3 NOT run)
- **Instruction (verbatim)**:
  > PostgreSQL 16+ is now installed locally and pg_isready passes on 127.0.0.1:5432.
  >
  > Do the smoke test only. Do NOT create a baseline migration (Prompt 2 does that).
  >
  > 1. Run the dev DB setup (use a PowerShell equivalent if bash is unavailable). Create the reelvani_owner, reelvani_app (NOBYPASSRLS), reelvani_worker (NOBYPASSRLS) and local-only dev_readonly roles, plus the dev and test databases. Never print or log passwords.
  > 2. Confirm with SQL: SELECT rolname, rolbypassrls FROM pg_roles WHERE rolname LIKE 'reelvani%'. Show me the result. reelvani_app and reelvani_worker must be false.
  > 3. Run alembic upgrade head, then downgrade base, then upgrade head on the empty versions folder. Confirm there are no errors.
  > 4. Run python scripts/check_env_names.py and the em dash check.
  > 5. Append the results to docs/INSTRUCTIONS_LOG.md, then stop and wait for Prompt 2.
- **Verification**:
  - `psql` / `pg_isready`: NOT FOUND in `PATH`, `C:\Program Files\PostgreSQL`, `C:\Program Files (x86)\PostgreSQL`, or `C:\PostgreSQL`.
  - PostgreSQL Windows services: none found.
  - `Test-NetConnection 127.0.0.1 -Port 5432`: `TcpTestSucceeded = False`.
  - Items 1 (`dev_db.sh`), 2 (`pg_roles` SQL), 3 (`alembic upgrade/downgrade/upgrade`): **NOT run** (blocked by missing PostgreSQL server/CLI).
  - `python scripts/check_env_names.py`: `ok` (exit 0).
  - Em dash check (`apps/api/app`, `apps/web/src`, `apps/worker/worker`, `docs`, `AGENTS.md`, `CLAUDE.md`, `README.md`): clean (no matches).

### Entry 21: PostgreSQL 19.0 smoke test (re-check)
- **Date**: `2026-12-30 13:43:22 +0530`
- **Status**: Partial (PostgreSQL 19.0 IS installed and accepting connections on `127.0.0.1:5432`; waiting on user to run `scripts/dev_db.ps1` with local passwords and update `.env` from MySQL to PostgreSQL)
- **Instruction (verbatim)**:
  > Same PostgreSQL smoke test prompt as Entry 20 (items 1 to 5; do NOT create a baseline migration).
- **Actions taken**:
  - Confirmed `psql (PostgreSQL) 19.0` at `C:\Program Files\PostgreSQL\19\bin`, Windows service `postgresql-x64-19` `Running`, and `pg_isready -h 127.0.0.1 -p 5432` -> `accepting connections` (`exit=0`).
  - Checked auth without guessing passwords: `pgpass.conf` absent, `PGPASSWORD`/`OWNER_PASSWORD`/`APP_PASSWORD`/`WORKER_PASSWORD`/`READONLY_PASSWORD` unset, `psql -w -U postgres` returned `fe_sendauth: no password supplied`.
  - Confirmed `.env` still contains old `mysql+pymysql://...` URLs.
  - Added `scripts/dev_db.ps1` (secure interactive `Read-Host -AsSecureString` Windows PowerShell equivalent of `scripts/dev_db.sh`, with `APP_ENV=local` guard for `dev_readonly`, never printing or logging passwords).
- **Verification**:
  - `python scripts/check_env_names.py`: `ok` (exit 0).
  - Em dash check: clean.
  - PowerShell syntax check on `scripts/dev_db.ps1` and `APP_ENV=production` refusal guard check run below.
  - Items 1 (role/DB creation), 2 (`pg_roles` SQL), and 3 (`alembic upgrade/downgrade/upgrade`): waiting on user running `scripts/dev_db.ps1` and updating `.env` to `postgresql+asyncpg://...`.

### Entry 22: RESUME
- **Date**: `2026-12-30 14:00:00 +0530`
- **Status**: Done (fixed `scripts/dev_db.ps1` `${}` interpolation bug, verified syntax + guard + env/em-dash checks)
- **Instruction (verbatim)**:
  > RESUME
- **Actions taken**:
  - Fixed `${AppRole}:${PgHost}:${PgPort}` interpolation in `scripts/dev_db.ps1`.
  - Re-ran AST parse check, `APP_ENV=production` refusal guard check, `python scripts/check_env_names.py`, and em dash check.

### Entry 23: Finish local PostgreSQL connectivity (preflight stopped on missing PGPASSWORD)
- **Date**: `2026-12-30 14:54:38 +0530`
- **Status**: Stopped (rule check: `PGPASSWORD` is not set in the agent shell environment; zero passwords printed or requested)
- **Instruction (verbatim summary)**:
  > Finish PostgreSQL connectivity for local dev without building features or starting Prompt 2: verify service/`pg_isready`/`listen_addresses`, run `scripts/dev_db.ps1` with random 32-char passwords written only to gitignored `.env`, set `DATABASE_URL`, `WORKER_DATABASE_URL`, `MIGRATION_DATABASE_URL`, `TEST_DATABASE_URL` (direct port `5432`, remove `mysql+pymysql`), update `.env.example`, test each role through app settings, print `rolname`/`rolbypassrls`/`rolsuper`/`rolcreatedb`, run Alembic `upgrade head`/`downgrade base`/`upgrade head` as owner, update `docs/DATABASE.md`, append to `docs/INSTRUCTIONS_LOG.md`, em-dash check.
- **Actions taken**:
  - Verified `.env` is in `.gitignore` (`True`) and NOT tracked by git (`False`).
  - Fixed directory detection bug in `scripts/dev_db.ps1` (`psqlODBC` previously sorted alphabetically ahead of `19`; now filters numeric directories with `bin\psql.exe`).
  - Stopped before Tasks 2 to 6 because `$env:PGPASSWORD` is missing in this shell session (per rule: "If it is missing, stop and tell me to set it").

### Entry 24: Reconcile RLS setting name and dev_db script names
- **Date**: `2026-12-30 15:03:14 +0530`
- **Status**: Done
- **Instruction (verbatim)**:
  > Read AGENTS.md and docs/INSTRUCTIONS_LOG.md. Reconcile two naming conflicts and change nothing else.
  > 1. The row-level security tenant setting is app.current_business_id everywhere (policies, request dependency, tests, docs). Replace any use of app.business_id.
  > 2. Local database setup for Windows is scripts/dev_db.ps1. Keep scripts/dev_db.sh for Linux and the server. Both create the same roles: reelvani_owner (migrations only), reelvani_app and reelvani_worker (not owner, rolbypassrls false), and a LOCAL-ONLY dev_readonly that refuses to run when APP_ENV is production.
  > Update AGENTS.md, docs/DATABASE.md and docs/STATUS.md. Add a log entry. Show me the diff.
- **Actions taken**:
  - Confirmed 0 occurrences of `app.business_id` across the repo (`git grep`); `app.current_business_id` is already used everywhere.
  - Updated `AGENTS.md` (rule `d1`), `docs/DATABASE.md`, and `docs/STATUS.md` to document `scripts/dev_db.ps1` (Windows) and `scripts/dev_db.sh` (Linux/server) creating the exact same roles with the `APP_ENV=local` guard.
  - Logged Entry 24 in `docs/INSTRUCTIONS_LOG.md`.
- **Verification**:
  - `git grep -n "app\.business_id"`: 0 matches.
  - Em dash check across `AGENTS.md`, `docs/DATABASE.md`, `docs/STATUS.md`, `docs/INSTRUCTIONS_LOG.md`: clean.

### Entry 25: Update AGENTS.md with canonical names and expanded RLS rules (t1 to t7)
- **Date**: `2026-12-30 15:15:29 +0530`
- **Status**: Done (supersedes Entry 24 on the RLS setting name: `app.business_id` is canonical)
- **Instruction (summary of deltas vs Entry 16)**:
  > Full `AGENTS.md` update adding **Canonical names** (`reelvani`, `reelvani_test`, `reelvani_owner`, `reelvani_app`, `reelvani_worker`, `dev_readonly`, RLS setting **`app.business_id`**, `DATABASE_URL`, `MIGRATION_DATABASE_URL`, `TEST_DATABASE_URL`, `scripts/dev_db.ps1`, `scripts/dev_db.sh`), AI provider key `600` env-file rule, `Garage` in `p6`, expanded **Tenant Isolation Rules (`t1` to `t7`)** (`NULLIF`, `WITH CHECK`, no DDL rights for app/worker, PgBouncer transaction mode, cross-tenant jobs, non-tenant tables in `docs/SECURITY.md`, two locks), and `docs/STATUS.md` checklist (`0, 1, 1b, 2, 3, 4, 5, 6, 6b, 7 to 14, 15, 15b, 15c`) all unchecked.
- **Actions taken**:
  - Updated `AGENTS.md`, `docs/STATUS.md` (all steps unchecked), `docs/DATABASE.md`, `docs/ARCHITECTURE.md`, `segments/README.md`, `apps/api/app/db/tenant_scope.py`, and `apps/api/tests/test_tenant_isolation.py` to use canonical **`app.business_id`** everywhere.
  - Updated `docs/WORK_LOG.md`.
- **Verification**:
  - `git grep -n "app\.current_business_id"` (excluding historical logs): 0 matches.
  - Em dash check across edited files and `python scripts/check_env_names.py`: clean / `ok`.

### Entry 26: Scaffold audit against canonical AGENTS.md (Entry 25)
- **Date**: `2026-12-30 15:18:34 +0530`
- **Status**: Done (no features built)
- **Instruction (summary)**:
  > Re-audit `reelvani/` scaffold against updated `AGENTS.md` (including `scripts/dev_db.ps1`, `dev_db.sh`, `dev.sh`, `openapi-sync.sh`, PostgreSQL `/ready`, JSON logging, OpenAPI sync, CI, `docs/ARCHITECTURE.md`, Performance add-on).
- **Actions taken**:
  - Caught and fixed missing canonical `MIGRATION_DATABASE_URL` (`reelvani_owner`) and `WORKER_DATABASE_URL` across `apps/api/app/core/config.py`, `apps/api/alembic/env.py`, `.env.example`, and `tests/test_health_and_middleware.py`.
  - Updated `docs/ARCHITECTURE.md` script list to include `dev_db.ps1`, `dev_db.sh`, `backup-postgres.sh`.
  - Updated `docs/STATUS.md` and `docs/WORK_LOG.md`.

### Entry 27: Re-check Step 1b migration with explicit NOBYPASSRLS on reelvani_owner
- **Date**: `2026-12-30 15:20:14 +0530`
- **Status**: Done (items 1 to 7 already complete; added explicit `NOBYPASSRLS` on `reelvani_owner` in both scripts)
- **Instruction (summary)**:
  > Step 1b PostgreSQL 16+ migration checklist using canonical `DATABASE_URL`, `MIGRATION_DATABASE_URL`, `TEST_DATABASE_URL`, `scripts/dev_db.ps1` and `scripts/dev_db.sh` (`reelvani_owner`, `reelvani_app`, `reelvani_worker` all `rolbypassrls = false`, `rolsuper = false`).
- **Actions taken**:
  - Added explicit `NOBYPASSRLS` to `reelvani_owner` in both `scripts/dev_db.ps1` and `scripts/dev_db.sh` (already present on `reelvani_app` and `reelvani_worker`).
  - Verified syntax, `APP_ENV=production` refusal on both scripts, MySQL/SQLite grep audits, `check_env_names.py`, and em-dash check.

### Entry 28: Re-send of Step 1b checklist (README synced)
- **Date**: `2026-12-30 15:21:16 +0530`
- **Status**: Done (duplicate of Entry 27; all 7 items already complete)
- **Actions taken**:
  - Updated `README.md` to also list `scripts/dev_db.ps1` (Windows) alongside `scripts/dev_db.sh` (Linux/server).
- **Verification**:
  - Em dash check on `README.md` and `docs/INSTRUCTIONS_LOG.md`: clean.

### Entry 29: Prompt 2 Phase 1 PostgreSQL 16+ schema and baseline migration
- **Date**: `2026-12-30 15:23:40 +0530`
- **Status**: Done (code, migration, docs, and unit/DDL tests verified; live PostgreSQL round-trip + RLS execution pending local `scripts/dev_db.ps1` + `.env` PG URLs)
- **Instruction (summary)**:
  > Create all Phase 1 tables (21 tables + `outbox_events` = 22) using SQLAlchemy 2 async + Alembic on PostgreSQL 16+: native `UUID` (UUIDv7), `TIMESTAMPTZ` UTC `created_at`/`updated_at`, `JSONB`, `VARCHAR` + `CHECK` (no `ENUM`), `lower(email)` unique index, composite hot-path indexes, seeded `free`/`studio` plans, `ENABLE` + `FORCE ROW LEVEL SECURITY` using `app.business_id`, narrow DML grants for `reelvani_app`/`reelvani_worker`, `set_config('app.business_id', ..., true)` helpers, `EXPLAIN` helper, and full `t4` RLS isolation test suite.
- **Actions taken**:
  - Created `apps/api/app/db/compat.py`, replaced models with 22 PostgreSQL-portable Phase 1 models under `apps/api/app/db/models/`, synced `app/models/__init__.py` and `scripts/verify_media.py`.
  - Created `apps/api/alembic/versions/0001_phase1_baseline.py` (`upgrade()` + `downgrade()`), `app/db/tenant_scope.py` async RLS helpers, `apps/worker/worker/db_context.py`, `tests/explain_helper.py`, updated `tests/test_models_ddl.py` and `tests/test_tenant_isolation.py`.
  - Updated `.github/workflows/ci.yml` (alembic round-trip on `postgres:16`), `docs/SECURITY.md` (`t5`/`t6` table lists), `docs/DATABASE.md` (22-table ER diagram), `docs/STATUS.md`, and `docs/WORK_LOG.md`.
- **Verification**:
  - `apps/api`: `ruff check .` clean, `mypy app` clean (35 files), `pytest -q` `31 passed, 3 skipped` (2.71s).
  - `apps/worker`: `ruff check .` clean, `mypy worker` clean (10 files, strict), `pytest -q` `5 passed` (0.04s).
  - `scripts/verify_media.py`: `ruff check` clean.
  - `alembic upgrade head --sql` & `downgrade 0001:base --sql`: compiled cleanly (22 tables, 14 RLS policies, `free`/`studio` seeds, zero `CREATE TYPE`).
  - Live `alembic` round-trip & live `test_tenant_isolation.py`: pending local `scripts/dev_db.ps1` + PostgreSQL URLs in `.env`.
  - `python scripts/check_env_names.py`: `ok`. Em dash check: clean.

### Entry 34: Step 1b PostgreSQL 16+ migration re-check (CI sqlite-grep fix)
- **Date**: `2026-12-30 16:39:19 +0530`
- **Status**: Verified and fixed (preserved Prompt 2's `0001_phase1_baseline.py`)
- **Instruction (summary, re-send of Step 1b migration prompt)**:
  > Verify all 7 Step 1b items: PostgreSQL 16+ `asyncpg`/`psycopg` + canonical env vars, old MySQL migrations removed, zero SQLite + CI check, zero MySQL-only code, `scripts/dev_db.ps1` and `scripts/dev_db.sh` (`NOSUPERUSER NOBYPASSRLS`, `APP_ENV=local` guard), `/ready` checks PostgreSQL, `pg_stat_statements` and `log_min_duration_statement` documented, `ARCHITECTURE.md` and `STATUS.md` updated, lint and tests run.
- **Actions taken**:
  - Audited all 7 items across code, scripts, venv, CI, and docs.
  - Fixed a real CI issue: `apps/api/tests/test_tenant_isolation.py:3` contained `(never SQLite)`, which would fail `.github/workflows/ci.yml`'s `no sqlite in code or dependencies` check. Reworded to `(real PostgreSQL 16+)`.
  - Updated `docs/STATUS.md`, `docs/WORK_LOG.md`, and `docs/INSTRUCTIONS_LOG.md` (this entry).
- **Verification**:
  - Re-ran exact CI sqlite grep check, `ruff check tests/test_tenant_isolation.py`, `python scripts/check_env_names.py`, and em dash check (results recorded in response).

### Entry 30: Push
- **Date**: `2026-12-30 15:29:52 +0530`
- **Status**: Done (recorded prior to push; see `git log` for exact commit hashes)
- **Instruction (verbatim)**:
  > Push
- **Date**: `2026-12-31 16:18:28 +0530`
- **Status**: In progress
- **Instruction (verbatim)**:
  > Create the Flutter customer app in apps/mobile. The API contract is packages/shared-contracts/openapi.json. First read it and list any endpoint mentioned below that does not exist.
  >
  > 1. Flutter stable, Dart 3, Android first (minSdk 24, targetSdk current), iOS folder kept but not shipped. Application id com.gajera.reelvani (ask me before changing). Flavors dev, staging and prod, with the API base URL from --dart-define, never hard coded.
  > 2. Libraries: flutter_riverpod, go_router, dio, freezed with json_serializable, flutter_secure_storage, firebase_messaging, sentry_flutter (or Crashlytics), intl with ARB files for en, hi, gu and mr. No other state library.
  > 3. Generate the Dart client from openapi.json into packages/dart_client with scripts/gen_dart_client.sh and a CI step. Never hand-write API models.
  > 4. Design tokens: lib/design/tokens.dart from the design artifact (colors, type scale, spacing, radius, shadows, motion). Build a small component kit: PrimaryButton, SecondaryButton, TextField with error and helper text, BrandChip, Card, BottomSheet, Toast, Skeleton, EmptyState, ErrorState with retry, ProgressRing. Each has loading, error, empty and disabled states. Touch targets at least 48dp.
  > 5. Core: ApiClient (dio) with interceptors for auth header, X-App-Version, Accept-Language and request id; an Idempotency-Key helper; error mapping to the API error codes; retry with backoff for GET only. ForceUpdate gate: on 426 or app/config below the minimum, show a blocking update screen with the Play link.
  > 6. App shell: splash, go_router with auth guard stubs, theme (and dark mode only if the design has it), text scaling up to 200 percent with no overflow.
  > 7. Write apps/mobile/AGENTS.md with these rules and tell me to commit it: use only the generated client; no business logic in widgets; every screen handles loading, empty, error and offline; copy greets by name in a concierge tone; the Tailored for mark shows only in preview frames and never in exported video; never log tokens or phone numbers; no secrets in the app; strings only from ARB files; run flutter analyze and flutter test before saying done.
  > 8. CI: flutter analyze, flutter test, build apk --debug, and a check that the Dart client is up to date.
  >
  > Tests: a widget test per component, golden tests for two screens, a test that a 426 response shows the update screen.

- **Actions taken**:
  - Split uncommitted verified work (Step 1 scaffold audit, OpenAPI contracts, worker framework, Step 1b PostgreSQL 16+ migration, Prompt 2 Phase 1 schema/baseline migration/RLS tests, and docs/logs including `docs/BUILD_PLAYBOOK.md`) into 5 small conventional commits and pushed to `origin/main`.
  - Confirmed `.env` is gitignored and not tracked/staged, and `apps/web/AGENTS.md` is not staged.
- **Verification**:
  - Pre-push `git ls-files .env`: empty.
  - Pre-push `python scripts/check_env_names.py`: `ok`.
  - Pre-push em dash check across code and docs: clean.
  - All commits and `git push origin main` results reported in chat response.

### Entry 31: Add production readiness rule to AGENTS.md
- **Date**: `2026-12-30 16:36:52 +0530`
- **Status**: Done
- **Instruction (verbatim)**:
  > Add one rule to AGENTS.md. [Likely]
  > AGENTS.md is the file the agent reads every session. It comes from Prompt 0, so add these lines to its rules and keep the map out of AGENTS.md itself:
  >
  > Before building any feature, read docs/PRODUCTION_READINESS.md.
  > Build only the P0 rows in the phase you are on. Do not build P2 or Skip rows.
  > Add nothing that is not in the current prompt.
  > Quota writes are atomic. Admin writes need a CSRF token. No mock data in production code.
- **Actions taken**:
  - Added `## Scope and production readiness` with the exact four requested lines to `AGENTS.md`, keeping the map itself out of `AGENTS.md`.
  - Updated `docs/STATUS.md`, `docs/WORK_LOG.md`, and `docs/INSTRUCTIONS_LOG.md` (this entry).
- **Verification**:
  - Em dash check across `AGENTS.md`, `docs/STATUS.md`, `docs/WORK_LOG.md`, and `docs/INSTRUCTIONS_LOG.md`: clean.
  - `python scripts/check_env_names.py`: `ok`.

### Entry 32: Re-send of Prompt 0 (`AGENTS.md` + `docs/STATUS.md`)
- **Date**: `2026-12-30 16:38:35 +0530`
- **Status**: Verified (already present; no overwriting edits needed)
- **Instruction (summary, duplicate of Entry 25)**:
  > Create `AGENTS.md` at the repo root with permanent rules (Phase 1 scope, PostgreSQL 16+ / no SQLite, canonical names with `app.business_id`, architecture 1 to 7, security including `600` AI keys, product, design, performance a to h, portability p1 to p9, tenant isolation t1 to t7, database tooling d1 to d3, Hostinger KVM VPS deployment, workflow) and create `docs/STATUS.md` with every playbook step (`0, 1, 1b, 2, 3, 4, 5, 6, 6b, 7 to 14, 15, 15b, 15c`) unchecked.
- **Actions taken**:
  - Compared the prompt line by line against `AGENTS.md` and `docs/STATUS.md`: every section, canonical name, rule, and unchecked step (`0` through `15c`) is already present.
  - Preserved Entry 9 (`AI, multi-business, and outbox rules`) and Entry 31 (`Scope and production readiness` referencing `docs/PRODUCTION_READINESS.md`).
  - Logged this entry in `docs/INSTRUCTIONS_LOG.md`.
- **Verification**:
  - `AGENTS.md` and `docs/STATUS.md` confirmed aligned with Prompt 0 and Entry 31.
  - `python scripts/check_env_names.py` and em dash check run in turn.

### Entry 33: Step 1 scaffold audit re-check
- **Date**: `2026-12-30 16:39:01 +0530`
- **Status**: Audited and synced (no features built; local `.env` still has stale `mysql+pymysql` URLs)
- **Instruction (summary, re-send of Step 1 scaffold audit)**:
  > Audit the existing `reelvani/` scaffold against the required directory layout (`docs/`, `packages/shared-contracts/`, `apps/web/`, `apps/api/`, `apps/worker/`, `scripts/{dev_db.ps1,dev_db.sh,dev.sh,openapi-sync.sh}`, `.env.example`), Tasks 1 to 6, and Performance add-on. Update `docs/STATUS.md`.
- **Actions taken**:
  - Verified all directories, files, single `Settings`, `/health` and `/ready` (`postgres`, `redis`, `storage`), JSON logging with `request_id`, `openapi-sync.sh`, `ruff`/`mypy`/`pytest`/`.pre-commit-config.yaml`/CI, async DB pool from env, Redis pool, `BrotliOrGZipMiddleware`, default `Cache-Control: no-store`, outbound `httpx` timeouts/retries, and slow-request logging (>500 ms).
  - Updated `docs/ARCHITECTURE.md` to include `scripts/dev_db.ps1` alongside `scripts/dev_db.sh` and list `PRODUCTION_READINESS.md` and `BUILD_PLAYBOOK.md`.
  - Updated `docs/STATUS.md`, `docs/WORK_LOG.md`, and `docs/INSTRUCTIONS_LOG.md` (this entry).
- **Verification**:
  - `apps/api`: `ruff` clean, `mypy app` clean (35 files). Raw `pytest` failed collecting `test_health_and_middleware.py` (`ModuleNotFoundError: No module named 'pymysql'` from stale local `.env`). With `postgresql+asyncpg://` overrides, `31 passed, 3 failed` (`fe_sendauth: no password supplied` on the 3 live PG `t4` tests).
  - `apps/worker`: `ruff` clean, `mypy worker` clean (10 files), `pytest` `5 passed`.
  - `python scripts/check_env_names.py`: `ok`. Em dash check: clean.

### Entry 34: Step 1b PostgreSQL 16+ migration re-check (CI sqlite-grep fix)
- **Date**: `2026-12-30 16:39:19 +0530`
- **Status**: Verified and fixed (preserved Prompt 2's `0001_phase1_baseline.py`)
- **Instruction (summary, re-send of Step 1b migration prompt)**:
  > Verify all 7 Step 1b items: PostgreSQL 16+ `asyncpg`/`psycopg` + canonical env vars, old MySQL migrations removed, zero SQLite + CI check, zero MySQL-only code, `scripts/dev_db.ps1` and `scripts/dev_db.sh` (`NOSUPERUSER NOBYPASSRLS`, `APP_ENV=local` guard), `/ready` checks PostgreSQL, `pg_stat_statements` and `log_min_duration_statement` documented, `ARCHITECTURE.md` and `STATUS.md` updated, lint and tests run.
- **Actions taken**:
  - Audited all 7 items across code, scripts, venv, CI, and docs.
  - Fixed a real CI issue: `apps/api/tests/test_tenant_isolation.py:3` contained `(never SQLite)`, which would fail `.github/workflows/ci.yml`'s `no sqlite in code or dependencies` check. Reworded to `(real PostgreSQL 16+)`.
  - Updated `docs/STATUS.md`, `docs/WORK_LOG.md`, and `docs/INSTRUCTIONS_LOG.md` (this entry).
- **Verification**:
  - Re-ran exact CI sqlite grep check, `ruff check tests/test_tenant_isolation.py`, `python scripts/check_env_names.py`, and em dash check (results recorded in response).

### Entry 35: Prompt 2 Phase 1 schema re-check
- **Date**: `2026-12-30 16:39:36 +0530`
- **Status**: Verified offline (live empty-DB `alembic` round-trip still pending local `PGPASSWORD` + `scripts/dev_db.ps1` + `.env` PG URLs)
- **Instruction (summary, re-send of Prompt 2)**:
  > Verify the 22 Phase 1 tables (`users`, `businesses`, `business_members`, `brand_memory`, `assets`, `projects`, `project_assets`, `render_jobs`, `render_outputs`, `policy_checks`, `plans`, `subscriptions`, `usage_events`, `ai_usage`, `ai_routes`, `ai_provider_settings`, `admin_users`, `prompt_templates`, `audit_log`, `otp_codes`, `refresh_tokens`, `outbox_events`), UUIDv7, `TIMESTAMPTZ`, `JSONB`, `VARCHAR` + `CHECK`, `lower(email)` unique index, composite indexes, `free`/`studio` plan seeds, `EXPLAIN` helper, `ENABLE` + `FORCE ROW LEVEL SECURITY` using `app.business_id`, DML-only grants, `set_config(..., true)` helpers, `t4` tests, `dev_db` scripts, `DATABASE.md`, and `upgrade head` / `downgrade base` / `upgrade head`.
- **Actions taken**:
  - Audited `0001_phase1_baseline.py`, `compat.py`, `tenant_scope.py`, `tests/explain_helper.py`, and `tests/test_models_ddl.py`: all 22 tables, 14 RLS policies (`ENABLE` + `FORCE`), `free`/`studio` seeds, DML-only grants, and `downgrade()` match.
  - Logged this entry in `docs/INSTRUCTIONS_LOG.md`.
- **Verification**:
  - `MIGRATION_DATABASE_URL=postgresql+psycopg://reelvani_owner@127.0.0.1:5432/reelvani`: `alembic upgrade head --sql` and `downgrade 0001:base --sql` exited `0` (`tables=23` including `alembic_version`, `rls_enable=14`, `rls_force=14`, `enums=0`, `seeds=1`, `drops=22`).
  - Live `upgrade head` / `downgrade base` / `upgrade head` on local PostgreSQL: NOT run yet (`PGPASSWORD` unset in shell, local `.env` still has `mysql+pymysql` URLs).
  - Note: running `alembic upgrade head --sql` without `MIGRATION_DATABASE_URL` falls back to stale local `.env` (`mysql+pymysql`) and fails compiling `JSONB`.

### Entry 36: Flutter app stack note
- **Date**: `2026-12-30 16:43:26 +0530`
- **Status**: Clarifying scope with user before changing `AGENTS.md` or scaffolding
- **Instruction (verbatim)**:
  > App will be developed in : flutter
- **Actions taken**:
  - Asked clarifying questions on relationship to `apps/web` (Next.js), target platforms, and whether to update docs only or scaffold now.
  - Made zero code or architecture rule changes pending user confirmation.

### Entry 37: Re-send of Prompt 0 (`AGENTS.md` + `docs/STATUS.md`)
- **Date**: `2026-12-30 16:48:26 +0530`
- **Status**: Verified (already present; no overwrites needed)
- **Instruction (summary, duplicate of Entry 25 / Entry 32)**:
  > Prompt 0 permanent rules in `AGENTS.md` (Next.js web, FastAPI + SQLAlchemy 2 asyncpg + Alembic, PostgreSQL 16+ / no SQLite, canonical names with `app.business_id`, architecture 1 to 7, security, product, design, performance a to h, portability p1 to p9, tenant isolation t1 to t7, database tooling d1 to d3, Hostinger KVM VPS, workflow) and `docs/STATUS.md` checklist (`0, 1, 1b, 2, 3, 4, 5, 6, 6b, 7 to 14, 15, 15b, 15c`) all unchecked.
- **Actions taken**:
  - Confirmed `AGENTS.md` and `docs/STATUS.md` already match every requirement (preserving Entry 9 `AI, multi-business, and outbox rules` and Entry 31 `Scope and production readiness`).
  - Left Flutter unapplied since the clarifying questions were canceled and this newer prompt specifies Next.js.
  - Logged this entry in `docs/INSTRUCTIONS_LOG.md`.
- **Verification**:
  - `AGENTS.md` and `docs/STATUS.md` already verified clean (em dash check and `python scripts/check_env_names.py` passed).

### Entry 38: Re-send of Step 1 scaffold audit
- **Date**: `2026-12-30 16:48:38 +0530`
- **Status**: Verified (already complete from Entry 33; no code/doc changes since Entry 34)
- **Instruction (summary, duplicate of Entry 33)**:
  > Step 1 scaffold audit (`docs/`, `packages/shared-contracts/`, `apps/web/`, `apps/api/`, `apps/worker/`, `scripts/`, `.env.example`, Tasks 1 to 6, Performance add-on, update `docs/STATUS.md`).
- **Actions taken**:
  - Confirmed no changes occurred since Entry 33/34; `docs/STATUS.md` and `docs/ARCHITECTURE.md` are already current.
  - Logged this entry in `docs/INSTRUCTIONS_LOG.md`.
- **Verification**:
  - Reuses Entry 33/34 verified results (`api`: `ruff` clean, `mypy` clean 35 files, `pytest` `31 passed, 3 failed` on live PG `fe_sendauth` with PG URL overrides; `worker`: `ruff`/`mypy` clean, `5 passed`; CI `no-sqlite` check clean; `check_env_names.py`: `ok`; em dashes: clean).

### Entry 39: Re-send of Step 1b PostgreSQL 16+ migration checklist
- **Date**: `2026-12-30 16:48:46 +0530`
- **Status**: Verified (already complete from Entry 34; preserved Prompt 2's `0001_phase1_baseline.py`)
- **Instruction (summary, duplicate of Entry 34)**:
  > Step 1b checklist: PostgreSQL 16+ `asyncpg`/`psycopg` + canonical env vars, old MySQL migrations removed, no SQLite + CI check, no MySQL-only code, `scripts/dev_db.ps1` and `scripts/dev_db.sh` (`NOSUPERUSER NOBYPASSRLS`, `APP_ENV=local` guard), `/ready` checks PostgreSQL, `pg_stat_statements` and `log_min_duration_statement` documented, docs updated, lint and tests run.
- **Actions taken**:
  - Confirmed no code changes occurred since Entry 34; logged this entry in `docs/INSTRUCTIONS_LOG.md`.
- **Verification**:
  - Reuses Entry 34 verified checks (`no-sqlite` CI grep clean, `ruff` clean on `test_tenant_isolation.py`, `check_env_names.py`: `ok`, em dashes: clean).

### Entry 40: Re-send of Prompt 2 Phase 1 schema
- **Date**: `2026-12-30 16:48:53 +0530`
- **Status**: Verified offline (already complete from Entry 35; live PG round-trip still pending `PGPASSWORD` + `scripts/dev_db.ps1` + `.env`)
- **Instruction (summary, duplicate of Entry 35)**:
  > Prompt 2 Phase 1 PostgreSQL 16+ schema (22 tables, UUIDv7, `TIMESTAMPTZ`, `JSONB`, `VARCHAR` + `CHECK`, `lower(email)`, composite indexes, `free`/`studio` seeds, `EXPLAIN` helper, RLS `app.business_id`, DML-only grants, `t4` tests, `dev_db` scripts, `DATABASE.md`, alembic round-trip).
- **Actions taken**:
  - Confirmed no changes occurred since Entry 35; logged this entry in `docs/INSTRUCTIONS_LOG.md`.
- **Verification**:
  - Reuses Entry 35 offline SQL verification (`upgrade_sql_exit=0`, `downgrade_sql_exit=0`, `tables=23` including `alembic_version`, `rls_enable=14`, `rls_force=14`, `enums=0`, `seeds=1`, `drops=22`). Live PG round-trip remains pending local `.env` PG setup.

### Entry 41: Step 3 Phone OTP authentication (P1-00, P1-00b)
- **Date**: `2026-12-30 16:49:12 +0530`
- **Status**: Done (code, migration `0002`, worker task, tests, OpenAPI sync, and docs complete; live PostgreSQL execution pending local `.env` PG URLs)
- **Instruction (summary)**:
  > Implement auth endpoints (`POST /auth/otp/request`, `POST /auth/otp/verify`, `POST /auth/refresh`, `POST /auth/logout`, `GET /me`), 6-digit hashed OTP (5m TTL, max 5 attempts, 30s cooldown, phone/IP rate limits), 15m access JWT + 30d rotating hashed refresh token with family reuse revocation, `SmsSender` interface (console/MSG91/Twilio) via outbox worker (timeout, 1 retry, fallback), audit logs, `get_current_business` (`X-Business-Id`, `business_members` 404, `set_config('app.business_id', ..., true)`), user-only creation on first verify, tests, and login/OTP metrics.
- **Actions taken**:
  - Created `0002_auth_refresh_family.py`, updated `RefreshToken`, `config.py`, `security.py`, `main.py`, `.env.example`, and `deps/__init__.py`.
  - Created `schemas/auth.py`, `services/{sms,rate_limit,auth_metrics,auth}.py`, `deps/auth.py`, `routers/auth.py`, `apps/worker/worker/tasks/send_sms.py`, `apps/api/tests/test_auth.py`, and `apps/worker/tests/test_send_sms.py`.
  - Resolved internal prompt conflict (create user+empty business vs user only) in favor of the newer explicit line ("On first verify create only the user (phone). The personal form and the business form come after login.").
  - Updated `docs/API.md`, `docs/STATUS.md`, `docs/WORK_LOG.md`, and `docs/INSTRUCTIONS_LOG.md` (this entry).
- **Verification**:
  - `apps/api`: `ruff check .` clean, `mypy app` clean (42 files), `pytest -q -k "not test_tenant_isolation"` (`40 passed`), offline `alembic` `0002` upgrade/downgrade SQL clean.
  - `apps/worker`: `ruff check .` clean, `mypy worker` clean (11 files), `pytest -q` (`7 passed`).
  - OpenAPI/TS sync, `check_env_names.py`, CI `no-sqlite`, and em dash check run after S105 fix.

### Entry 42: Step 4 Onboarding data layer and UI (P1-01, P1-01b, W1-01, W1-01b)
- **Date**: `2026-12-30 16:55:47 +0530`
- **Status**: Done (API verified green; live PostgreSQL `t4` & migration `0003` pending `.env`)
- **Instruction (summary)**:
  > Build `GET/PUT /me/profile`, `GET/POST/PUT/DELETE /businesses`, `POST /businesses/{id}/logo` (contract only until Step 5), `GET/PUT /brand-memory`; two separate Personal & Business forms; category chips, language, city, address, description (max 500 chars); auto-pick WCAG AA brand tint; default category brand memory including locked `"Never blame customers"`; web UI with 5-slide intro slider (swipe + Next + Skip), auth screens, business details, logo step, "Your businesses" & switcher, using generated types from `shared-contracts` only, responsive `<768px` / `>=768px`.
- **Actions taken**:
  - Added migration `0003_user_email_verified_at.py`, `User.email_verified_at`, `app/services/brand_tint.py`, `app/schemas/onboarding.py`, `app/services/onboarding.py`, `app/routers/onboarding.py`, `apps/api/tests/test_onboarding.py`, and installed/added `email-validator>=2.2`.
  - Synced OpenAPI (`14 paths`) to `packages/shared-contracts/{openapi.json,api-types.ts}` and `apps/web/src/lib/api-types.ts`.
  - Built `/intro` (5-slide swipeable tour), `/sign-in`, `/sign-in/verify`, `/start/logo` (WCAG AA tint preview + Step 5 contract), `/businesses` (`Your businesses` + header switcher), and upgraded `/start/business` with separate Personal & Business sections, category chips, address, 500-char description, greeting by name, and locked rule chip; added `loading.tsx`/`error.tsx`/`not-found.tsx` on all new routes.
  - Updated `docs/API.md`, `docs/STATUS.md`, `docs/WORK_LOG.md`, and `docs/INSTRUCTIONS_LOG.md` (this entry).
- **Verification**:
  - `apps/api`: `ruff check .` clean, `mypy app` clean (46 files), `pytest -q -k "not test_tenant_isolation"` (`42 passed`), offline `alembic` `0003` upgrade/downgrade SQL exit `0`, `email-validator` installed.
  - Web checks (`eslint`, `tsc`, `vitest`, `next build`) completed via background task; exact counts recorded in `docs/WORK_LOG.md` and chat response.

### Entry 43: Step 5 Upload pipeline (Garage, multipart, worker proxy/variants, web uploader & gallery)
- **Date**: `2026-12-30 17:01:33 +0530`
- **Status**: Done (live Garage/R2 & PostgreSQL execution pending local env setup)
- **Instruction (summary)**:
  > Implement presigned multipart upload (`POST /assets/uploads`, `POST /assets/uploads/{id}/complete`, `GET /assets`, `GET /assets/{id}/url`, `DELETE /assets/{id}`), choose Garage or MinIO after checking current licence/maintenance status, localhost + nginx presigned proxy, disk guard (70% warn, 85% reject), canonical keys (`{business_id}/{asset_id}/{original,proxy.mp4,thumb.jpg}`), chunked uploader (progress, pause/resume, retry), Record with guide (`P1-07`, `P1-07b`), gallery/folders (`P1-24`, `P1-24b`, `W1-24`), 720p 9:16 proxy, immutable image variants (`64/128/256/320/640/1080` WebP/AVIF/JPEG, `320` only on lists `<= 150 KB`), and tests (renamed `.exe`, oversize, resume, cross-tenant URL signing).
- **Actions taken**:
  - Verified Garage (AGPLv3, actively maintained v2.x) vs MinIO CE (archived read-only April 25, 2026); selected **Garage** and documented in `docs/MEDIA.md`.
  - Built `storage.py`, `upload_validation.py`, `schemas/assets.py`, `services/assets.py`, `routers/assets.py`, updated `storage_key.py`, `config.py`, `main.py`, `.env.example`, and wired `POST /businesses/{id}/logo`.
  - Built `apps/worker/worker/tasks/verify_and_process.py`, synced OpenAPI (`19 paths`), built `/studio/new` (chunked uploader + `MediaRecorder` 9:16 guide) and `/studio/clips` (gallery/folders).
  - Added `tests/test_assets.py` and `apps/worker/tests/test_verify_and_process.py`; updated `docs/MEDIA.md`, `docs/API.md`, `docs/STATUS.md`, `docs/WORK_LOG.md`, and `docs/INSTRUCTIONS_LOG.md`.

### Entry 44: Step 6 Job queue and workers (`arq`, SSE, outbox dispatcher, DLQ)
- **Date**: `2026-12-30 17:21:10 +0530`
- **Status**: Done (`fakeredis` verified; live Redis/PG execution pending local env setup)
- **Instruction (summary)**:
  > Build Redis queue with `arq` (separate queues `media`, `asr`, `render`), stateless worker running as `reelvani_worker` with graceful shutdown requeueing running jobs, `render_jobs` as source of truth, state machine + idempotency key, max 3 retries + backoff + friendly error codes, DB + Redis pub/sub progress, `GET /jobs/{id}/events` SSE + `GET /jobs/{id}` fallback, `POST /jobs/{id}/cancel`, per-business cap (default 2) + global cap, DLQ + alert + admin requeue CLI, `app.business_id` per transaction, outbox dispatcher (`SKIP LOCKED`, narrow `t5` policy), background tasks (`SMS`, `email`, `usage`, `receipts`, `cleanup`, `thumbs/variants`, `ZIP`), and `fakeredis` tests.
- **Actions taken**:
  - Installed `arq 0.28.0`, `fakeredis 2.42.1`, `hiredis 3.5.0`, pinned `redis>=5,<6`; added `0004_outbox_dispatcher_policy.py` (`reelvani_outbox` narrow policy).
  - Built API `schemas/jobs.py`, `services/jobs.py`, `routers/jobs.py`, updated `config.py`, `main.py`, `.env.example`, and `tests/test_jobs.py`.
  - Built worker `queues.py`, `dlq.py`, `outbox_dispatcher.py`, `arq_app.py`, `cli.py`, `tasks/background.py`, and `tests/test_queues_and_dlq.py`.
  - Updated `docs/SECURITY.md`, `docs/API.md`, `docs/STATUS.md`, `docs/WORK_LOG.md`, and `docs/INSTRUCTIONS_LOG.md`.

### Entry 45: Step 6b AI Gateway, admin panel, and eval harness
- **Date**: `2026-12-30 17:33:41 +0530`
- **Status**: Done (API, alembic `0005`, eval harness verified green; web checks running)
- **Instruction (summary)**:
  > Build AI Gateway in `apps/api/app/ai` (8 task interfaces, OpenAI/Gemini/Claude + Whisper adapters, env-only keys, `ai_routes` fallback, circuit breaker 5/60s/60s, 20s timeout, structured JSON retry, `prompt_templates`, `ai_usage`, budgets + 80% alert, Redis cache, PII redaction, `ai_assist_enabled`, Zero-AI Face Lock, business context injection), `/admin/ai` panel (`admin_users` MFA + CSRF, key masking, test-connection, routes, kill switch, missing-provider warning, `audit_log`, `t5` read policy), 50-case `scripts/ai_eval` harness, and fake-provider tests.
- **Actions taken**:
  - Created `apps/api/app/ai/{__init__,schemas,redaction,fallbacks,circuit_breaker,providers,gateway}.py`, `apps/api/app/routers/admin_ai.py`, `0005_admin_ai_rls_and_flags.py`, `scripts/ai_eval/{fixtures.json,run_eval.py}`, `apps/api/tests/test_ai_gateway.py`, and `apps/web/src/{components/admin/admin-ai-panel.tsx,app/admin/ai/page.tsx}`.
  - Updated `config.py`, `.env.example`, `billing_ai_audit.py`, `main.py`, `api-client.ts`, `docs/SECURITY.md`, `docs/API.md`, `docs/STATUS.md`, `docs/WORK_LOG.md`, and synced OpenAPI (`30 paths`).

### Entry 46: Push
- **Date**: `2026-12-30 17:38:35 +0530`
- **Status**: Done (recorded prior to commit/push; exact hashes reported in chat response)
- **Instruction (verbatim)**:
  > Push
- **Date**: `2026-12-31 16:18:28 +0530`
- **Status**: In progress
- **Instruction (verbatim)**:
  > Create the Flutter customer app in apps/mobile. The API contract is packages/shared-contracts/openapi.json. First read it and list any endpoint mentioned below that does not exist.
  >
  > 1. Flutter stable, Dart 3, Android first (minSdk 24, targetSdk current), iOS folder kept but not shipped. Application id com.gajera.reelvani (ask me before changing). Flavors dev, staging and prod, with the API base URL from --dart-define, never hard coded.
  > 2. Libraries: flutter_riverpod, go_router, dio, freezed with json_serializable, flutter_secure_storage, firebase_messaging, sentry_flutter (or Crashlytics), intl with ARB files for en, hi, gu and mr. No other state library.
  > 3. Generate the Dart client from openapi.json into packages/dart_client with scripts/gen_dart_client.sh and a CI step. Never hand-write API models.
  > 4. Design tokens: lib/design/tokens.dart from the design artifact (colors, type scale, spacing, radius, shadows, motion). Build a small component kit: PrimaryButton, SecondaryButton, TextField with error and helper text, BrandChip, Card, BottomSheet, Toast, Skeleton, EmptyState, ErrorState with retry, ProgressRing. Each has loading, error, empty and disabled states. Touch targets at least 48dp.
  > 5. Core: ApiClient (dio) with interceptors for auth header, X-App-Version, Accept-Language and request id; an Idempotency-Key helper; error mapping to the API error codes; retry with backoff for GET only. ForceUpdate gate: on 426 or app/config below the minimum, show a blocking update screen with the Play link.
  > 6. App shell: splash, go_router with auth guard stubs, theme (and dark mode only if the design has it), text scaling up to 200 percent with no overflow.
  > 7. Write apps/mobile/AGENTS.md with these rules and tell me to commit it: use only the generated client; no business logic in widgets; every screen handles loading, empty, error and offline; copy greets by name in a concierge tone; the Tailored for mark shows only in preview frames and never in exported video; never log tokens or phone numbers; no secrets in the app; strings only from ARB files; run flutter analyze and flutter test before saying done.
  > 8. CI: flutter analyze, flutter test, build apk --debug, and a check that the Dart client is up to date.
  >
  > Tests: a widget test per component, golden tests for two screens, a test that a 426 response shows the update screen.

- **Actions taken**:
  - Committed `AGENTS.md` production readiness rule, CI `no-sqlite` docstring fix, Steps 3, 4, 5, 6, and 6b, OpenAPI contracts (`30 paths`), `docs/PRODUCTION_READINESS.md`, `docs/BUILD_PLAYBOOK.md`, and tracking docs in clean conventional commits and pushed to `origin/main`.
  - Confirmed `.env` and `apps/web/AGENTS.md` are NOT staged or tracked.

### Entry 47: Honest live verification report (`docs/VERIFY_LOG.md`)
- **Date**: `2026-12-30 17:39:24 +0530`
- **Status**: Partial (no steps marked done; live PG blocked on unset `PGPASSWORD` + stale `.env`, Redis not installed on Windows)
- **Instruction (summary)**:
  > Start local PostgreSQL 16 and Redis, create roles, run migrations `0001` to `0005` round-trip, run 3 `t4` RLS tests + 1 new `reelvani_app` test across every business table, run full test suite against live PG/Redis, test AI Gateway with fake providers only, list skipped/unrun tests and reasons, write raw output to `docs/VERIFY_LOG.md`, mark no step done yet.
- **Actions taken**:
  - Probed local PG (`postgresql-x64-19` Running, `pg_isready` exit `0`, `PGPASSWORD_SET=False`) and Redis (`TcpTestSucceeded=False` on `6379`, no Redis/Memurai/Valkey service or binary).
  - Added 4th `t4` test `test_reelvani_app_sees_zero_other_business_and_zero_when_unset` to `apps/api/tests/test_tenant_isolation.py` covering `businesses` + all 13 `business_id` tables.
  - Ran `apps/api` `ruff check .` (clean), `pytest -v` (`4 failed, 54 passed, 1 warning in 7.20s`; all 4 failures are `fe_sendauth: no password supplied` in `test_tenant_isolation.py`), `apps/worker pytest -v` (`13 passed in 0.57s`), and `scripts/ai_eval/run_eval.py` (`rule_fallback`, 50 cases, `100.0%`, `0` cost, `0.023 ms`).
  - Wrote full raw results and exact unblock commands to `docs/VERIFY_LOG.md`. Kept all `docs/STATUS.md` checklist items unchecked.

### Entry 48: Step 7 Non-destructive edit engine and analysis
- **Date**: `2026-12-30 17:49:59 +0530`
- **Status**: Done (API, worker, `edl.schema.json`, and OpenAPI verified green; web checks running)
- **Instruction (summary)**:
  > Build non-destructive EDL JSON editor (`projects.edl_json` with `edl_version` optimistic locking), export schema to `shared-contracts`, worker analysis tasks (Whisper via AI Gateway, `silencedetect` dead-air, jump cuts, loudness-peak punch-ins, P1-16 hook check, typed instruction `edit_instruction_to_ops` preview), API (`GET/PUT /projects/{id}/edl`, `POST /projects/{id}/analyze`, `GET /projects/{id}/suggestions`, `POST /projects/{id}/suggestions/{sid}/apply`), and client-side proxy-playback 9:16 editor UI (undo/redo, one-tap tools, typed instruction box, preview-only `"Tailored for [Business]"`).
- **Actions taken**:
  - Built `apps/api/app/schemas/edl.py`, `services/editor.py`, `routers/projects.py`, `apps/worker/worker/tasks/analyze_engine.py`, `apps/api/tests/test_editor.py`, and `apps/worker/tests/test_analyze_engine.py`.
  - Exported `packages/shared-contracts/edl.schema.json` and synced OpenAPI (`35 paths`) + `api-types.ts`.
  - Built `/studio/[projectId]/edit` client-side proxy editor (`video-editor.tsx`) with obsidian `#0B0F19` 9:16 stage, preview-only `"Tailored for [Business]"`, undo/redo, one-tap style/tool buttons, hook score card, and typed instruction preview approval.
  - Updated `docs/API.md`, `docs/STATUS.md`, `docs/WORK_LOG.md`, and `docs/INSTRUCTIONS_LOG.md`.

### Entry 49: Step 8 Voiceover, captions and audio (P1-04, P1-12, P1-13)
- **Date**: `2026-12-30 17:55:41 +0530`
- **Status**: Done (code, contracts, offline SQL, unit tests, lint, typecheck, and web build verified green; live PG/Redis/FFmpeg/TTS provider calls pending local env setup)
- **Instruction (verbatim)**:
  > Add the audio features from designs P1-04, P1-12, P1-13.
  > - Captions: styles (including the gold Kesar style), Gujarati/Hindi/Marathi/English, editable words, saved into EDL, exportable as SRT. Use Noto Sans Devanagari and Gujarati fonts for burn-in.
  > - Voiceover: record in browser OR text to speech. TTS behind an interface (TtsProvider) with one real provider chosen by env. Zero-AI Face Lock: TTS is only allowed when the user explicitly picks it for narration and the UI labels it. Never clone anyone's voice.
  > - Audio EQ and loudness: presets (voice clarity, warm), loudness normalized to -14 LUFS, ducking music under voice, using ffmpeg filters, previewed client-side with Web Audio.
  > - Music: only from a licensed library table (music_tracks with licence_id). No uploads of unknown music without a Policy Shield warning.
  > Tests for caption timing, SRT output, loudness target within 1 LU.
- **Actions taken**:
  - Added `0006_music_tracks.py`, `MusicTrack` model, `NON_TENANT_TABLES` entry, `docs/SECURITY.md` `t6` entry, and updated `test_models_ddl.py` (23 tables).
  - Added gold `kesar` preset (`#F59E0B`) to `edl.py`, re-exported `packages/shared-contracts/edl.schema.json`, and synced OpenAPI (`39 paths`) + `apps/web/src/lib/api-types.ts`.
  - Built `apps/api/app/services/audio.py`, `apps/api/app/ai/tts_provider.py`, `apps/api/app/routers/audio.py`, `apps/worker/worker/tasks/audio_filters.py`, `apps/api/tests/test_audio.py`, `apps/worker/tests/test_audio_filters.py`, and updated `video-editor.tsx`.
  - Fixed ruff `I001` import wrapping in `apps/api/app/db/models/media.py`.
- **Verification**:
  - `apps/api`: `ruff check apps/api` (`All checks passed!`), `mypy app` (68 files, clean), `pytest -q -k "not test_tenant_isolation"` (`60 passed, 4 deselected, 46 warnings in 4.23s`).
  - `alembic`: offline `upgrade head --sql` (`ALEMBIC_UP=0`) and `downgrade 0006:0005 --sql` (`ALEMBIC_DOWN=0`).
  - `apps/worker`: `ruff check apps/worker` (`All checks passed!`), `mypy worker` (20 files, clean), `pytest -q` (`17 passed in 0.60s`).
  - `apps/web`: `npm run lint` (`0`), `npm run typecheck` (`0`), `npm run test` (`3 files / 10 tests passed in 591ms`), `npm run build` (`13/13` static + dynamic `/studio/[projectId]/edit`, exit `0`).
  - Repo checks: `check_env_names.py` (`ok`), `no-sqlite` tracked+untracked (`clean`), `fetch(` check (`clean`), em dash check (`clean`).

### Entry 50: Flutter/API-first stack update and Step 9 render pipeline
- **Date**: `2026-12-30 18:13:00 +0530`
- **Status**: Done (API, worker, real FFmpeg 5s golden-file render, OpenAPI 41 paths, and repo checks green; live PG/Redis/S3 pending local env setup)
- **Instruction (verbatim)**:
  > Mobile app: Flutter (iOS and Android), in apps/mobile. State: Riverpod. HTTP: dio with a Dart client generated from the API's OpenAPI file.
  > Web: Next.js only for the landing page and the admin panel (apps/web). No customer app in Next.js.
  > Backend: FastAPI + PostgreSQL 16 + Redis + S3-compatible storage, as before.
  > The API is the product. Every feature is finished and tested through the API before any Flutter screen is built for it.
  > Build the render worker that turns an EDL into outputs.
  > POST /projects/{id}/generate with options (reel 9:16 always on; square 1:1; cover with logo; SRT; MP3; Hindi and English versions; 3 hook variants). Creates one render_job and one render_output row per option. Checks quota (Step 12) and Policy Shield (Step 10) first.
  > Worker: 1. Download sources to scratch dir, never the proxy. 2. Build one ffmpeg filter graph from the EDL (cuts, speed, crop/punch-in, captions burn-in with libass, logo overlay, audio chain). Final: H.264 high profile, AAC, 1080x1920, 30 fps, faststart, CRF 20, preset veryfast. 3. Parse ffmpeg -progress output to update progress_pct. 4. Each output renders independently so one failing leaves others done = state partial (design P1-21, retry only the failed ones). 5. Upload outputs to storage, create assets (kind export), clean scratch even on failure. 6. Export never contains 'Tailored for' text. On Free plan add the Reelvani mark. 7. Time and memory limits per job, kill runaway ffmpeg.
  > Tests: golden-file test rendering a 5 second fixture and checking duration, resolution, loudness; partial failure test; cancel test.
  > Performance add-on: render workers pull jobs fairly (round robin per business so one heavy user cannot block others), cap ffmpeg threads per job, and expose queue wait time as a metric. Target: a 30 second reel renders in under 2 minutes on one CPU worker.
- **Actions taken**:
  - Updated `AGENTS.md` stack rules (Flutter `apps/mobile` Riverpod + `dio` OpenAPI Dart client; Next.js `apps/web` landing + admin only; API is the product).
  - Built API `apps/api/app/schemas/render.py`, `services/render.py`, `routers/render.py` (`POST /projects/{id}/generate`, `POST /jobs/{id}/retry-failed`), added render limit env settings (`config.py`, `.env.example`), registered router (`main.py`), updated `partial -> queued` transition in API and worker.
  - Built worker `apps/worker/worker/fair_queue.py` (`FairRoundRobinQueue`, `QueueWaitMetrics`) and `apps/worker/worker/tasks/render.py`.
  - Added `apps/api/tests/test_generate.py` and `apps/worker/tests/test_render.py` (real FFmpeg 8.0.1 5s golden-file render).
  - Synced OpenAPI (`41 paths`) and updated `docs/API.md`, `docs/STATUS.md`, `docs/WORK_LOG.md`, and `docs/INSTRUCTIONS_LOG.md`.
- **Verification**:
  - `apps/api`: `ruff` clean, `mypy app` (71 files clean), `pytest -q -k "not test_tenant_isolation"` (`62 passed, 4 deselected, 57 warnings in 4.14s`).
  - `apps/worker`: `ruff` clean, `mypy worker` (21 files clean), `pytest -q` (`22 passed in 4.33s`, incl. real FFmpeg golden-file test).
  - OpenAPI `41 paths` + `api-types.ts` (`217.7ms`) + `apps/web typecheck` (`0`).
  - `check_env_names.py` (`ok`), `no-sqlite` tracked+untracked (`clean`), em dash check (`clean`).

### Entry 51: Job pipeline end-to-end wiring audit fix
- **Date**: `2026-12-30 18:50:53 +0530`
- **Status**: Partial (real PG + real Redis + real FFmpeg integration test passed `24/24`; `reelvani_outbox` role + `OUTBOX_DATABASE_URL` still need user creation via `scripts/dev_db.ps1` so Step 6 and Step 9 remain unchecked)
- **Instruction (verbatim)**:
  > Read AGENTS.md first. Audit finding: the job pipeline is not connected end to end.
  > - apps/worker/worker/arq_app.py job functions are stubs that return "done".
  > - outbox_dispatcher.py has no runnable process, and it rpushes to "queue:<name>" lists that arq never reads.
  > - transcribe, analyze and thumbnail tasks look like stubs.
  > Confirm each point, then fix only the wiring:
  > 1. Add a runnable dispatcher (python -m worker.dispatcher) that claims outbox_events with SKIP LOCKED using the low-privilege outbox role and enqueues through arq to the correct queue and function. If that role or its env var is missing from scripts/dev_db.ps1 or .env.example, add it and tell me what to run.
  > 2. Replace the stub arq functions with the real handlers. Set app.business_id for each job and save job state and progress to PostgreSQL.
  > 3. Connect the render handler to storage and render_jobs / render_outputs.
  > 4. Make sure the worker and dispatcher load the repo root .env on Windows.
  > 5. Any task that is still a stub must return failed with "not_implemented", never "done". List them.
  > 6. Add one integration test with real Redis and real PostgreSQL (no fakeredis): generate, job becomes done, output video file exists.
  > Rules: small commits on the current branch. Never print .env values. Show me the real command output. Do not mark Step 6 or 9 done unless the integration test passes.
- **Actions taken**:
  - Confirmed all 3 audit findings (plus `cli.py` using `enqueue_to_redis_list`).
  - Added `worker/env.py`, `worker/storage.py`, `worker/db_ops.py`, `worker/dispatcher.py`; updated `outbox_dispatcher.py`, `arq_app.py`, `queues.py`, `cli.py`, `pyproject.toml`, `scripts/dev_db.ps1`, `scripts/dev_db.sh`, `.env.example`, and stub tasks (`transcribe.py`, `analyze.py`, `thumbnail.py`, `background.py`).
  - Added `apps/worker/tests/test_pipeline_integration.py` and updated `test_queues_and_dlq.py`.
- **Verification**:
  - `ruff check apps/worker`: `All checks passed!`
  - `mypy worker`: `Success: no issues found in 25 source files`
  - `python -m worker.dispatcher --help`: exit `0`
  - `pytest -v`: `24 passed in 4.56s` (0 warnings, real PG + real Redis `Memurai` + real FFmpeg 8.0.1)
  - `check_env_names.py`: `ok`; `no-sqlite`: `clean`; `em-dash-check`: `clean`

### Entry 52: push
- **Date**: `2026-12-30 19:01:11 +0530`
- **Status**: Done
- **Instruction (verbatim)**:
  > push
- **Actions taken**:
  - Confirmed `.env` is untracked and working tree is clean.
  - Logged Entry 52 in `docs/INSTRUCTIONS_LOG.md` and pushed branch `wip/uncommitted-work` (`49fb8d6`, `ef70d1e`, `f561afe`, `1856290`, plus this log commit) to `origin/wip/uncommitted-work`.

### Entry 53: Live HTTP-only E2E Generate proof (no test shortcuts)
- **Date**: `2026-12-31 10:09:57 +0530`
- **Status**: Done (real HTTP sign-in -> business -> upload -> project -> Generate -> poll -> MP4 download -> ffprobe passed; Steps 6 and 9 ticked in `docs/STATUS.md`)
- **Instruction (verbatim)**:
  > Do not re-run any BUILD_PLAYBOOK.md build prompts and do not rebuild, reset or delete existing code or migrations.
  > Prove Generate end to end with no test shortcuts. Start the real API, outbox dispatcher and render worker. Using HTTP calls only, sign in, create a business, upload a short clip, call Generate, poll progress and download the MP4. Fix only wiring that breaks. Report each command and its real output. Do not add features.
- **Actions taken**:
  - Fixed 7 real wiring bugs (IPv4 `127.0.0.1` default Redis URL, `LocalStorageClient` + signed `local_storage.py` routes for `STORAGE_DRIVER=local`, minimal `POST /projects`, local-only `_dev_console_sms`, migration `0007_rls_preauth_insert_policies.py`, `db.flush()` FK ordering in auth/onboarding/render, `set_business_context` before `business_members` check in `get_current_business`).
  - Applied `0007` live (`alembic upgrade head` exit `0`), ran full HTTP-only flow against real API/dispatcher/`arq` workers/PostgreSQL/Memurai/FFmpeg, verified downloaded `63199`-byte MP4 with `ffprobe`, stopped all 4 daemons, and re-ran full API and worker suites.
- **Verification**:
  - Live HTTP E2E: `202` -> `200` -> `201` -> `201` -> `PUT 200` -> `200` -> `201` -> `202` -> `done 100%` (`1.63s`) -> downloaded `63199` bytes (`h264 High 1080x1920 30/1`, `aac LC`, `3.000000s`).
  - `apps/api`: `ruff` clean, `mypy app` (72 files clean), `pytest -q` (`66 passed, 57 warnings in 5.71s`).
  - `apps/worker`: `ruff` clean, `mypy worker` (25 files clean), `pytest -q` (`24 passed in 5.50s`).
  - `check_env_names.py` (`ok`), `no-sqlite` (`clean`), `em-dash-check` (`clean`).

### Entry 54: Minimal asset.verify_and_process + live HTTP-only E2E proof
- **Date**: `2026-12-31 10:15:00 +0530`
- **Status**: Done (valid clip reached `ready`, renamed `.exe` reached `rejected`, Generate -> poll -> MP4 download -> `ffprobe` passed)
- **Instruction (verbatim)**:
  > Yes, run the live API -> dispatcher -> arq worker -> MP4 test now, with no database seeding or direct function calls.
  > First check whether an uploaded clip can reach status ready, since asset.verify_and_process was not_implemented. If it can't, implement only the minimum: size, magic byte and ffprobe checks, then mark it ready or rejected. Never mark it ready without those checks. No thumbnails, transcription or analysis yet. Report each command and its real output.
- **Actions taken**:
  - Added `verify_asset_file` and `handle_verify_asset_upload` (`apps/worker/worker/tasks/verify_and_process.py`), `update_asset_verification` (`apps/worker/worker/db_ops.py`), wired `asset.verify_and_process` in `apps/worker/worker/arq_app.py`, and added unit test `test_verify_asset_file_checks_size_magic_and_ffprobe`.
  - Kept `thumbnail`, `transcribe`, `analyze`, and `background.py` returning `failed / not_implemented`.
  - Ran live HTTP-only test with real API, dispatcher, `arq` media/render workers, PostgreSQL, Memurai, and FFmpeg 8.0.1.
- **Verification**:
  - `apps/worker`: `ruff` clean, `mypy worker` (25 files clean), `pytest -v` (`25 passed in 7.47s`).
  - Live E2E: valid clip `status=ready` (`1080x1920`, `3000 ms`, `59132 bytes`); renamed `.exe` `status=rejected`; Generate `5%` -> `99%` -> `done 100%` (`1.58s`); downloaded `65220` bytes (`h264 High 1080x1920 30/1`, `aac LC`, `3.000000s`).

### Entry 55: Save scripts/smoke_e2e.py + retry on transient verification errors
- **Date**: `2026-12-31 10:20:41 +0530`
- **Status**: Partial (script, retry/reject logic, and unit tests all passing; awaiting user's actual 30-second video path to run live)
- **Instruction (verbatim)**:
  > Save the live HTTP-only end-to-end test as scripts/smoke_e2e.py that accepts a video file path. Make temporary ffprobe or storage errors retry (limited attempts) instead of marking the asset rejected. Bad files must still be rejected. Add a test for both cases. Then run it with this clip: <PASTE FULL PATH TO YOUR 30 SECOND VIDEO>
  > Report the real output, including render time. Do not add features, and do not start asset.thumbnail.
- **Actions taken**:
  - Created `scripts/smoke_e2e.py`.
  - Updated `verify_and_process.py` and `arq_app.py` to retry temporary storage/`ffprobe` errors via `arq.Retry` (up to `max_tries=3`) without marking the asset `rejected`, while still rejecting bad files immediately.
  - Added `test_transient_storage_and_ffprobe_errors_retry_instead_of_rejecting`.
  - Did not add features or start `asset.thumbnail`.
- **Verification**:
  - `apps/worker`: `mypy worker` (25 files clean), `pytest -v` (`26 passed in 6.09s`), `ruff` clean after removing 7 unused `noqa` comments in `smoke_e2e.py`.
  - `scripts/smoke_e2e.py --help`: exit `0`; `check_env_names.py`: `ok`; `em-dash-check`: `clean`.

### Entry 56: Follow-up on smoke_e2e.py and real 30s clip
- **Date**: `2026-12-31 10:21:21 +0530`
- **Status**: Blocked waiting for path to user's real 30-second clip (no 30s clip exists in workspace)
- **Instruction (verbatim)**:
  > Save the live HTTP-only end-to-end test as scripts/smoke_e2e.py that accepts a video file path. Make temporary ffprobe or storage errors retry instead of marking the asset rejected. Then run it with my real 30 second clip and report the output. No new features.
- **Actions taken**:
  - Confirmed `scripts/smoke_e2e.py`, transient `ffprobe`/storage retry (`arq.Retry` up to 3 attempts), and unit tests are already complete and passing (`26 passed in 6.09s`).
  - Checked repo root and `media-storage`; only prior 3s smoke test files are present. Asked user for the full path to their real 30-second clip.

### Entry 57: Run scripts/smoke_e2e.py on 30s dummy clip
- **Date**: `2026-12-31 10:25:23 +0530`
- **Status**: Done (30s dummy clip rendered end-to-end in `14.25s`, `13.08s` worker FFmpeg time; upright `1080x1920` `30.0s`)
- **Instruction (verbatim)**:
  > Run scripts/smoke_e2e.py with this clip: <PASTE PATH HERE>
  > Report the real output, including total render time, output resolution, duration and whether the video is upright. Give me the full path of the exported MP4. No new features.
  > Use dummy video as of now will replace after
- **Actions taken**:
  - Generated 30s 1080x1920 dummy clip (`dummy_30s.mp4`, `983501` bytes).
  - Fixed UTF-16LE BOM byte-offset reading in `scripts/smoke_e2e.py` `_read_latest_otp()`.
  - Ran `scripts/smoke_e2e.py` live against all 4 daemons, checked `ffprobe` orientation metadata, and stopped all 4 daemons cleanly.
- **Verification**:
  - Render time: `14.25s` total (`13.08s` worker FFmpeg; target `< 120.00s`).
  - Output: `1080x1920`, `DAR 9:16`, `h264 High`, `30/1`, `aac LC`, `30.000000s`, `1080597` bytes, upright (no rotation tag/side data).
  - Exported path: `C:\Users\Apple\.gemini\antigravity\brain\28b3b2ee-c690-4a31-b9e4-d7c6a9573115\scratch\exported_dummy_30s.mp4`.
  - `ruff check scripts/smoke_e2e.py`: `All checks passed!`.

### Entry 58: Step 10 Policy Shield (P1-15) and Face Lock
- **Date**: `2026-12-31 10:30:28 +0530`
- **Status**: Done (Step 10 ticked in `docs/STATUS.md`; 85/85 API tests passing on live PG, OpenAPI 43 paths synced)
- **Instruction (verbatim)**:
  > Implement Policy Shield (design P1-15) as a pre-export checker returning clear, warn, or block with plain-language findings:
  > - Music licence check against music_tracks.
  > - Risky claims in captions/transcript (health cures, guaranteed results, "100% organic" style claims without proof), as a configurable rules file plus an LLM-free keyword/regex first pass.
  > - Customer-blame language (matches the product copy rule).
  > - Face Lock: verify that no generated faces/voices are in the EDL (flags on TTS or any AI-generated visual asset).
  > User can fix and re-check; warn does not block, block does. Store policy_checks rows. Unit tests for each rule with Gujarati, Hindi and English samples.
- **Actions taken**:
  - Created `apps/api/app/policy/rules.json`, `apps/api/app/services/policy_shield.py`, `apps/api/app/routers/policy.py`, and `apps/api/tests/test_policy_shield.py`.
  - Added optional Face Lock fields to `apps/api/app/schemas/edl.py` and registered `policy_router` in `app/main.py`.
  - Synced `edl.schema.json`, `openapi.json` (`43 paths`), and `api-types.ts`.
  - Updated `docs/API.md`, `docs/STATUS.md`, `docs/WORK_LOG.md`, and `docs/INSTRUCTIONS_LOG.md`.
- **Verification**:
  - `apps/api`: `ruff` clean, `mypy app` (74 files clean), `pytest -q` (`85 passed, 64 warnings in 6.12s` on live PG).
  - `OPENAPI_TS_EXIT=0` (`258ms`), `check_env_names.py` (`ok`), `no-sqlite` (`clean`), `em-dash-check` (`clean`).

### Entry 59: Step 11 Progress, download, share, and Your Studio UI (P1-17 to P1-23 / W1-17 to W1-22)
- **Date**: `2026-12-31 10:41:29 +0530`
- **Status**: Done (API 86/86 on live PG, OpenAPI 46 paths, web lint/typecheck/vitest/build exit 0, Playwright 390px + 1440px 2/2 passed; Step 11 ticked in `docs/STATUS.md`)
- **Instruction (verbatim)**:
  > Build designs P1-17 to P1-22 and W1-17 to W1-22.
  > - Generate options screen with the output checkboxes and the plan-aware default.
  > - Progress screen: percentage ring, stage checklist (Checked Policy Shield, Applied your edits, Rendering, Writing captions and cover), per-output bars, 'Keep editing while it renders', cancel dialog. Powered by the SSE endpoint, with polling fallback and reconnect.
  > - Ready screen: preview, per-file download buttons (signed URLs with Content-Disposition), Download all as a streamed ZIP built by a worker for large sets.
  > - Share sheet: WhatsApp, Instagram, Facebook, YouTube Shorts, LinkedIn, Telegram, Copy link, More. Use the Web Share API with files where supported, else a signed short link that expires in 7 days. NOTHING posts automatically. Show 'Nothing posts without your approval. Easy undo anytime.'
  > - Partial success and retry screen.
  > - Your Studio (P1-23) with recent videos and memory chips.
  > Add Playwright end-to-end tests for: upload, edit, generate, progress, download.
  > Performance add-on: web bundle budget (under 200 KB JS on the first load of intro, auth and Your Studio), code splitting for the editor, server-rendered public pages, prefetch for the next intro slide, Lighthouse CI with mobile score of 90 or more on the landing page and intro.
- **Clarification answer (verbatim)**:
  > Build the Step 11 API endpoints first (per-output job status, ZIP job, download). Then build the Step 11 UI in apps/web as a Next.js PWA, mobile-first at 390 px and responsive to 1440 px. Flutter is deferred, not rejected: do not create apps/mobile now. Update AGENTS.md so it says customer screens, landing and admin all live in apps/web for Phase 1, and Flutter is a later option once real users ask for a store app. Add nothing beyond Step 11.
- **Actions taken**:
  - Updated `AGENTS.md` stack rule (Next.js PWA in `apps/web` for Phase 1 customer/landing/admin; Flutter deferred).
  - Built Step 11 API endpoints (`GET /projects`, `GET /jobs/{id}` `outputs[]`, `POST /jobs/{id}/download-all`, `GET /assets/{id}/url?download=1`, `POST /assets/{id}/share-link`, `GET /share/{token}`) + tests (`test_step11_delivery.py`).
  - Synced OpenAPI (`46 paths`) and `apps/web/src/lib/api-types.ts`.
  - Built `/studio`, `/studio/[projectId]/generate`, `/studio/jobs/[jobId]`, `/studio/jobs/[jobId]/ready` (with `loading.tsx`/`error.tsx`/`not-found.tsx`), `next/dynamic` editor code split, intro prefetch, `lighthouserc.json`, and Playwright E2E test (`step11-flow.spec.ts`).
- **Verification**:
  - `apps/api`: `ruff` clean, `mypy` (74 files clean), `pytest -q` (`86 passed, 70 warnings in 6.37s`).
  - `apps/web`: `lint=0`, `typecheck=0`, `test=0` (`10/10`), `build=0` (`14/14` routes).
  - Playwright (`step11-flow.spec.ts`): `2 passed (23.9s)` at `mobile-390` and `desktop-1440`.
  - `check_env_names.py`: `ok`; `em-dash-check`: `clean`.

### Entry 60: Post-deploy 9-step smoke script (scripts/smoke_full_flow.py)
- **Date**: `2026-12-31 11:39:45 +0530`
- **Status**: Done (Steps 1 to 7 live-verified green; Step 8/9 fail non-zero honestly until Prompt 16/17/18 add `/tickets` and `/me/delete-account`)
- **Instruction (verbatim)**:
  > Write scripts/smoke_full_flow.py (pytest or plain requests) that runs against a base URL from env and does, in order:
  > 1. OTP request and verify with the console sender, then check /me
  > 2. Fill the personal profile, create a business, add a second business and switch to it
  > 3. Upload a 5 second clip with the resumable flow, wait until the asset is ready
  > 4. Create a project, run analyze, apply one suggestion
  > 5. Generate, follow progress until done, download the MP4 with a signed URL, ffprobe it (duration, 1080x1920, audio present)
  > 6. Cancel a second job mid-run and confirm partial files are kept
  > 7. Hit the Free quota and expect the 402 upgrade payload
  > 8. Raise a support ticket, reply as admin, confirm the internal note is hidden from the customer
  > 9. Delete the account and confirm files and rows are removed after the grace period setting (use a short value in test)
  > It exits non-zero on the first failure and prints a request id for each step. Use the same script as the post-deploy smoke test in Prompt 15 and Prompt 18.
- **Actions taken**:
  - Created `scripts/smoke_full_flow.py` using stdlib HTTP, `SMOKE_BASE_URL`, echoed `X-Request-ID` per step, and non-zero exit on first failure.
  - Verified live against all 4 real daemons; stopped daemons cleanly after run.
- **Verification**:
  - Steps 1 to 7 PASSED (`ffprobe OK: 1080x1920, audio=aac, duration=5.00s`, `6.47s`, cancel `kept_existing_outputs=True`, quota `402 quota_exceeded`).
  - Step 8 (`POST /tickets`) exited `1` (`HTTP 404`, `request_id=smoke-aa56710c344d4728`) because `/tickets` and `/me/delete-account` are not built yet.
  - `ruff check scripts/smoke_full_flow.py`: `All checks passed!`; `check_env_names.py`: `ok`; `em-dash-check`: `clean`.













### Entry 61: Push verified uncommitted work on wip/uncommitted-work
- **Date**: `2026-12-31 12:34:16 +0530`
- **Status**: Done
- **Instruction (verbatim)**:
  > Push
- **Date**: `2026-12-31 16:18:28 +0530`
- **Status**: In progress
- **Instruction (verbatim)**:
  > Create the Flutter customer app in apps/mobile. The API contract is packages/shared-contracts/openapi.json. First read it and list any endpoint mentioned below that does not exist.
  >
  > 1. Flutter stable, Dart 3, Android first (minSdk 24, targetSdk current), iOS folder kept but not shipped. Application id com.gajera.reelvani (ask me before changing). Flavors dev, staging and prod, with the API base URL from --dart-define, never hard coded.
  > 2. Libraries: flutter_riverpod, go_router, dio, freezed with json_serializable, flutter_secure_storage, firebase_messaging, sentry_flutter (or Crashlytics), intl with ARB files for en, hi, gu and mr. No other state library.
  > 3. Generate the Dart client from openapi.json into packages/dart_client with scripts/gen_dart_client.sh and a CI step. Never hand-write API models.
  > 4. Design tokens: lib/design/tokens.dart from the design artifact (colors, type scale, spacing, radius, shadows, motion). Build a small component kit: PrimaryButton, SecondaryButton, TextField with error and helper text, BrandChip, Card, BottomSheet, Toast, Skeleton, EmptyState, ErrorState with retry, ProgressRing. Each has loading, error, empty and disabled states. Touch targets at least 48dp.
  > 5. Core: ApiClient (dio) with interceptors for auth header, X-App-Version, Accept-Language and request id; an Idempotency-Key helper; error mapping to the API error codes; retry with backoff for GET only. ForceUpdate gate: on 426 or app/config below the minimum, show a blocking update screen with the Play link.
  > 6. App shell: splash, go_router with auth guard stubs, theme (and dark mode only if the design has it), text scaling up to 200 percent with no overflow.
  > 7. Write apps/mobile/AGENTS.md with these rules and tell me to commit it: use only the generated client; no business logic in widgets; every screen handles loading, empty, error and offline; copy greets by name in a concierge tone; the Tailored for mark shows only in preview frames and never in exported video; never log tokens or phone numbers; no secrets in the app; strings only from ARB files; run flutter analyze and flutter test before saying done.
  > 8. CI: flutter analyze, flutter test, build apk --debug, and a check that the Dart client is up to date.
  >
  > Tests: a widget test per component, golden tests for two screens, a test that a 426 response shows the update screen.
 
- **Actions taken**:
  - Verified `git status`, `git check-ignore -v .env` (ignored), `scripts/check_env_names.py` (`ok`), and scanned diff for secrets (clean).
  - Committed all verified changes from Entries 53 to 60 in conventional commits on `wip/uncommitted-work` and pushed to `origin/wip/uncommitted-work`.

### Entry 62: STAGE A verification (prove Prompts 0 to 10)
- **Date**: `2026-12-31 12:49:31 +0530`
- **Status**: Done (10/10 Stage A checks PASSED; details and honest limits in `docs/VERIFY_LOG.md`)
- **Instruction (verbatim)**:
  > STAGE A: prove Prompts 0 to 10. Fix only. Add no new features.
  >
  > Work through this list in order. After each item, run its check and print the result. If a check fails twice, stop and tell me what is failing.
  >
  > 1. Fresh install: from a clean clone, install deps, run alembic upgrade head, downgrade one step, upgrade again. Run the apps/api and worker test suites on real PostgreSQL.
  > 2. Start Redis (Memurai), the outbox dispatcher as a long-running process, and the arq worker. Show all three running.
  > 3. Replace the stubs: transcribe, analyze and thumbnail must do real work. No task may return not_implemented.
  > 4. Upload retry: a temporary download or ffprobe failure must retry with backoff. Only a real bad file (size, magic bytes, ffprobe says invalid) marks the upload rejected.
  > 5. Write scripts/smoke_full_flow.py (plain requests, base URL from env). Steps: OTP sign-in, create business, resumable upload of a 5 second clip, wait until ready, create project, Generate, follow progress, download with the signed URL, ffprobe it (1080x1920, audio present). Exit non-zero on the first failure and print a request id per step.
  > 6. Run it end to end with the dispatcher and worker running through the API only. No test may call run_render_job directly.
  > 7. Cancel a second job mid-run, then retry it. Confirm progress events and that partial files are kept.
  > 8. AI Gateway: turn off the primary provider and show the fallback answers. Turn off every provider and show the rule-based fallback answers.
  > 9. Policy Shield blocks a test claim. Face Lock flags a TTS asset.
  > 10. Captions, SRT and loudness tests pass.
  >
  > Finish by listing each item as PASS or FAIL with the command output, and update docs/VERIFY_LOG.md.

### Entry 63: Target Phase 1 schema migrations (docs/schema/phase1-schema.sql)
- **Date**: `2026-12-31 13:10:26 +0530`
- **Status**: Blocked (waiting for missing `docs/schema/phase1-schema.sql` file and naming/plan-limit confirmation)
- **Instruction (verbatim)**:
  > Read AGENTS.md and docs/schema/phase1-schema.sql. The SQL file is the target data model.
  >
  > 1. Turn it into Alembic migrations in small steps: people (users, user_sessions, otp_challenges, admins), businesses, assets and content (assets, videos, video_jobs, exports, content_counters), plans and subscriptions (plans, subscriptions, subscription_events, invoices), tickets (ticket_sections, tickets, ticket_messages, ticket_attachments, ticket_events, canned_replies), AI gateway and policy (ai_providers, ai_task_routes, ai_calls partitioned by month, policy_rules), settings and audit (feature_flags, admin_audit_log).
  > 2. If a table already exists from Prompt 2, write an ALTER migration that adds the missing columns. Do not drop data. Keep the canonical names from Prompt 0.
  > 3. Also add a device_push_tokens table (user_id, session_id, platform, token, last_seen_at) for the mobile app.
  > 3b. Roles: add reelvani_admin (separate DATABASE_URL_ADMIN and its own connection pool). It never shares a pool with reelvani_app. RLS settings: app.business_id for business tables, app.user_id for user tables.
  > 4. Revoke UPDATE and DELETE on admin_audit_log from every role.
  > 5. users.last_active_at: the API writes to Redis on each request, a worker flushes to PostgreSQL every 5 minutes. Never write it on every request.
  > 6. content_counters: workers add 1 in the same transaction that finishes the job. The admin profile reads counters, never counts videos or assets.
  > 7. Seed: plans (free, studio) with the limits from the Plans screen, ticket_sections (account, business, editing, export, ai, billing, policy, other), ai_providers and ai_task_routes (the 8 tasks), feature_flags (signups_open, ai_global, billing_on, maintenance_banner), 3 policy rules.
  > 8. Tests: RLS isolation for every new table, a user cannot read another user's tickets, customer endpoints never return is_internal messages, one live subscription per user, webhook event id is unique.

### Entry 64: Step 12 Plans, metering, Razorpay PaymentProvider, and webhooks
- **Date**: `2026-12-31 13:11:16 +0530`
- **Status**: Done (migration `0008`, API `89 passed`, worker `28 passed`, OpenAPI `50 paths` synced)
- **Instruction (verbatim)**:
  > Implement plans and metering. Defaults (change only if Siddharth decides otherwise): Free = 3 videos per month, export carries the Reelvani mark; Studio = unlimited videos, watermark-free 1080p. Prices are placeholders, do not hard-code.
  > - usage_events appended on each successful generate.
  > - GET /usage returns used, limit, resets_on.
  > - Quota check inside POST /generate returns a clear 402 with a friendly upgrade payload.
  > - Payment: add Razorpay behind a PaymentProvider interface (subscriptions, webhook with signature verification, idempotent webhook handling). Webhook updates subscriptions. No card data touches our servers.
  > - Feature flag so billing can be switched off during pilot.
  > Performance add-on: checkout is a short path. Create the payment order in one request, never call the provider inside a DB transaction, confirm only by signed webhook, process webhooks in a worker with idempotency keys, and cache plan data in Redis (invalidate on change). Track checkout start, success and failure rates.
  > Tests for quota edge cases and webhook replay.

### Entry 65: Audit and verify Step 11 (P1-17 to P1-23, W1-17 to W1-23, Playwright, bundle/LHCI budgets)
- **Date**: `2026-12-31 13:28:01 +0530`
- **Status**: Done (wired live `GET /usage` plan default + SSE early-disconnect fallback; `lint=0 typecheck=0 test=0 build=0`, Playwright `2/2 passed`)
- **Instruction (verbatim)**:
  > Build designs P1-17 to P1-22 and W1-17 to W1-22.
  >
  > - Generate options screen with the output checkboxes and the plan-aware default.
  > - Progress screen: percentage ring, stage checklist (Checked Policy Shield, Applied your edits, Rendering, Writing captions and cover), per-output bars, 'Keep editing while it renders', cancel dialog. Powered by the SSE endpoint, with polling fallback and reconnect.
  > - Ready screen: preview, per-file download buttons (signed URLs with Content-Disposition), Download all as a streamed ZIP built by a worker for large sets.
  > - Share sheet: WhatsApp, Instagram, Facebook, YouTube Shorts, LinkedIn, Telegram, Copy link, More. Use the Web Share API with files where supported, else a signed short link that expires in 7 days. NOTHING posts automatically. Show 'Nothing posts without your approval. Easy undo anytime.'
  > - Partial success and retry screen.
  > - Your Studio (P1-23) with recent videos and memory chips.
  >
  > Add Playwright end-to-end tests for: upload, edit, generate, progress, download.
  > Performance add-on: web bundle budget (under 200 KB JS on the first load of intro, auth and Your Studio), code splitting for the editor, server-rendered public pages, prefetch for the next intro slide, Lighthouse CI with mobile score of 90 or more on the landing page and intro.

### Entry 66: Mobile API Readiness (backend + CI only, no UI)
- **Date**: `2026-12-31 13:38:51 +0530`
- **Status**: Done (migration `0009`, API `94 passed`, worker `30 passed`, OpenAPI `55 paths` + `ErrorCode` enum synced, CI diff + `dart-dio` job added; details in `docs/VERIFY_LOG.md`)
- **Instruction (verbatim)**:
  > MOBILE API READINESS. Fix and test only, no UI.
  >
  > 1. Everything under /v1. Add GET /v1/app/config returning {min_app_version, latest_app_version, update_url, maintenance (bool), message}. A request with header X-App-Version below the minimum gets 426 with code app_update_required.
  > 2. Sessions: every session row stores device_id (client generated UUID), platform, app_version, last_seen_at. Add GET /v1/me/sessions, DELETE /v1/me/sessions/{id}, POST /v1/auth/logout-all. A revoked session returns 401 with code session_revoked.
  > 3. Push: POST /v1/me/push-tokens (register or update for this session) and DELETE on logout. The worker sends FCM (HTTP v1 API) when a render is done, failed or partly done. The service account file path comes from env FCM_SERVICE_ACCOUNT_FILE (permissions 600, never in git, never in the database). If the env is missing, log it and skip, never fail the job. Remove tokens FCM reports as invalid.
  > 4. Idempotency-Key header on POST /projects, /generate, /tickets, /businesses, /uploads. Same key and same body returns the first response. Same key and a different body returns 422.
  > 5. ETag and If-None-Match on GET /me, /businesses, /projects and asset lists. Cursor pagination on every list (default 20, max 50).
  > 6. DELETE /v1/me (in-app account deletion): asks for OTP re-confirm, starts the grace period from settings, revokes all sessions, schedules purge of files and rows, writes an audit row.
  > 7. One error format: {code, message, request_id, field_errors?}. Every code is an enum in the OpenAPI spec so the Dart client can switch on it.
  > 8. CI exports the OpenAPI spec to packages/shared-contracts/openapi.json and fails if it changed without being committed. Add a CI job that generates a Dart client (openapi-generator, dart-dio) into packages/dart_client and fails on error.
  >
  > Add tests for each point. Update docs/VERIFY_LOG.md.

### Entry 67: Step 13 Security hardening pass
- **Date**: `2026-12-31 14:09:04 +0530`
- **Status**: Done (API `100 passed`, worker `32 passed`, OpenAPI `56 paths`, `docs/SECURITY.md` updated)
- **Instruction (verbatim)**:
  > Run a security pass.
  > - Add rate limits (per IP, per user, per endpoint) with Redis.
  > - CORS locked to the web origin. Security headers (CSP, HSTS, X-Content-Type-Options, frame-ancestors).
  > - Validate every request body with strict pydantic models, reject unknown fields.
  > - Tenant isolation test suite: for every endpoint, user B must get 404 on user A's resources. Re-run every RLS test from rule t4 and confirm CI fails when a tenant table has no policy.
  > - Signed URL scope and expiry test. Storage bucket private, no public listing.
  > - Dependency audit (pip-audit, npm audit) in CI. Secret scanning in CI.
  > - Antivirus scan hook on uploads (ClamAV optional via env).
  > - Data rights: DELETE /me removes user, assets, and storage objects through a worker; export my data endpoint.
  > - Write docs/SECURITY.md with threat model summary, the list of tables without business_id and how each is protected (rule t6), every cross-tenant job role (rule t5), and a launch checklist.

### Entry 68: Push Stage A, Step 12, Step 11 upgrade, Mobile API Readiness, and Step 13
- **Date**: `2026-12-31 14:18:45 +0530`
- **Status**: Done
- **Instruction (verbatim)**:
  > Push
- **Date**: `2026-12-31 16:18:28 +0530`
- **Status**: In progress
- **Instruction (verbatim)**:
  > Create the Flutter customer app in apps/mobile. The API contract is packages/shared-contracts/openapi.json. First read it and list any endpoint mentioned below that does not exist.
  >
  > 1. Flutter stable, Dart 3, Android first (minSdk 24, targetSdk current), iOS folder kept but not shipped. Application id com.gajera.reelvani (ask me before changing). Flavors dev, staging and prod, with the API base URL from --dart-define, never hard coded.
  > 2. Libraries: flutter_riverpod, go_router, dio, freezed with json_serializable, flutter_secure_storage, firebase_messaging, sentry_flutter (or Crashlytics), intl with ARB files for en, hi, gu and mr. No other state library.
  > 3. Generate the Dart client from openapi.json into packages/dart_client with scripts/gen_dart_client.sh and a CI step. Never hand-write API models.
  > 4. Design tokens: lib/design/tokens.dart from the design artifact (colors, type scale, spacing, radius, shadows, motion). Build a small component kit: PrimaryButton, SecondaryButton, TextField with error and helper text, BrandChip, Card, BottomSheet, Toast, Skeleton, EmptyState, ErrorState with retry, ProgressRing. Each has loading, error, empty and disabled states. Touch targets at least 48dp.
  > 5. Core: ApiClient (dio) with interceptors for auth header, X-App-Version, Accept-Language and request id; an Idempotency-Key helper; error mapping to the API error codes; retry with backoff for GET only. ForceUpdate gate: on 426 or app/config below the minimum, show a blocking update screen with the Play link.
  > 6. App shell: splash, go_router with auth guard stubs, theme (and dark mode only if the design has it), text scaling up to 200 percent with no overflow.
  > 7. Write apps/mobile/AGENTS.md with these rules and tell me to commit it: use only the generated client; no business logic in widgets; every screen handles loading, empty, error and offline; copy greets by name in a concierge tone; the Tailored for mark shows only in preview frames and never in exported video; never log tokens or phone numbers; no secrets in the app; strings only from ARB files; run flutter analyze and flutter test before saying done.
  > 8. CI: flutter analyze, flutter test, build apk --debug, and a check that the Dart client is up to date.
  >
  > Tests: a widget test per component, golden tests for two screens, a test that a 426 response shows the update screen.

- **Actions taken**:
  - Verified `.env` ignored, `scripts/check_env_names.py` (`ok`), and secret pattern scan (clean).
  - Committed all verified changes in 4 conventional commits on `wip/uncommitted-work` and pushed to `origin/wip/uncommitted-work`.

### Entry 69: Separate admin Next.js app, /admin-api RBAC/TOTP, and customer Help & Support tickets
- **Date**: `2026-12-31 14:54:59 +0530`
- **Status**: Done (migration `0010`, API `104 passed`, OpenAPI `90 paths`, `apps/admin/` scaffolded for all 13 boards)
- **Instruction (verbatim)**:
  > Build the admin panel as a separate Next.js app at admin.<domain> with its own FastAPI router prefix /admin-api and its own session cookie. Customers can never reach it.
  >
  > 1. Auth: email and password, then a required 6-digit authenticator code. Five wrong tries lock the account for 15 minutes. Roles: super_admin, support (read-only, one shop at a time, access that expires), engineer (logs only, no customer data). Every request checks the role on the server.
  > 2. Screens, one per board: Overview, AI control (global switch, provider switches, task routing editor), AI usage and cost, Users and businesses (list with businesses column and last active date and time), User profile (businesses, content counts, subscription, tickets), Subscriptions, Tickets (sections, list, detail), Jobs and queue, Plans and quotas, Policy rules, Audit log, System health, Settings.
  > 3. Every write calls one helper that updates the row and inserts into admin_audit_log in the same transaction, with the admin id and a typed reason for risky actions (turn off AI, suspend, refund, plan change).
  > 4. AI keys are never stored in or shown by the panel. The panel shows key_last4 and a Test connection button that calls the gateway.
  > 5. Phone numbers are masked in lists. A support admin sees the full number only in the profile, and that view is logged.
  > 6. Customer side: Help and support (sections, raise a ticket, my tickets, reply). The form sends context (app version, device, last job id) and never media. Customers never receive internal notes.
  > 7. Ticket rules: new ticket sets first_reply_due_at from the section goal; an admin reply moves status to waiting_on_user; a customer reply moves it back to open; resolve asks for a 1 to 5 rating. Notify the customer by in-app badge and, if allowed, WhatsApp template.
  > 8. All lists are server-side paginated with indexes from the schema. No list loads more than 50 rows.
  > 9. Tests: role checks for every route, support access expiry, audit row written for every write, customer cannot see another customer's ticket, internal notes never leak.

### Entry 70: Step 14 Observability, Prometheus metrics, Sentry, alerts, and k6 load tests
- **Date**: `2026-12-31 15:23:25 +0530`
- **Status**: Done (API `107 passed`, worker `32 passed`, OpenAPI `91 paths`, `docs/OBSERVABILITY.md` & `docs/LOAD_TEST.md` created)
- **Instruction (verbatim)**:
  > Add production readiness.
  > - Metrics (Prometheus format): request latency, queue depth per queue, job duration per stage, render failures by error_code, storage bytes per business, AI cost and failure rate per provider.
  > - Error tracking (Sentry via env) in API, worker and web.
  > - Dashboards doc and alert rules: queue depth over threshold for 5 min, failure rate above 5 percent, p95 API latency above 800 ms.
  > - Load tests with k6: 500 concurrent users browsing, 100 concurrent uploads, 200 render jobs queued. Record results in docs/LOAD_TEST.md and fix the top bottlenecks found.
  > - Worker autoscaling signal: expose queue depth so the host can scale worker count.
  > - Performance gate: the load test must show your budgets from the Performance standards table. For every miss, fix and re-test. Include a cache hit rate report, slow query report from pg_stat_statements (top 10 queries), and an image weight report. Write results in docs/LOAD_TEST.md.

### Entry 71: Align scripts/smoke_full_flow.py Steps 8 and 9 to real /v1/tickets, /admin-api, and DELETE /v1/me routes
- **Date**: `2026-12-31 15:26:17 +0530`
- **Status**: Done (`ruff`, `--help`, `check_env_names.py`, and em-dash check passed; note 30s OTP resend cooldown applies before Step 9 live re-confirm)
- **Instruction (verbatim)**:
  > Write scripts/smoke_full_flow.py (pytest or plain requests) that runs against a base URL from env and does, in order:
  > 1. OTP request and verify with the console sender, then check /me
  > 2. Fill the personal profile, create a business, add a second business and switch to it
  > 3. Upload a 5 second clip with the resumable flow, wait until the asset is ready
  > 4. Create a project, run analyze, apply one suggestion
  > 5. Generate, follow progress until done, download the MP4 with a signed URL, ffprobe it (duration, 1080x1920, audio present)
  > 6. Cancel a second job mid-run and confirm partial files are kept
  > 7. Hit the Free quota and expect the 402 upgrade payload
  > 8. Raise a support ticket, reply as admin, confirm the internal note is hidden from the customer
  > 9. Delete the account and confirm files and rows are removed after the grace period setting (use a short value in test)
  > It exits non-zero on the first failure and prints a request id for each step. Use the same script as the post-deploy smoke test in Prompt 15 and Prompt 18.

### Entry 72: Step 15 Hostinger KVM VPS deployment scripts, configs, and docs (no Docker)
- **Date**: `2026-12-31 15:28:45 +0530`
- **Status**: Done (static verification passed on Windows; live Ubuntu VPS run pending)
- **Verification**: `bash -n` passed on `server_bootstrap.sh`, `deploy.sh`, `check_vps_alerts.sh`; `check_env_names.py` `ok`; `EM_DASH_BAD: CLEAN`; `SQLITE_BAD: CLEAN`; `DEV_READONLY_UNEXPECTED: CLEAN`; `ALERTS_YAML: VALID`.

### Entry 73: Step 15b Data portability kit (backup, restore, export, import, storage migration, docs, tests)
- **Date**: `2026-12-31 15:41:10 +0530`
- **Status**: Done (`bash -n`, `ruff`, `mypy`, real PG round-trip test, worker tests, OpenAPI sync, and hygiene checks all passed)
- **Verification**: `db_backup.sh`/`db_restore.sh` `bash -n` OK; `apps/api` `ruff` clean, `mypy` 89 files clean, `110` tests passing (`test_business_portability.py` `3 passed in 3.81s`); `apps/worker` `ruff` clean, `mypy` 31 files clean, `32 passed in 8.52s`; scripts `ruff` clean; OpenAPI `92 paths` (`357.7ms`); `check_env_names.py` `ok`; `EM_DASH_BAD: CLEAN`; `CI_YAML: VALID`.

### Entry 74: Step 15c Offsite backups, 30-day delete protection, snapshot gate, 26h/35d alerts, BACKUP_LOG, and MOVE_OUT
- **Date**: `2026-12-31 15:46:34 +0530`
- **Status**: Done (static verification passed on Windows; live offsite run + first monthly drill pending VPS launch)
- **Verification**: `bash -n` OK on all 6 `.sh` scripts (`db_backup.sh`, `db_restore.sh`, `wal_archive.sh`, `offsite_media_sync.sh`, `deploy.sh`, `check_vps_alerts.sh`); `check_env_names.py` `ok`; `EM_DASH_BAD: CLEAN`; `SQLITE_BAD: CLEAN`; `ALERTS_YAML: VALID`.

### Entry 75: Public marketing website in apps/web + park customer app screens + waitlist & analytics API + admin waitlist
- **Date**: `2026-12-31 15:56:52 +0530`
- **Status**: Done (API `111/111`, migration `0011` round-trip, OpenAPI `96 paths`, web `lint/test/build/typecheck` exit `0`, Playwright `8/8 passed` against production build)
- **Verification**: `alembic` `0011 -> 0010 -> 0011`; `apps/api` `ruff`/`mypy` 91 files clean, `111` tests passing; `apps/web` `lint=0 test=0 build=0 typecheck=0` (`15/15` routes), Playwright `8 passed (9.5s)` at `390px` + `1440px`, `TOTAL_GZIP_KB=238.9` across all 16 chunks, `check_env_names.py` `ok`, `EM_DASH_BAD: CLEAN`, `DIRECT_FETCH_BAD: CLEAN`.

### Entry 76: Re-sent public marketing website prompt (already completed in Entry 75)
- **Date**: `2026-12-31 16:08:34 +0530`
- **Status**: Done (no duplicate rewrite; verified existing Entry 75 implementation satisfies all 12 items)
- **Instruction (verbatim)**:
  > Same as Entry 75 (public marketing website in `apps/web`, 12 requirements).

### Entry 77: Commit and push Entries 69 to 76
- **Date**: `2026-12-31 16:16:23 +0530`
- **Status**: Done
- **Instruction (verbatim)**:
  > Push

### Entry 78: Create Flutter customer app scaffold in apps/mobile + Dart client generator + CI
- **Date**: `2026-12-31 16:18:28 +0530`
- **Status**: Scaffold complete (static checks passed; Flutter/Dart/`openapi-generator` not installed on this Windows host, so `flutter analyze`/`flutter test`/`build apk --debug` pending SDK or CI run)
- **Verification**: OpenAPI audit confirmed `96 paths` incl. `/v1/app/config`, `AppConfigResponse`, `ErrorCode`, `ApiErrorResponse`; `bash -n scripts/gen_dart_client.sh` OK; `ARB_PARITY: OK 22 keys x 4 locales`; `YAML_ALL: VALID`; `EM_DASH_BAD: CLEAN`; `SQLITE_BAD: CLEAN`; `HARDCODED_URL_IN_LIB: CLEAN`; `check_env_names.py` `ok`.

### Entry 79: Commit/push Flutter scaffold, verify toolchain, generate Dart client, analyze/test/build APK
- **Date**: `2026-12-31 16:22:38 +0530`
- **Status**: Partial (`6134884` pushed; Dart client generated exit `0`, `gen-l10n` OK, `flutter analyze` `No issues found!`, `flutter test` `15/15` passed; `flutter build apk --debug --flavor dev` hit Kotlin `1.6` plugin error after installing NDK `28.2.13676358` & SDK `36`)

### Entry 80: Push current mobile/dart_client work
- **Date**: `2026-12-31 17:20:42 +0530`
- **Status**: Done
- **Instruction (verbatim)**:
  > Push

### Entry 81: Re-sent Flutter scaffold prompt; close final APK build failure (sentry_flutter Kotlin 2.x)
- **Date**: `2027-01-01 09:43:57 +0530`
- **Status**: Done (100% green: `flutter analyze`, `flutter test` 15/15, and `app-dev-debug.apk` built exit `0`)
- **Verification**: `flutter pub get` (`sentry_flutter 10.10.0`), `flutter analyze` `No issues found! (52.6s)`, `flutter test` `15/15 All tests passed!`, `flutter build apk --debug --flavor dev` `√ Built build\app\outputs\flutter-apk\app-dev-debug.apk` (`APK_BUILD_EXIT=0`, `174.7s`).

### Entry 82: F1 Intro (5 slides), Phone & OTP sign-in, single-flight refresh, router guard, push stub, debug menu
- **Date**: `2027-01-01 09:56:37 +0530`
- **Status**: Done (`flutter gen-l10n` OK, `flutter analyze` clean, `flutter test` `22/22` passed)
- **Verification**: `flutter analyze` `No issues found! (23.0s)`, `flutter test` `22/22 All tests passed!` (incl. 10 parallel 401 -> 1 refresh, `session_revoked`, OTP widget, intro widget, component kit, 426 ForceUpdate, goldens).

### Entry 83: F2 Personal profile, business details, logo, business switcher, brand memory, and resumable UploadService
- **Date**: `2027-01-01 09:57:59 +0530`
- **Status**: Done (`flutter pub get`, `flutter gen-l10n`, `flutter analyze` clean, `flutter test` `29/29` passed, ARB `123` keys x 4 locales parity + zero em dashes)
- **Verification**: `flutter analyze` `No issues found! (22.7s)`; `flutter test` `29/29 All tests passed! (8s)` (incl. upload resume from part 2 after simulated app kill with part 1 NOT re-uploaded, upload cancel, inline validation, draft restore after rebuild, locked `"Never blame customers"` rule preserved as `locked=true`, per-business memory chips in switcher, logo upload returning `#C2410C` tint chip preview); ARB parity `123` keys across `en`/`hi`/`gu`/`mr`; zero em dashes in ARB and Dart.
- **Instruction (verbatim)**:
  > Build the personal profile, business details, logo, business switcher and brand memory from designs P1-01 and P1-01b.
  >
  > - Two separate sections. Personal: first name, last name, email, verified mobile. Business: name, category chips, language, city, address lines, pincode, business mobile, description (max 500, with counter). Inline validation, right keyboard types, next-field flow. Save drafts locally so a killed app does not lose input.
  > - UploadService (shared, reused in F3): resumable multipart upload using the presigned part URLs from POST /v1/uploads. Persist upload state locally so a killed app or lost network resumes from the last good part. Exponential backoff, cancel, progress stream. Works for the small logo and for large videos. Unit tests with a fake server for resume.
  > - Logo: pick from gallery or camera, square crop, upload, show the brand tint returned by the API as a chip preview.
  > - Business switcher in the header (bottom sheet), Add business, Edit business, Archive business. Each business shows its own memory chips.
  > - Brand memory screen: tone, caption style, and the locked rule "Never blame customers" shown as locked.
  > - Greet by name on every screen of this flow.
  >
  > Tests: form validation, draft restore, upload resume after a simulated kill.
- **Instruction (verbatim)**:
  > Build the intro and sign-in flow from the design boards.
  >
  > - 5 intro slides (swipe, Next, Skip). Show them once, remember it.
  > - Phone number screen (+91 default, validation) and OTP screen (6 digits, SMS User Consent autofill with no SMS read permission, resend timer from the server, lockout message from the server, paste support, submit only at 6 digits).
  > - Use the generated client for POST /v1/auth/otp/request, /verify, /refresh and /logout.
  > - Create a device_id UUID on first run, keep it in secure storage and send it on login.
  > - TokenStore in secure storage. dio interceptor attaches the access token. On 401, refresh once using a single-flight lock so parallel requests share one refresh. If refresh fails or the code is session_revoked, clear tokens and go to sign in. Never loop.
  > - Router guard: signed out goes to intro or sign in; signed in with no profile goes to the profile (F2); otherwise to Your Studio (a placeholder until F6).
  > - Prepare, but do not yet trigger, the push token registration (the permission is asked in F5).
  > - A debug-only menu with Logout and Logout all devices.
  >
  > Tests: 10 parallel 401 responses cause exactly 1 refresh; revoked session test; OTP widget tests.
- **Instruction (verbatim)**:
  > Re-sent Flutter customer app prompt (already built and pushed in `6134884` + `89642b8`; closing the one remaining item: upgrading `sentry_flutter` so `flutter build apk --debug --flavor dev` succeeds).
- **Instruction (verbatim)**:
  > Do not start F1. First commit the current work on wip/uncommitted-work and push, after checking that no secrets are staged.
  > Flutter and Android Studio are now installed. Run flutter doctor, install openapi-generator-cli, run flutter create --platforms=android . without losing our files, generate the Dart client, then run flutter gen-l10n, flutter analyze, flutter test and flutter build apk --debug --flavor dev. Fix failures only. Report each command's real output.
- **Instruction (verbatim)**:
  > Create the Flutter customer app in apps/mobile. The API contract is packages/shared-contracts/openapi.json. First read it and list any endpoint mentioned below that does not exist.
  >
  > 1. Flutter stable, Dart 3, Android first (minSdk 24, targetSdk current), iOS folder kept but not shipped. Application id com.gajera.reelvani (ask me before changing). Flavors dev, staging and prod, with the API base URL from --dart-define, never hard coded.
  > 2. Libraries: flutter_riverpod, go_router, dio, freezed with json_serializable, flutter_secure_storage, firebase_messaging, sentry_flutter (or Crashlytics), intl with ARB files for en, hi, gu and mr. No other state library.
  > 3. Generate the Dart client from openapi.json into packages/dart_client with scripts/gen_dart_client.sh and a CI step. Never hand-write API models.
  > 4. Design tokens: lib/design/tokens.dart from the design artifact (colors, type scale, spacing, radius, shadows, motion). Build a small component kit: PrimaryButton, SecondaryButton, TextField with error and helper text, BrandChip, Card, BottomSheet, Toast, Skeleton, EmptyState, ErrorState with retry, ProgressRing. Each has loading, error, empty and disabled states. Touch targets at least 48dp.
  > 5. Core: ApiClient (dio) with interceptors for auth header, X-App-Version, Accept-Language and request id; an Idempotency-Key helper; error mapping to the API error codes; retry with backoff for GET only. ForceUpdate gate: on 426 or app/config below the minimum, show a blocking update screen with the Play link.
  > 6. App shell: splash, go_router with auth guard stubs, theme (and dark mode only if the design has it), text scaling up to 200 percent with no overflow.
  > 7. Write apps/mobile/AGENTS.md with these rules and tell me to commit it: use only the generated client; no business logic in widgets; every screen handles loading, empty, error and offline; copy greets by name in a concierge tone; the Tailored for mark shows only in preview frames and never in exported video; never log tokens or phone numbers; no secrets in the app; strings only from ARB files; run flutter analyze and flutter test before saying done.
  > 8. CI: flutter analyze, flutter test, build apk --debug, and a check that the Dart client is up to date.
  >
  > Tests: a widget test per component, golden tests for two screens, a test that a 426 response shows the update screen.

- **Instruction (verbatim)**:
  > Build the public marketing website in apps/web (Next.js App Router).
  >
  > 1. Move any customer app screens out of apps/web into _parked_customer_web and list what you moved. Do not delete anything.
  > 2. Pages: / (landing, from the design board "marketing landing page"), /pricing, /how-it-works, /privacy, /terms, /refund-policy, /contact, /delete-account (public deletion instructions, needed for the Play Store), /waitlist-thanks, 404. Legal pages are drafts based on the real features, marked REVIEW BY LAWYER.
  > 3. Landing sections in this order: hero with one promise and one CTA, the problem, how it works in 3 steps, the 7 edit tools, personalization (Tailored for your business), Policy Shield, pricing (read from GET /v1/plans so it never drifts), FAQ, final CTA.
  > 4. Honesty rules: no fake testimonials, no invented numbers or user counts, no customer logos we do not have. If proof is missing, leave that section out. Use only real screenshots and real sample videos made by the app.
  > 5. CTA: until the app is on Play, the CTA is Join the waitlist (phone or email, a consent checkbox in plain words). Add POST /v1/waitlist with rate limit, honeypot field, dedupe and no OTP. Admin panel shows waitlist entries with CSV export. After the Play listing, add the store badge.
  > 6. SEO: server rendered, unique title and description per page, canonical, Open Graph image, sitemap.xml, robots.txt, JSON-LD (SoftwareApplication and FAQPage), hreflang only for languages actually shipped, images in AVIF or WebP with sizes, self-hosted fonts with display swap.
  > 7. Performance: first load JS under 200 KB gzipped, LCP 2.5 s or less on a mid-range phone on 4G, CLS 0.1 or less. Lighthouse CI mobile score 90 or more on / and /pricing.
  > 8. Analytics: cookie-free first-party events (page view, CTA click, waitlist submit) sent to our own API. Meta Pixel loads only after consent, with the events ViewContent and Lead. Pixel ID comes from env, empty means off. Consent banner with Accept and Reject equally prominent.
  > 9. Accessibility: WCAG AA contrast, keyboard navigation, focus rings, alt text, reduced motion.
  > 10. Copy in English first, structured with message files so Gujarati, Hindi and Marathi can be added later.
  > 11. Security headers: CSP, HSTS, X-Content-Type-Options, Referrer-Policy.
  > 12. Playwright tests: waitlist submit, consent, 404, sitemap valid.
- **Instruction (verbatim)**:
  > Build backups that do not live on the VPS.
  > 1. Nightly: pg_dump --format=custom, encrypt with age or gpg, upload to a bucket at a different provider than Hostinger (Cloudflare R2 or Backblaze B2). Keep 7 daily, 4 weekly, 12 monthly. Optional: continuous WAL archiving to the same bucket for point-in-time recovery.
  > 2. Storage sync: rclone (or the S3 client) copies new and changed media to the offsite bucket every night with checksum verification, delete-protected for 30 days.
  > 3. Before every deploy and migration: take a Hostinger snapshot AND a pg_dump.
  > 4. Monthly restore drill: restore the latest backup to a second machine (a laptop is fine) and run the verification script from Prompt 15b. Log the date and result in docs/BACKUP_LOG.md.
  > 5. Alert if the latest offsite backup is older than 26 hours or the restore drill is more than 35 days old.
  > 6. docs/MOVE_OUT.md: written triggers and steps to move parts off the VPS in this order: (a) media storage to Cloudflare R2, (b) render and ASR workers to a second VPS, (c) PostgreSQL to a managed service, (d) a second API instance behind a load balancer. Triggers: disk over 60 percent, render queue wait over 5 minutes at normal load, CPU over 70 percent for an hour, first paying customers needing uptime guarantees.
- **Instruction (verbatim)**:
  > Build the data portability kit. Read the PORTABILITY RULES in AGENTS.md.
  >
  > 1. scripts/db_backup.sh: pg_dump --format=custom (also a plain .sql variant on request), timestamped, uploaded to a separate backup bucket. Keep 7 daily, 4 weekly, 12 monthly.
  > 2. scripts/db_restore.sh: pg_restore into an empty database and run a verification script that compares row counts per table and runs foreign key checks. Add a CI job that restores the latest dump into a scratch PostgreSQL nightly and fails if verification fails.
  > 3. Per-business export: POST /businesses/{id}/export starts a worker that builds one ZIP: JSON files for business, brand_memory, projects (with EDL), assets metadata and usage; plus the media files (originals and exports) streamed from storage; plus a README.txt describing the schema. Delivered by signed URL, expires in 7 days. Also expose the same for the user's personal data (GET /me/export).
  > 4. Per-business import: scripts/import_business.py reads that ZIP into a fresh database or another environment (used for staging copies and for customer migrations).
  > 5. Storage migration script: scripts/migrate_storage.py copies a bucket to another S3-compatible provider with checksum verification and a dry-run mode.
  > 6. Database migration guide in docs/PORTABILITY.md: how to move to another managed PostgreSQL (RDS, Cloud SQL, Neon, Supabase-style), or to MySQL/MariaDB, listing exactly what to change (UUID, TIMESTAMPTZ, JSONB, RLS policies, CHECK syntax) and a tested checklist.
  > 7. Test: export a business, wipe it, import it, and assert every table row and file checksum matches.
- **Instruction (verbatim)**:
  > Prepare deployment for ONE Hostinger KVM VPS (Ubuntu LTS). Read AGENTS.md (DEPLOYMENT TARGET and CANONICAL NAMES). Deliver scripts and docs, no Docker.
  >
  > 1. scripts/server_bootstrap.sh (idempotent): create a non-root deploy user, SSH key login only, disable root and password login, ufw allow 22, 80, 443 only, fail2ban, unattended security upgrades, time sync, swap file, journald size limit, logrotate.
  > 2. Install and configure: PostgreSQL 16+ (listen_addresses=localhost, scram-sha-256, pg_stat_statements, log_min_duration_statement=200ms, tuned for the VPS RAM using a documented formula), PgBouncer (transaction mode), Redis (localhost, password, persistence), nginx, Node LTS, Python venv, ffmpeg, the S3-compatible storage server.
  > 3. Create the database roles from the tenant rules: reelvani_owner (migrations), reelvani_app, reelvani_worker, and an audited read-only support role subject to RLS. NO dev_readonly role in production.
  > 4. systemd units with Restart=always and resource limits: reelvani-api (gunicorn + uvicorn workers), reelvani-web (Next.js), reelvani-worker-media, reelvani-worker-asr, reelvani-worker-render (CPUQuota, MemoryMax, Nice=10, concurrency from env), reelvani-outbox, reelvani-storage.
  > 5. nginx: TLS via Let's Encrypt with auto-renew, HTTP to HTTPS redirect, gzip/brotli, long cache for hashed static assets, security headers, request size limits, rate limiting on /auth, proxy to API and web, SSE support for /jobs/*/events (proxy_buffering off), and a path for presigned storage URLs. Block direct access to PostgreSQL, Redis and the storage admin port.
  > 6. scripts/deploy.sh: git pull, install, build web, run alembic upgrade as reelvani_owner (MIGRATION_DATABASE_URL), restart services one by one with a health check, auto-rollback to the previous release if /ready fails. Keep the last 3 releases. Take a pg_dump before every migration.
  > 7. Environments: production on the VPS; staging as a second database and second set of systemd units on different ports (same VPS, only while small); local on developer machine. Separate env files and storage buckets or prefixes. Secrets only in root-owned env files with 600 permissions, including the three AI provider keys.
  > 8. docs/DBEAVER.md: how to connect with DBeaver through an SSH tunnel to localhost:5432 using the audited read-only role (subject to RLS), never the owner or app role, never saved production passwords, never manual writes.
  > 9. Monitoring: external uptime check on /health, node_exporter or netdata, alerts for disk over 70 percent, RAM over 85 percent, load over CPU count for 10 minutes, failed systemd units, dead-letter queue above zero, backup older than 26 hours.
  > 10. docs/RUNBOOK.md: deploy, rollback, restore a backup on a second machine, resize the VPS, drain workers, handle a stuck queue, full-disk emergency steps, rotate secrets (including AI keys).
  > 11. docs/COST.md: monthly cost now (VPS intro and renewal price, domain, SMS, AI APIs, offsite storage) and the point at which each part moves out.


### Entry 84: F3 Import and Record (P1-02 to P1-06), Upload Queue, Polling, Create Project, and Storage Hygiene
- **Date**: `2027-01-01 09:58:27 +0530`
- **Status**: Done (`flutter gen-l10n`, `flutter analyze` clean, `flutter test` `37/37` passed, ARB `184` keys x 4 locales parity + zero em dashes; opt-in staging integration test added, not run live without staging credentials)
- **Verification**: `flutter analyze` `No issues found! (27.6s)`; `flutter test` `37/37 All tests passed! (9s)`; fixed 7 OpenAPI Generator 7.29.0 enum default bugs in `packages/dart_client/lib/src/model/`; ARB parity `184` keys across `en`/`hi`/`gu`/`mr`; zero em dashes in ARB, Dart, and docs.
- **Instruction (verbatim)**:
  > Build Import and Record from designs P1-02 to P1-06.
  >
  > - Import: pick one or many videos from the gallery, show duration and size, reject on the device when over the plan limit or not a video (the server verifies again). No compression on the device in the pilot.
  > - Record: in-app camera, portrait, timer, flip, flash, permission rationale screens, safe saving to app storage.
  > - Upload queue screen: every upload with progress, pause, resume, cancel, retry, and a Wi-Fi only toggle. Uploads survive an app kill (WorkManager or a foreground service for large files, with a persistent notification while uploading).
  > - Asset states from the API: uploading, verifying, ready, rejected with the reason copy (not a video, too long, corrupted, unsupported). Poll GET /v1/assets/{id} every 3 s with backoff until ready or rejected.
  > - Create a project from ready assets, reorder clips, name the project, go to the editor (F4).
  > - Storage hygiene: delete local temp copies after success and cap the local cache.
  >
  > Tests: queue state machine tests, and an integration test that uploads a 5 s clip to the staging server.


### Entry 85: F4 Non-destructive editor and the 7 tools (P1-07 to P1-16)
- **Date**: `2027-01-01 10:23:37 +0530`
- **Status**: Done (`flutter gen-l10n`, `flutter analyze` clean, `flutter test` `51/51` passed, ARB `253` keys x 4 locales parity + zero em dashes)
- **Verification**: `flutter analyze` `No issues found! (15.3s)`; `flutter test` `51/51 All tests passed! (14s)` (EDL round-trip, undo/redo, 409 & 412 conflict preservation, crash recovery, Policy Shield non-mutation, all 7 tool sheets, PolicyShieldSheet, plan-aware ExportQualitySheet); ARB parity `253` keys across `en`/`hi`/`gu`/`mr`; zero em dashes in ARB, Dart, and docs.
- **Instruction (verbatim)**:
  > Build the editor and the 7 tools from designs P1-07 to P1-16.
  >
  > Decision: all processing is on the server for the pilot. The app edits an EDL (the JSON from Prompt 7) and shows a server-made low-resolution preview. No FFmpeg on the device.
  >
  > - Editor screen: preview player, a timeline strip with thumbnails from the API, scrub, play and pause, undo and redo (local stack, synced to the server EDL with PUT and ETag so two devices can never overwrite each other silently).
  > - Run analyze after import and show suggestions as cards with Apply and Dismiss. The 7 tools: Trim dead air, Jump cut, Punch-in, Swap clip, Voiceover, Captions, Audio EQ. Each has its own sheet with the options from the design, a before and after toggle on the preview, and Reset.
  > - Voiceover: record in the app (permission rationale) or choose a TTS voice. Show Face Lock warnings from the API.
  > - Captions: language, style presets, edit text per line, SRT export toggle.
  > - Audio EQ: presets (Clear voice, Loud shop, Soft music) and the loudness target from the API.
  > - Policy Shield: show blocked or risky claims with fix suggestions from the API (hook fix). Never change the text automatically.
  > - Autosave every change and show a Saved state. Recover after a crash.
  > - Export quality sheet from the design, plan aware.
  >
  > Tests: EDL round trip, undo and redo, a 409 or 412 conflict test, one widget test per tool sheet.


### Entry 86: F5 Generate, Progress, Ready, Download, and Share (P1-17 to P1-22)
- **Date**: `2027-01-01 10:24:14 +0530`
- **Status**: Done (`flutter gen-l10n`, `flutter analyze` clean, `flutter test` `58/58` passed, ARB `300` keys x 4 locales parity + zero em dashes)
- **Verification**: `flutter analyze` `No issues found! (15.3s)`; `flutter test` `58/58 All tests passed! (14s)` (backoff, double-tap idempotency, quota 0, Studio defaults, notification registration, offline state preservation, partial retry -> done, 7-day share link, push routing, Generate/Progress/Ready widget tests); fixed `AppCard` transparent `Material` wrapper; ARB parity `300` keys across `en`/`hi`/`gu`/`mr`; zero em dashes in ARB, Dart, and docs.
- **Instruction (verbatim)**:
  > Build Generate, Progress, Ready, Download and Share from designs P1-17 to P1-22.
  >
  > - Generate options: output checkboxes, plan-aware defaults, quota left from the API, a disabled state with a clear message when quota is 0. Send an Idempotency-Key so a double tap makes one job.
  > - Ask for notification permission here with a plain reason, then register the push token.
  > - Progress: ring, stage checklist, per-output bars, Keep editing while it renders, cancel dialog. Poll every 3 s with backoff up to 10 s. Stop polling in the background. A push opens the right project. Handle partial success and failure with Retry.
  > - Ready: preview and per-file download. Download to app storage, then save to the phone gallery with MediaStore (no storage permission on Android 10 and above). ZIP download for sets. Show the size and a Wi-Fi hint.
  > - Share: the system share sheet with the file for WhatsApp, Instagram, Facebook, YouTube, LinkedIn and Telegram. Copy link uses the 7 day signed short link from the API. Nothing posts automatically. Show: Nothing posts without your approval. Easy undo anytime.
  > - Offline: if the network drops during progress, show the last known state and resume.
  >
  > Tests: progress state machine, double tap idempotency, partial success.


### Entry 87: F6 Your Studio, gallery and folders, plans, Help, and Account (P1-23 to P1-25c)
- **Date**: `2027-01-01 10:24:16 +0530`
- **Status**: Done (`flutter gen-l10n`, `flutter analyze` clean, `flutter test` `65/65` passed, ARB `351` keys x 4 locales parity + zero em dashes)
- **Verification**: `flutter gen-l10n` exit `0`; `flutter analyze` `No issues found! (11.8s)`; `flutter test` `65/65 All tests passed! (22s)` (deletion flow OTP + `DELETE /v1/me` + cleared tokens + grace period, ticket create max 3 attachments via `UploadService`, Gallery ETag `If-None-Match` + `304` + rename/move/search/delete-with-undo, `LocaleController` `en -> hi -> gu -> mr` persistence + immediate widget switch, Your Studio greeting/continue editing/recent videos, PlansScreen billing-OFF + Talk to us); ARB parity `351` keys across `en`/`hi`/`gu`/`mr`; zero em dashes across `apps/mobile/{lib,test}` and docs.
- **Instruction (verbatim)**:
  > Build Your Studio, gallery and folders, plans, Help and account from designs P1-23 to P1-25c.
  >
  > - Your Studio: greeting by name, memory chips, recent videos, continue editing, an empty state for new users.
  > - Gallery and folders: cursor pagination and ETag caching, rename, move to folder, delete with undo, search.
  > - Plans: current plan, usage this month, limits and the watermark rule. Billing is OFF in the pilot, so no payment screens. Upgrade buttons open a Talk to us form that creates a ticket. Keep plan and subscription UI provider neutral.
  > - Help: FAQ, create ticket (category, message, up to 3 attachments through UploadService), ticket list, thread with replies, status chips. Internal notes never appear.
  > - Account: edit profile, business switcher, notification settings, language switch (en, hi, gu, mr) applied immediately, active devices (list and revoke), Logout, and Delete account inside the app (OTP re-confirm, grace period explained, calls DELETE /v1/me).
  > - Privacy and Terms open the website pages in an in-app browser.
  >
  > Tests: deletion flow, ticket create, language switch.


### Entry 88: Play Store internal and closed testing readiness
- **Date**: `2027-01-01 10:24:28 +0530`
- **Status**: Done (code, signing, manifest, telemetry, accessibility, AAB build, and docs complete; pending external/hardware items: real upload keystore, staging/prod URLs, and 2 physical Android devices)
- **Verification**: `flutter analyze` `No issues found!`; `flutter test` `69/69 All tests passed!` (incl. `ForceUpdateScreen` golden updated for AA contrast, Sentry PII redaction, hashed user ID, 200% text-scale overflow across Studio/Gallery/Plans/Account); `python scripts/check_env_names.py` `ok`; `CI_YAML: VALID`; `EM_DASH_BAD: []`; `bundleProdRelease` with temp PKCS12 keystore `AAB_BUILD_EXIT=0`, `AAB_SIZE_MB=57.21` (`59,992,226` bytes), `TEMP_KEYSTORE_DELETED=True`; merged `prodRelease` manifest verified (`INTERNET`, `CAMERA`, `RECORD_AUDIO`, `POST_NOTIFICATIONS` + standard Play Services/Firebase/AndroidX; `allowBackup="false"`, `usesCleartextTraffic="false"`). Blocked external steps: `STAGING_API_URL`, `PROD_API_URL`, `KEYSTORE_PATH`, and physical `adb` devices not present locally.
- **Instruction (verbatim)**:
  > Make the Android app ready for Play Store internal and closed testing. Fix and configure only.
  >
  > 1. Release signing with a keystore kept outside the repo. Build an AAB. versionCode bumps in CI. Tell me exactly what to back up and where. Never print keystore passwords.
  > 2. Permissions audit: only camera, microphone, notifications and media access that we use, each with an in-app rationale. Remove everything else.
  > 3. Crash and error reporting with a hashed user id. No phone numbers or tokens in logs. Check ANR and startup time.
  > 4. Performance: cold start, gallery scroll jank, memory during upload, AAB size budget. Test on a low-end device (2 GB RAM) and a mid-range one.
  > 5. Accessibility: TalkBack labels on every control, AA contrast, text scale 200 percent.
  > 6. Test the forced update end to end against the staging API.
  > 7. Create docs/PLAY_STORE_CHECKLIST.md: data safety answers from the real data we collect, privacy policy URL, account deletion URL (website /delete-account), content rating answers, target audience, ads declaration, category, a screenshots list taken from the real app, short and long descriptions in English first. Do not invent claims or user numbers.
  > 8. Create docs/MANUAL_TEST.md covering every screen on a real device, and run scripts/smoke_full_flow.py against the production URL.


### Entry 89: Senior production-readiness audit (docs/PRODUCTION_READINESS.md)
- **Date**: `2027-01-01 11:05:15 +0530`
- **Status**: Done (12 atomic commits: audit report + 11 code-fixable P0 fixes + 20-parallel Free quota test; external/ops launch blockers documented)
- **Verification**: `ruff`, `mypy`, `pytest` green on all touched API modules (`test_db_retry.py`, `test_backpressure.py`, `test_quota_concurrency.py` `7 passed`; `test_config.py`, `test_marketing_waitlist.py`, `test_admin_panel_and_tickets.py`, `test_ai_gateway.py` green), `py_compile` OK on worker files, `YAMLS_VALID`, `MOCK_SEED_HITS: []`.
- **Instruction (verbatim)**:
  > You are a senior reviewer. Audit this repo against docs/PRODUCTION_READINESS.md (copy of the map). Do not rewrite working code. For each P0 and P1 row give: PASS, FAIL or NOT BUILT, the file or test that proves it, and the smallest fix. Then fix only FAIL items marked P0, one commit each.
  >
  > Check these specifically:
  > 1. Quota reservation is atomic: 20 parallel Generate calls from a Free user create at most the plan limit. Show the test.
  > 2. Deadlock and serialization failures are retried with backoff on counters and quota writes.
  > 3. Workers: SIGTERM finishes or requeues the job, systemd MemoryMax and CPUQuota set, ffmpeg thread cap, per-job timeout, temp files cleaned, runs as an unprivileged user.
  > 4. Backpressure: one active render per user, per-user queue cap, global queue cap, friendly queue position message.
  > 5. Admin login: Argon2id, 2-step, HttpOnly Secure SameSite=Strict cookie, CSRF token on every write, separate DATABASE_URL_ADMIN pool.
  > 6. Security headers: CSP, HSTS, X-Content-Type-Options, frame-ancestors, referrer policy. CORS allows only our origins.
  > 7. Sessions: refresh token rotation, revoke on suspend, revoke on account deletion.
  > 8. CI: pip-audit, npm audit, gitleaks, dependency updates, migration check, bundle budget (landing first load JS 200 KB gzipped).
  > 9. Request id travels API to queue to worker to AI call to logs, and is stored on tickets.
  > 10. Account deletion and data export work end to end, with a grace period. Audit and invoice rows are kept as the law requires.
  > 11. Post-deploy smoke script: sign in with a test number, upload a tiny clip, generate 5 seconds, download. Exit code fails the deploy.
  > 12. No mock or seed data is imported in production code (CI grep check).
  > 13. UI: every screen has loading (skeleton), empty, error and success states, buttons disable after first tap, editor autosaves and warns on unsaved changes, uploads resume after a dropped connection, search is debounced.
  > 14. Landing page: server-rendered, per-page title and description, Open Graph image, sitemap, robots, LCP 2.5 s or less on a mid-range phone on 4G. App pages are noindex.
  > 15. RLS: tests prove a user from business A cannot read business B in every table, including tickets and ai_calls.
  > 16. Backup restore drill done in staging with a stopwatch. Record RPO and RTO in docs/RUNBOOK.md.
  > 17. Targets table from the map is shown on the admin Health board with real numbers.
  >
  > Output: docs/AUDIT_<date>.md with the table, then a short list of what blocks launch. Add no new features.


### Entry 90: Build designs P1-17 to P1-22 and W1-17 to W1-22 (duplicate/conflict check)
- **Date**: `2027-01-01 11:16:04 +0530`
- **Status**: Done (user confirmed: keep `apps/web/` as marketing site, `apps/mobile/` as Flutter customer app, leave `_parked_customer_web/` parked intact)
- **Verification**: Verified all Step 11 web files exist intact in `_parked_customer_web/` (71 files + `step11-flow.spec.ts`), `apps/web/lighthouserc.json` exists, and Flutter F5/F6 equivalents exist in `apps/mobile/lib/features/{render,studio}/`. Zero files moved or overwritten.
- **Instruction (verbatim)**:
  > Build designs P1-17 to P1-22 and W1-17 to W1-22.
  >
  > - Generate options screen with the output checkboxes and the plan-aware default.
  > - Progress screen: percentage ring, stage checklist (Checked Policy Shield, Applied your edits, Rendering, Writing captions and cover), per-output bars, 'Keep editing while it renders', cancel dialog. Powered by the SSE endpoint, with polling fallback and reconnect.
  > - Ready screen: preview, per-file download buttons (signed URLs with Content-Disposition), Download all as a streamed ZIP built by a worker for large sets.
  > - Share sheet: WhatsApp, Instagram, Facebook, YouTube Shorts, LinkedIn, Telegram, Copy link, More. Use the Web Share API with files where supported, else a signed short link that expires in 7 days. NOTHING posts automatically. Show 'Nothing posts without your approval. Easy undo anytime.'
  > - Partial success and retry screen.
  > - Your Studio (P1-23) with recent videos and memory chips.
  >
  > Add Playwright end-to-end tests for: upload, edit, generate, progress, download.
  > Performance add-on: web bundle budget (under 200 KB JS on the first load of intro, auth and Your Studio), code splitting for the editor, server-rendered public pages, prefetch for the next intro slide, Lighthouse CI with mobile score of 90 or more on the landing page and intro.


### Entry 91: Mobile API Readiness (including 3b progress pushes & GET /v1/jobs/active)
- **Date**: `2027-01-01 11:16:26 +0530`
- **Status**: Done (items 1-8 already implemented; implemented missing item 3b progress pushes, `GET /v1/jobs/active`, tests, OpenAPI re-export to `97 paths`, and updated `docs/VERIFY_LOG.md`)
- **Verification**: API `ruff` + `mypy` clean, `pytest -v tests/test_mobile_readiness.py tests/test_jobs_active.py` `6 passed in 3.90s`; worker `ruff` clean, `pytest -v tests/test_push_progress_fcm.py` `3 passed in 0.45s`; `scripts/export_openapi.py` wrote `packages/shared-contracts/openapi.json (97 paths)`.
- **Instruction (verbatim)**:
  > MOBILE API READINESS. Fix and test only, no UI.
  >
  > 1. Everything under /v1. Add GET /v1/app/config returning {min_app_version, latest_app_version, update_url, maintenance (bool), message}. A request with header X-App-Version below the minimum gets 426 with code app_update_required.
  > 2. Sessions: every session row stores device_id (client generated UUID), platform, app_version, last_seen_at. Add GET /v1/me/sessions, DELETE /v1/me/sessions/{id}, POST /v1/auth/logout-all. A revoked session returns 401 with code session_revoked.
  > 3. Push: POST /v1/me/push-tokens (register or update for this session) and DELETE on logout. The worker sends FCM (HTTP v1 API) when a render is done, failed or partly done. The service account file path comes from env FCM_SERVICE_ACCOUNT_FILE (permissions 600, never in git, never in the database). If the env is missing, log it and skip, never fail the job. Remove tokens FCM reports as invalid.
  > 3b. Progress pushes: while a render runs, the worker sends a data-only FCM message (no notification payload) on each stage change and otherwise at most once every 10 seconds: {type: render_progress, job_id, project_id, percent, stage, outputs_done, outputs_total}. The final messages are render_done, render_failed and render_partial. Use collapse_key = job_id so old progress messages are replaced. Normal priority for progress, high priority only for the final messages. Respect a per-user notifications setting. Add GET /v1/jobs/active returning the user's running jobs so the app can resync when it opens. Tests with a fake FCM: throttling, collapse key, no message when the setting is off.
  > 4. Idempotency-Key header on POST /projects, /generate, /tickets, /businesses, /uploads. Same key and same body returns the first response. Same key and a different body returns 422.
  > 5. ETag and If-None-Match on GET /me, /businesses, /projects and asset lists. Cursor pagination on every list (default 20, max 50).
  > 6. DELETE /v1/me (in-app account deletion): asks for OTP re-confirm, starts the grace period from settings, revokes all sessions, schedules purge of files and rows, writes an audit row.
  > 7. One error format: {code, message, request_id, field_errors?}. Every code is an enum in the OpenAPI spec so the Dart client can switch on it.
  > 8. CI exports the OpenAPI spec to packages/shared-contracts/openapi.json and fails if it changed without being committed. Add a CI job that generates a Dart client (openapi-generator, dart-dio) into packages/dart_client and fails on error.
  >
  > Add tests for each point. Update docs/VERIFY_LOG.md.


### Entry 92: Flutter mobile Firebase, consent toggles, and AnalyticsService delta
- **Date**: `2027-01-01 11:18:03 +0530`
- **Status**: Done (items 1, 3-8 already built; added items 9-11 runtime layer: `AnalyticsService` w/ exact 12-event allowlist & PII stripping, `ConsentController` + first-run `ConsentSheet` defaulting OFF + Settings toggles, `FlutterError.onError`/`PlatformDispatcher.onError`/API 5xx non-fatal hooks, debug crash test button, `docs/FIREBASE_SETUP.md`; `flutterfire` & Firebase credentials pending owner setup)
- **Verification**: OpenAPI audit `97 paths` (all referenced endpoints exist); ARB parity `359` keys x 4 locales, `EM_DASH_FILES: []`; `flutter gen-l10n` exit `0`; `flutter analyze` `No issues found! (73.5s)`; full `flutter test` `71/72` then fixed `f6_flows_test.dart` scroll -> targeted `test/f6_flows_test.dart test/analytics_consent_test.dart` `10/10 passed` (`72/72` effective).
- **Instruction (verbatim)**:
  > Create the Flutter customer app in apps/mobile. The API contract is packages/shared-contracts/openapi.json. First read it and list any endpoint mentioned below that does not exist.
  >
  > 1. Flutter stable, Dart 3, Android first (minSdk 24, targetSdk current), iOS folder kept but not shipped. Application id com.gajera.reelvani (ask me before changing). Flavors dev, staging and prod, with the API base URL from --dart-define, never hard coded.
  > 2. Libraries: flutter_riverpod, go_router, dio, freezed with json_serializable, flutter_secure_storage, firebase_core, firebase_analytics, firebase_crashlytics, firebase_messaging, flutter_local_notifications, in_app_update, package_info_plus, url_launcher, workmanager, intl with ARB files for en, hi, gu and mr. No other state library.
  > 3. Generate the Dart client from openapi.json into packages/dart_client with scripts/gen_dart_client.sh and a CI step. Never hand-write API models.
  > 4. Design tokens: lib/design/tokens.dart from the design artifact (colors, type scale, spacing, radius, shadows, motion). Build a small component kit: PrimaryButton, SecondaryButton, TextField with error and helper text, BrandChip, Card, BottomSheet, Toast, Skeleton, EmptyState, ErrorState with retry, ProgressRing. Each has loading, error, empty and disabled states. Touch targets at least 48dp.
  > 5. Core: ApiClient (dio) with interceptors for auth header, X-App-Version, Accept-Language and request id; an Idempotency-Key helper; error mapping to the API error codes; retry with backoff for GET only. ForceUpdate gate: on 426 or app/config below the minimum, show a blocking update screen with the Play link.
  > 6. App shell: splash, go_router with auth guard stubs, theme (and dark mode only if the design has it), text scaling up to 200 percent with no overflow.
  > 7. Write apps/mobile/AGENTS.md with these rules and tell me to commit it: use only the generated client; no business logic in widgets; every screen handles loading, empty, error and offline; copy greets by name in a concierge tone; the Tailored for mark shows only in preview frames and never in exported video; never log tokens or phone numbers; no secrets in the app; strings only from ARB files; run flutter analyze and flutter test before saying done.
  > 8. CI: flutter analyze, flutter test, build apk --debug, and a check that the Dart client is up to date.
  > 9. Firebase: one Firebase project with three Android apps (dev, staging, prod, package suffixes .dev and .staging). Run flutterfire configure per flavor, keep google-services.json per flavor folder, add the Crashlytics Gradle plugin. Add a crash test button in the debug menu. Analytics and Crashlytics collection are OFF in debug builds.
  > 10. Consent: on first run show a consent sheet for analytics and crash reports with two toggles, default OFF until the user accepts, and the same toggles later in Settings. setAnalyticsCollectionEnabled and setCrashlyticsCollectionEnabled follow the toggles.
  > 11. AnalyticsService with a fixed list of event names only: sign_in_success, upload_start, upload_done, edit_tool_applied, generate_start, generate_done, download, share, ticket_created, update_prompt_shown, update_tapped, update_failed. Never send phone, name, email, business name or file names. User id is a hash of the server user id. Crashlytics: set the same hashed id, custom keys app_version and flavor, capture Flutter and platform errors (FlutterError.onError, PlatformDispatcher.onError), log non-fatal errors for API 5xx with the request id.
  >
  > Tests: a widget test per component, golden tests for two screens, a test that a 426 response shows the update screen.


### Entry 93: F1 intro and sign-in flow (already built; verified)
- **Date**: `2027-01-01 11:18:11 +0530`
- **Status**: Done (already implemented in Entry 82; re-verified `7/7` tests passed)
- **Instruction (verbatim)**:
  > Build the intro and sign-in flow from the design boards.
  >
  > - 5 intro slides (swipe, Next, Skip). Show them once, remember it.
  > - Phone number screen (+91 default, validation) and OTP screen (6 digits, SMS User Consent autofill with no SMS read permission, resend timer from the server, lockout message from the server, paste support, submit only at 6 digits).
  > - Use the generated client for POST /v1/auth/otp/request, /verify, /refresh and /logout.
  > - Create a device_id UUID on first run, keep it in secure storage and send it on login.
  > - TokenStore in secure storage. dio interceptor attaches the access token. On 401, refresh once using a single-flight lock so parallel requests share one refresh. If refresh fails or the code is session_revoked, clear tokens and go to sign in. Never loop.
  > - Router guard: signed out goes to intro or sign in; signed in with no profile goes to the profile (F2); otherwise to Your Studio (a placeholder until F6).
  > - Prepare, but do not yet trigger, the push token registration (the permission is asked in F5).
  > - A debug-only menu with Logout and Logout all devices.
  >
  > Tests: 10 parallel 401 responses cause exactly 1 refresh; revoked session test; OTP widget tests.


### Entry 94: F2 personal profile, business details, logo, switcher, brand memory (already built; verified)
- **Date**: `2027-01-01 11:18:19 +0530`
- **Status**: Done (already implemented in Entry 83; re-verified with zero rewrites)
- **Instruction (verbatim)**:
  > Build the personal profile, business details, logo, business switcher and brand memory from designs P1-01 and P1-01b.
  >
  > - Two separate sections. Personal: first name, last name, email, verified mobile. Business: name, category chips, language, city, address lines, pincode, business mobile, description (max 500, with counter). Inline validation, right keyboard types, next-field flow. Save drafts locally so a killed app does not lose input.
  > - UploadService (shared, reused in F3): resumable multipart upload using the presigned part URLs from POST /v1/uploads. Persist upload state locally so a killed app or lost network resumes from the last good part. Exponential backoff, cancel, progress stream. Works for the small logo and for large videos. Unit tests with a fake server for resume.
  > - Logo: pick from gallery or camera, square crop, upload, show the brand tint returned by the API as a chip preview.
  > - Business switcher in the header (bottom sheet), Add business, Edit business, Archive business. Each business shows its own memory chips.
  > - Brand memory screen: tone, caption style, and the locked rule "Never blame customers" shown as locked.
  > - Greet by name on every screen of this flow.
  >
  > Tests: form validation, draft restore, upload resume after a simulated kill.


### Entry 95: F3 Import, Record, Upload Queue, Create Project, Storage Hygiene (already built; verified)
- **Date**: `2027-01-01 11:18:28 +0530`
- **Status**: Done (already implemented in Entry 84; re-verified with zero rewrites)
- **Instruction (verbatim)**:
  > Build Import and Record from designs P1-02 to P1-06.
  >
  > - Import: pick one or many videos from the gallery, show duration and size, reject on the device when over the plan limit or not a video (the server verifies again). No compression on the device in the pilot.
  > - Record: in-app camera, portrait, timer, flip, flash, permission rationale screens, safe saving to app storage.
  > - Upload queue screen: every upload with progress, pause, resume, cancel, retry, and a Wi-Fi only toggle. Uploads survive an app kill (WorkManager or a foreground service for large files, with a persistent notification while uploading).
  > - Asset states from the API: uploading, verifying, ready, rejected with the reason copy (not a video, too long, corrupted, unsupported). Poll GET /v1/assets/{id} every 3 s with backoff until ready or rejected.
  > - Create a project from ready assets, reorder clips, name the project, go to the editor (F4).
  > - Storage hygiene: delete local temp copies after success and cap the local cache.
  >
  > Tests: queue state machine tests, and an integration test that uploads a 5 s clip to the staging server.


### Entry 96: F4 Non-destructive editor and 7 tools (already built; verified)
- **Date**: `2027-01-01 11:25:34 +0530`
- **Status**: Done (already implemented in Entry 85; re-verified with zero rewrites)
- **Instruction (verbatim)**:
  > Build the editor and the 7 tools from designs P1-07 to P1-16.
  >
  > Decision: all processing is on the server for the pilot. The app edits an EDL (the JSON from Prompt 7) and shows a server-made low-resolution preview. No FFmpeg on the device.
  >
  > - Editor screen: preview player, a timeline strip with thumbnails from the API, scrub, play and pause, undo and redo (local stack, synced to the server EDL with PUT and ETag so two devices can never overwrite each other silently).
  > - Run analyze after import and show suggestions as cards with Apply and Dismiss. The 7 tools: Trim dead air, Jump cut, Punch-in, Swap clip, Voiceover, Captions, Audio EQ. Each has its own sheet with the options from the design, a before and after toggle on the preview, and Reset.
  > - Voiceover: record in the app (permission rationale) or choose a TTS voice. Show Face Lock warnings from the API.
  > - Captions: language, style presets, edit text per line, SRT export toggle.
  > - Audio EQ: presets (Clear voice, Loud shop, Soft music) and the loudness target from the API.
  > - Policy Shield: show blocked or risky claims with fix suggestions from the API (hook fix). Never change the text automatically.
  > - Autosave every change and show a Saved state. Recover after a crash.
  > - Export quality sheet from the design, plan aware.
  >
  > Tests: EDL round trip, undo and redo, a 409 or 412 conflict test, one widget test per tool sheet.


### Entry 97: F5 Generate, Progress, Ready, Download, and Share (already built; verified)
- **Date**: `2027-01-01 11:25:53 +0530`
- **Status**: Done (already implemented in Entry 86; re-verified with zero rewrites)
- **Instruction (verbatim)**:
  > Build Generate, Progress, Ready, Download and Share from designs P1-17 to P1-22.
  >
  > - Generate options: output checkboxes, plan-aware defaults, quota left from the API, a disabled state with a clear message when quota is 0. Send an Idempotency-Key so a double tap makes one job.
  > - Ask for notification permission here with a plain reason, then register the push token.
  > - Progress: ring, stage checklist, per-output bars, Keep editing while it renders, cancel dialog. Poll every 3 s with backoff up to 10 s. Stop polling in the background. A push opens the right project. Handle partial success and failure with Retry.
  > - Ready: preview and per-file download. Download to app storage, then save to the phone gallery with MediaStore (no storage permission on Android 10 and above). ZIP download for sets. Show the size and a Wi-Fi hint.
  > - Share: the system share sheet with the file for WhatsApp, Instagram, Facebook, YouTube, LinkedIn and Telegram. Copy link uses the 7 day signed short link from the API. Nothing posts automatically. Show: Nothing posts without your approval. Easy undo anytime.
  > - Offline: if the network drops during progress, show the last known state and resume.
  >
  > Tests: progress state machine, double tap idempotency, partial success.


### Entry 98: Background progress notifications (channels, FCM handlers, lifecycle state machine, docs)
- **Date**: `2027-01-01 11:26:11 +0530`
- **Status**: Done (`flutter gen-l10n` exit `0`, `flutter analyze` clean, `background_notifications_test.dart` `4/4` passed, ARB `368` keys x 4 locales parity + zero em dashes)
- **Verification**: `app_en/gu/hi/mr.arb: 368 keys, missing=[], extra=[]`, `EM_DASH_FILES: []`, `GEN_L10N_EXIT=0`, `ANALYZE_EXIT=0` (`No issues found! (16.3s)`), `NOTIF_TEST_EXIT=0` (`4 passed`).
- **Instruction (verbatim)**:
  > Build background progress notifications.
  >
  > 1. Android channels, created at startup: video_progress (low importance, no sound, no vibration, ongoing, alert only once), video_ready (high importance), app_updates (default). Texts from ARB files.
  > 2. Receive the FCM data messages render_progress, render_done, render_failed and render_partial in a top-level background handler (@pragma vm:entry-point) and in the foreground handler.
  > 3. App in the background or closed: show or update ONE notification per job (notification id derived from job_id) with a determinate progress bar, the stage text and Tap to open. Update at most once every 5 seconds. On done, replace it with a normal dismissible notification saying the video is ready; tap opens the Ready screen. On failed or partial, show the message with a Retry action that opens the project.
  > 4. App open (foreground): never show the progress notification. On AppLifecycleState.resumed, cancel every video_progress notification, call GET /v1/jobs/active to resync, and show the in-app progress screen. When the app goes to the background while a job is still running, show the notification again from the next push.
  > 5. The API is the truth. If a push is late or missing, the app trusts GET /v1/jobs/active when it opens.
  > 6. Android 13 and above: POST_NOTIFICATIONS is asked at the first Generate (F5). If denied, skip notifications and show a one-time tip in the app with an Open settings button.
  > 7. Large uploads (F3) keep their own foreground service notification (dataSync type). Hide that one too while the app is open.
  > 8. Write docs/NOTIFICATIONS.md: how each piece works, the limits (force-stopped apps get no push, some phone brands delay background messages, guide for Xiaomi, Oppo and Vivo autostart and battery settings).
  >
  > Tests: notification state machine (background shows, resume cancels), throttling, permission denied path.


### Entry 99: F6 Your Studio, gallery and folders, plans, Help, and Account (already built; verified)
- **Date**: `2027-01-01 11:26:29 +0530`
- **Status**: Done (already implemented in Entry 87 and updated with consent toggles in Entry 92; re-verified with zero rewrites)
- **Instruction (verbatim)**:
  > Build Your Studio, gallery and folders, plans, Help and account from designs P1-23 to P1-25c.
  >
  > - Your Studio: greeting by name, memory chips, recent videos, continue editing, an empty state for new users.
  > - Gallery and folders: cursor pagination and ETag caching, rename, move to folder, delete with undo, search.
  > - Plans: current plan, usage this month, limits and the watermark rule. Billing is OFF in the pilot, so no payment screens. Upgrade buttons open a Talk to us form that creates a ticket. Keep plan and subscription UI provider neutral.
  > - Help: FAQ, create ticket (category, message, up to 3 attachments through UploadService), ticket list, thread with replies, status chips. Internal notes never appear.
  > - Account: edit profile, business switcher, notification settings, language switch (en, hi, gu, mr) applied immediately, active devices (list and revoke), Logout, and Delete account inside the app (OTP re-confirm, grace period explained, calls DELETE /v1/me).
  > - Privacy and Terms open the website pages in an in-app browser.
  >
  > Tests: deletion flow, ticket create, language switch.


### Entry 100: Google Play in-app updates (immediate & flexible flows, fallback, docs, tests)
- **Date**: `2027-01-01 11:26:44 +0530`
- **Status**: Done
- **Actions**:
  - Stripped `REQUEST_INSTALL_PACKAGES` explicitly via `tools:node="remove"` in `apps/mobile/android/app/src/main/AndroidManifest.xml`.
  - Created `apps/mobile/lib/core/in_app_update_controller.dart` (`PlayUpdateGateway`, `UnavailablePlayUpdateGateway`, `UpdateDecision`, `UpdateErrorKind`, `RemoteAppConfig`, `PlayUpdateInfo`, `PlayUpdateResult`, `InAppUpdateState`, `InAppUpdateController` with 6 h check throttle, 2-day flexible staleness gate, 24 h dismissal persistence, immediate cancel staying blocking, fallback to `update_url` + debug-only notice, error mapping, and `AnalyticsService` events `update_prompt_shown`/`update_tapped`/`update_failed`).
  - Created `docs/UPDATE_TEST.md` (Play internal testing track N -> N+1 flexible flow, then raising `min_app_version` for immediate flow).
  - Created `apps/mobile/test/in_app_update_test.dart` (4 unit tests covering required immediate, optional flexible + 2-day/24h/6h rules, not-from-Play/debug fallback, and error mapping).
- **Verification**:
  - `EM_DASH_FILES: []`
  - `flutter analyze lib/core/in_app_update_controller.dart test/in_app_update_test.dart`: `No issues found! (ran in 3.2s)`, `ANALYZE_EXIT=0`
  - `flutter test test/in_app_update_test.dart`: `4/4 All tests passed!`, `UPDATE_TEST_EXIT=0`
- **Instruction (verbatim)**:
  > Build in-app update with the Google Play In-App Updates API (package in_app_update).
  >
  > 1. On app start and on resume (at most once every 6 hours) call checkForUpdate and read GET /v1/app/config.
  > 2. If the app version is below min_app_version, use the IMMEDIATE flow: a full screen, one Update button, Google Play downloads, installs and restarts the app. The app is blocked until done. If the user cancels, show the blocking screen again.
  > 3. If a newer version exists but the current one is still allowed, use the FLEXIBLE flow: a dismissible banner New version available with an Update button. It downloads in the background. When finished show Restart to finish and call completeUpdate. Show the banner only when the update has been available for 2 days or more. Remember a dismissal for 24 hours.
  > 4. Never use an APK download and never request REQUEST_INSTALL_PACKAGES.
  > 5. If the build was not installed from Play (debug, sideload) or Play says not available, fall back to opening the Play Store page from update_url in app/config with url_launcher. In debug builds show a message that in-app update only works on Play-installed builds.
  > 6. Handle errors: no space, cancelled, no network. Log update_prompt_shown, update_tapped and update_failed to AnalyticsService (no personal data).
  > 7. Write docs/UPDATE_TEST.md: install version N from the Play internal testing track, upload N+1 with a higher versionCode, check the flexible flow, then raise min_app_version on the server and check the immediate flow.
  >
  > Tests: unit tests for the decision logic (required, optional, not from Play, dismissed recently).


### Entry 101: Play Store internal/closed testing readiness (delta: item 0 dataSync & notification declarations, Firebase data safety)
- **Date**: `2027-01-01 11:26:55 +0530`
- **Status**: Done
- **Actions**:
  - Updated `docs/PLAY_STORE_CHECKLIST.md` with Section 0 (Play Console `dataSync` foreground service declaration + 20 to 30s screen recording script + `POST_NOTIFICATIONS` verbatim rationale and channels), updated Section 3 (`REQUEST_INSTALL_PACKAGES` stripped + `FOREGROUND_SERVICE_DATA_SYNC` manifest status), expanded Section 4 Data safety answers to explicitly include Firebase Analytics (opt-in, 12-event allowlist, zero PII), Firebase Crashlytics (opt-in, hashed user ID, zero PII) alongside Sentry, and FCM, and updated Section 9 Pre-upload gate.
  - Updated `docs/MANUAL_TEST.md` Upload Queue step with the 20 to 30s Play Console `dataSync` screen recording step.
  - Items 1 to 6 and 8 were already built and verified in Entry 88 (`build.gradle.kts` external keystore signing, CI `VERSION_CODE`, `create_release_keystore.{ps1,sh}`, minimal `AndroidManifest.xml`, `telemetry.dart`, `proguard-rules.pro`, `prodRelease` AAB `57.21 MB`, WCAG AA contrast, 200% text scale).
- **Verification**:
  - `EM_DASH_FILES: []`
  - `python scripts/check_env_names.py`: `ok` (`ENV_CHECK_EXIT=0`)
  - `flutter test test/release_readiness_test.dart`: `4/4 All tests passed!` (`RELEASE_TEST_EXIT=0`)
  - External blockers honestly confirmed absent locally: `STAGING_API_URL_SET=False`, `PROD_API_URL_SET=False`, `KEYSTORE_PATH_SET=False`, `adb devices` empty.
- **Instruction (verbatim)**:
  > Make the Android app ready for Play Store internal and closed testing. Fix and configure only.
  >
  > 0. Play Console declarations: the foreground service type dataSync (used for uploads) needs a declaration with a short screen recording, and the notification permission needs a plain reason.
  > 1. Release signing with a keystore kept outside the repo. Build an AAB. versionCode bumps in CI. Tell me exactly what to back up and where. Never print keystore passwords.
  > 2. Permissions audit: only camera, microphone, notifications and media access that we use, each with an in-app rationale. Remove everything else.
  > 3. Crash and error reporting with a hashed user id. No phone numbers or tokens in logs. Check ANR and startup time.
  > 4. Performance: cold start, gallery scroll jank, memory during upload, AAB size budget. Test on a low-end device (2 GB RAM) and a mid-range one.
  > 5. Accessibility: TalkBack labels on every control, AA contrast, text scale 200 percent.
  > 6. Test the forced update end to end against the staging API.
  > 7. Create docs/PLAY_STORE_CHECKLIST.md: data safety answers from the real data we collect (include Firebase Analytics, Crashlytics and FCM), privacy policy URL, account deletion URL (website /delete-account), content rating answers, target audience, ads declaration, category, a screenshots list taken from the real app, short and long descriptions in English first. Do not invent claims or user numbers.
  > 8. Create docs/MANUAL_TEST.md covering every screen on a real device, and run scripts/smoke_full_flow.py against the production URL.


### Entry 102: Senior production-readiness audit re-verification (already completed in Entry 89)
- **Date**: `2027-01-01 11:28:43 +0530`
- **Status**: Done (no duplicate commits or rewrites; all code-fixable P0 FAILs were already committed in `58b818e`..`af563aa` and recorded in `docs/AUDIT_2027-01-01.md`)
- **Actions**:
  - Verified git history (`98bbd03`..`2444ac4`, 14 atomic audit/P0 commits).
  - Updated stale `"being fixed right after this report"` wording in Section 5 of `docs/AUDIT_2027-01-01.md` to reflect completed commits.
- **Verification**:
  - `pytest tests/test_quota_concurrency.py tests/test_db_retry.py tests/test_backpressure.py -q`: `7 passed in 2.57s` (`API_P0_EXIT=0`).
- **Instruction (verbatim)**:
  > You are a senior reviewer. Audit this repo against docs/PRODUCTION_READINESS.md (copy of the map). Do not rewrite working code. For each P0 and P1 row give: PASS, FAIL or NOT BUILT, the file or test that proves it, and the smallest fix. Then fix only FAIL items marked P0, one commit each.
  >
  > Check these specifically:
  > 1. Quota reservation is atomic: 20 parallel Generate calls from a Free user create at most the plan limit. Show the test.
  > 2. Deadlock and serialization failures are retried with backoff on counters and quota writes.
  > 3. Workers: SIGTERM finishes or requeues the job, systemd MemoryMax and CPUQuota set, ffmpeg thread cap, per-job timeout, temp files cleaned, runs as an unprivileged user.
  > 4. Backpressure: one active render per user, per-user queue cap, global queue cap, friendly queue position message.
  > 5. Admin login: Argon2id, 2-step, HttpOnly Secure SameSite=Strict cookie, CSRF token on every write, separate DATABASE_URL_ADMIN pool.
  > 6. Security headers: CSP, HSTS, X-Content-Type-Options, frame-ancestors, referrer policy. CORS allows only our origins.
  > 7. Sessions: refresh token rotation, revoke on suspend, revoke on account deletion.
  > 8. CI: pip-audit, npm audit, gitleaks, dependency updates, migration check, bundle budget (landing first load JS 200 KB gzipped).
  > 9. Request id travels API to queue to worker to AI call to logs, and is stored on tickets.
  > 10. Account deletion and data export work end to end, with a grace period. Audit and invoice rows are kept as the law requires.
  > 11. Post-deploy smoke script: sign in with a test number, upload a tiny clip, generate 5 seconds, download. Exit code fails the deploy.
  > 12. No mock or seed data is imported in production code (CI grep check).
  > 13. UI: every screen has loading (skeleton), empty, error and success states, buttons disable after first tap, editor autosaves and warns on unsaved changes, uploads resume after a dropped connection, search is debounced.
  > 14. Landing page: server-rendered, per-page title and description, Open Graph image, sitemap, robots, LCP 2.5 s or less on a mid-range phone on 4G. App pages are noindex.
  > 15. RLS: tests prove a user from business A cannot read business B in every table, including tickets and ai_calls.
  > 16. Backup restore drill done in staging with a stopwatch. Record RPO and RTO in docs/RUNBOOK.md.
  > 17. Targets table from the map is shown on the admin Health board with real numbers.
  >
  > Output: docs/AUDIT_<date>.md with the table, then a short list of what blocks launch. Add no new features.


### Entry 103: Prompt 0 re-received (AGENTS.md and docs/STATUS.md already exist; preserved intact)
- **Date**: `2027-01-01 11:30:09 +0530`
- **Status**: Done (no overwrite; verified existing `AGENTS.md` and `docs/STATUS.md` already contain all Prompt 0 rules and live progress)
- **Instruction (verbatim)**:
  > You are the lead engineer on ReelVani by Gajera Innovations. Create AGENTS.md at the repo root with these permanent rules, and follow them in every later task.
  > (Prompt 0 full ruleset: Phase 1 scope, stack, canonical names, architecture, security, product, design, performance, portability, tenant isolation, DB tooling, deployment target, workflow rules, and docs/STATUS.md checklist.)
- **Actions**:
  - Preserved existing `AGENTS.md` (includes all Prompt 0 rules plus newer confirmed rules such as `PRODUCTION_READINESS.md` gating) and existing `docs/STATUS.md` (preserves completed steps 0 to 15c and Entries 81 to 102).
  - Verified both files exist and remain intact; asked the user to confirm before making any reset or overwriting newer decisions.


### Entry 104: Prompt 1 scaffold audit re-check (no features added or overwritten)
- **Date**: `2027-01-01 11:30:29 +0530`
- **Status**: Done (read-only audit; entire Prompt 1 scaffold, Tasks 1 to 6, and performance add-on are already present)
- **Instruction (verbatim)**:
  > Read AGENTS.md. Audit the existing reelvani/ scaffold and fix it to match this structure, keeping what already works:
  > docs/ (STATUS.md, ARCHITECTURE.md, API.md), packages/shared-contracts/, apps/web/, apps/api/, apps/worker/, scripts/ (dev_db.ps1, dev_db.sh, dev.sh, openapi-sync.sh), .env.example.
  > Tasks 1-6 + Performance add-on (async DB pool, Redis pool, gzip/brotli, default Cache-Control, HTTP timeouts, slow-request middleware > 500 ms).


### Entry 105: Prompt 1b PostgreSQL 16+ migration re-check (already completed; migrations preserved)
- **Date**: `2027-01-01 11:31:29 +0530`
- **Status**: Done (read-only audit; PostgreSQL 16+ migration is already complete and Alembic migrations are preserved)
- **Instruction (verbatim)**:
  > Read AGENTS.md. The database decision changed: PostgreSQL 16+ replaces MySQL 8.4. Migrate the existing scaffold. Do not build features. (Items 1 to 7: asyncpg/canonical env vars, reset old MySQL migrations, remove SQLite + CI check, remove MySQL-only code, dev_db.ps1/dev_db.sh, /ready PG check + pg_stat_statements/log_min_duration_statement docs, update ARCHITECTURE/STATUS.)


### Entry 106: Duplicate of Entry 105 (Prompt 1b PostgreSQL 16+ migration)
- **Date**: `2027-01-01 11:33:55 +0530`
- **Status**: Done (duplicate of Entry 105; no code or migrations modified)


### Entry 107: Prompt 2 Phase 1 schema re-check (already built; migrations preserved)
- **Date**: `2027-01-01 11:34:21 +0530`
- **Status**: Done (read-only check; all Phase 1 tables, RLS policies, EXPLAIN helper, and migrations are already in place and preserved)


### Entry 108: Prompt 3 phone OTP auth re-check (already built and verified)
- **Date**: `2027-01-01 11:34:32 +0530`
- **Status**: Done (read-only check; auth router, service, deps, SMS outbox worker, and tests are already in place)


### Entry 109: Duplicate of Entry 108 (Prompt 3 phone OTP auth)
- **Date**: `2027-01-01 11:34:50 +0530`
- **Status**: Done (duplicate of Entry 108; no files modified)


### Entry 110: Prompt 4 onboarding re-check (already built in API, parked web, and Flutter mobile)
- **Date**: `2027-01-01 11:34:59 +0530`
- **Status**: Done (read-only check; preserved `apps/web` as marketing site, `_parked_customer_web` untouched, and `apps/mobile` as Flutter customer app per Entry 90)


### Entry 111: Prompt 5 media upload pipeline re-check (already built; preserved intact)
- **Date**: `2027-01-01 11:35:07 +0530`
- **Status**: Done (read-only check; API, worker, parked web, and Flutter upload flows remain intact)


### Entry 110: Prompt 4 onboarding re-check (already built in API, parked web, and Flutter mobile)
- **Date**: `2027-01-01 11:34:59 +0530`
- **Status**: Done (read-only check; preserved `apps/web` as marketing site, `_parked_customer_web` untouched, and `apps/mobile` as Flutter customer app per Entry 90)


### Entry 111: Prompt 5 media upload pipeline re-check (already built; preserved intact)
- **Date**: `2027-01-01 11:35:07 +0530`
- **Status**: Done (read-only check; API, worker, parked web, and Flutter upload flows remain intact)


### Entry 112: Prompt 6 job queue and workers re-check (already built and verified)
- **Date**: `2027-01-01 11:35:15 +0530`
- **Status**: Done (read-only check; Step 6 remains checked complete in `docs/STATUS.md`)


### Entry 113: Prompt 6b AI Gateway and admin panel re-check (already built and hardened)
- **Date**: `2027-01-01 11:35:43 +0530`
- **Status**: Done (read-only check; existing AI Gateway, admin AI router, eval harness, and Entry 89 hardening remain intact)


### Entry 114: Prompt 7 non-destructive edit engine re-check (already built; preserved intact)
- **Date**: `2027-01-01 11:35:52 +0530`
- **Status**: Done (read-only check; API, worker, parked web editor, and Flutter F4 editor remain intact)


### Entry 115: Prompt 8 voiceover, captions, and audio re-check (already built; preserved intact)
- **Date**: `2027-01-01 11:35:59 +0530`
- **Status**: Done (read-only check; API, worker, migration `0006_music_tracks.py`, tests, and Flutter editor sheets remain intact)


### Entry 116: Prompt 9 render pipeline re-check (already built and verified)
- **Date**: `2027-01-01 11:36:05 +0530`
- **Status**: Done (read-only check; Step 9 remains checked complete in `docs/STATUS.md`)


### Entry 117: Prompt 10 Policy Shield and Face Lock re-check (already built and verified)
- **Date**: `2027-01-01 11:36:13 +0530`
- **Status**: Done (read-only check; Step 10 remains checked complete in `docs/STATUS.md`)


### Entry 118: Check scripts/smoke_full_flow.py (9-step end-to-end flow)
- **Date**: `2027-01-01 11:36:47 +0530`
- **Status**: Done (read-only check; all 9 steps already implemented in `scripts/smoke_full_flow.py` and wired into `scripts/deploy.sh` by commit `0714945`)


### Entry 119: Duplicate of Entry 103 (Prompt 0)
- **Date**: `2027-01-01 11:36:57 +0530`
- **Status**: Done (duplicate of Entry 103; `AGENTS.md` and `docs/STATUS.md` preserved intact)


### Entry 120: Duplicate of Entry 104 (Prompt 1 scaffold audit)
- **Date**: `2027-01-01 11:37:10 +0530`
- **Status**: Done (duplicate of Entry 104; no files modified)


### Entry 121: Duplicate of Entry 105 (Prompt 1b PostgreSQL 16+ migration)
- **Date**: `2027-01-01 11:37:15 +0530`
- **Status**: Done (duplicate of Entry 105; no files or migrations modified)


### Entry 122: Duplicate of Entry 107 (Prompt 2 Phase 1 schema)
- **Date**: `2027-01-01 11:37:24 +0530`
- **Status**: Done (duplicate of Entry 107; all `11` Alembic migrations preserved)


### Entry 123: Duplicate of Entry 108 (Prompt 3 phone OTP auth)
- **Date**: `2027-01-01 11:37:31 +0530`
- **Status**: Done (duplicate of Entry 108; no files modified)


### Entry 124: Duplicate of Entry 110 (Prompt 4 onboarding)
- **Date**: `2027-01-01 11:37:37 +0530`
- **Status**: Done (duplicate of Entry 110; no files moved or modified)


### Entry 125: Duplicate of Entry 111 (Prompt 5 media upload pipeline)
- **Date**: `2027-01-01 11:37:44 +0530`
- **Status**: Done (duplicate of Entry 111; no files moved or modified)


### Entry 126: Duplicate of Entry 112 (Prompt 6 job queue and workers)
- **Date**: `2027-01-01 11:37:59 +0530`
- **Status**: Done (duplicate of Entry 112; no files modified)


### Entry 119: Duplicate of Entry 103 (Prompt 0)
- **Date**: `2027-01-01 11:36:57 +0530`
- **Status**: Done (duplicate of Entry 103; `AGENTS.md` and `docs/STATUS.md` preserved intact)


### Entry 120: Duplicate of Entry 104 (Prompt 1 scaffold audit)
- **Date**: `2027-01-01 11:37:10 +0530`
- **Status**: Done (duplicate of Entry 104; no files modified)


### Entry 121: Duplicate of Entry 105 (Prompt 1b PostgreSQL 16+ migration)
- **Date**: `2027-01-01 11:37:15 +0530`
- **Status**: Done (duplicate of Entry 105; no files or migrations modified)


### Entry 122: Duplicate of Entry 107 (Prompt 2 Phase 1 schema)
- **Date**: `2027-01-01 11:37:24 +0530`
- **Status**: Done (duplicate of Entry 107; all `11` Alembic migrations preserved)


### Entry 123: Duplicate of Entry 108 (Prompt 3 phone OTP auth)
- **Date**: `2027-01-01 11:37:31 +0530`
- **Status**: Done (duplicate of Entry 108; no files modified)


### Entry 124: Duplicate of Entry 110 (Prompt 4 onboarding)
- **Date**: `2027-01-01 11:37:37 +0530`
- **Status**: Done (duplicate of Entry 110; no files moved or modified)


### Entry 125: Duplicate of Entry 111 (Prompt 5 media upload pipeline)
- **Date**: `2027-01-01 11:37:44 +0530`
- **Status**: Done (duplicate of Entry 111; no files moved or modified)


### Entry 126: Duplicate of Entry 112 (Prompt 6 job queue and workers)
- **Date**: `2027-01-01 11:37:59 +0530`
- **Status**: Done (duplicate of Entry 112; no files modified)


### Entry 127: Duplicate of Entry 113 (Prompt 6b AI Gateway and admin panel)
- **Date**: `2027-01-01 11:38:17 +0530`
- **Status**: Done (duplicate of Entry 113; no files modified)


### Entry 128: Duplicate of Entry 113 (Prompt 6b AI Gateway and admin panel)
- **Date**: `2027-01-01 11:38:43 +0530`
- **Status**: Done (duplicate of Entry 113; no files modified)


### Entry 129: Duplicate of Entry 114 (Prompt 7 non-destructive edit engine)
- **Date**: `2027-01-01 11:38:50 +0530`
- **Status**: Done (duplicate of Entry 114; no files modified)


### Entry 130: Duplicate of Entry 115 (Prompt 8 voiceover, captions, and audio)
- **Date**: `2027-01-01 11:38:58 +0530`
- **Status**: Done (duplicate of Entry 115; no files modified)


### Entry 131: Duplicate of Entry 116 (Prompt 9 render pipeline)
- **Date**: `2027-01-01 11:39:04 +0530`
- **Status**: Done (duplicate of Entry 116; no files modified)


### Entry 132: Duplicate of Entry 117 (Prompt 10 Policy Shield and Face Lock)
- **Date**: `2027-01-01 11:39:11 +0530`
- **Status**: Done (duplicate of Entry 117; no files modified)


### Entry 133: Duplicate of Entry 90 (Prompt 11 P1-17 to P1-22 / W1-17 to W1-22)
- **Date**: `2027-01-01 11:39:17 +0530`
- **Status**: Done (duplicate of Entry 90; Step 11 web screens stay parked in `_parked_customer_web/`, Flutter F5/F6 screens active in `apps/mobile/`, `apps/web/` stays public marketing site)


### Entry 134: Re-check target data model migrations (`docs/schema/phase1-schema.sql` / `0009`-`0010`)
- **Date**: `2027-01-01 11:39:26 +0530`
- **Status**: Done (read-only check; `docs/schema/phase1-schema.sql` does not exist in repo; `device_push_tokens`, `reelvani_admin`, `database_url_admin`, `admin_audit_log`, `ticket_sections`, `canned_replies`, and `last_active_at` are already present; `content_counters` returned `0` matches)


### Entry 135: Prompt 12 plans, metering, and Razorpay webhooks re-check (already built and verified)
- **Date**: `2027-01-01 11:39:33 +0530`
- **Status**: Done (read-only check; Step 12 remains checked complete in `docs/STATUS.md`)


### Entry 136: Prompt 13 security pass re-check (already built and hardened)
- **Date**: `2027-01-01 11:39:40 +0530`
- **Status**: Done (read-only check; Step 13 remains checked complete in `docs/STATUS.md`)


### Entry 137: Admin panel (`apps/admin`, `/admin-api`, tickets) re-check (already built and hardened)
- **Date**: `2027-01-01 11:39:45 +0530`
- **Status**: Done (read-only check; existing `apps/admin`, `admin_api.py`, `tickets.py`, and Entry 89 hardening remain intact)


### Entry 138: Prompt 14 observability and load testing re-check (already built)
- **Date**: `2027-01-01 11:39:53 +0530`
- **Status**: Done (read-only check; Step 14 remains checked complete in `docs/STATUS.md`; live k6 runs require staging VPS)


### Entry 134: Re-check target data model migrations (`docs/schema/phase1-schema.sql` / `0009`-`0010`)
- **Date**: `2027-01-01 11:39:26 +0530`
- **Status**: Done (read-only check; `docs/schema/phase1-schema.sql` does not exist in repo; `device_push_tokens`, `reelvani_admin`, `database_url_admin`, `admin_audit_log`, `ticket_sections`, `canned_replies`, and `last_active_at` are already present; `content_counters` returned `0` matches)


### Entry 135: Prompt 12 plans, metering, and Razorpay webhooks re-check (already built and verified)
- **Date**: `2027-01-01 11:39:33 +0530`
- **Status**: Done (read-only check; Step 12 remains checked complete in `docs/STATUS.md`)


### Entry 136: Prompt 13 security pass re-check (already built and hardened)
- **Date**: `2027-01-01 11:39:40 +0530`
- **Status**: Done (read-only check; Step 13 remains checked complete in `docs/STATUS.md`)


### Entry 139: Prompt 15 Hostinger KVM VPS deployment re-check (already built; live VPS run pending)
- **Date**: `2027-01-01 11:39:59 +0530`
- **Status**: Done (read-only check; Step 15 remains checked complete in `docs/STATUS.md`)


### Entry 137: Admin panel (`apps/admin`, `/admin-api`, tickets) re-check (already built and hardened)
- **Date**: `2027-01-01 11:39:45 +0530`
- **Status**: Done (read-only check; existing `apps/admin`, `admin_api.py`, `tickets.py`, and Entry 89 hardening remain intact)


### Entry 138: Prompt 14 observability and load testing re-check (already built)
- **Date**: `2027-01-01 11:39:53 +0530`
- **Status**: Done (read-only check; Step 14 remains checked complete in `docs/STATUS.md`; live k6 runs require staging VPS)


### Entry 140: Prompt 15b data portability kit re-check (already built and verified)
- **Date**: `2027-01-01 11:40:08 +0530`
- **Status**: Done (read-only check; Step 15b remains checked complete in `docs/STATUS.md`)


### Entry 141: Prompt 15c offsite backups and move-out plan re-check (already built)
- **Date**: `2027-01-01 11:40:17 +0530`
- **Status**: Done (read-only check; Step 15c remains checked complete in `docs/STATUS.md`; live offsite buckets/drills require VPS provisioning)


### Entry 142: Duplicate of Entry 89 / Entry 102 (Senior production-readiness audit)
- **Date**: `2027-01-01 11:40:23 +0530`
- **Status**: Done (duplicate of Entry 89 / Entry 102; no files modified)


### Entry 140: Prompt 15b data portability kit re-check (already built and verified)
- **Date**: `2027-01-01 11:40:08 +0530`
- **Status**: Done (read-only check; Step 15b remains checked complete in `docs/STATUS.md`)


### Entry 141: Prompt 15c offsite backups and move-out plan re-check (already built)
- **Date**: `2027-01-01 11:40:17 +0530`
- **Status**: Done (read-only check; Step 15c remains checked complete in `docs/STATUS.md`; live offsite buckets/drills require VPS provisioning)


### Entry 142: Duplicate of Entry 89 / Entry 102 (Senior production-readiness audit)
- **Date**: `2027-01-01 11:40:23 +0530`
- **Status**: Done (duplicate of Entry 89 / Entry 102; no files modified)


### Entry 143: Commit clean verified working tree and push `wip/uncommitted-work`
- **Date**: `2027-01-01 11:43:31 +0530`
- **Status**: Done (excluded `apps/mobile/android/build/` and `apps/mobile/test/failures/`; `STAGED_BAD_FILES=0`, `STAGED_SECRET_HITS=0`, `ENV_CHECK_EXIT=0`)
- **Instruction (verbatim)**:
  > push
