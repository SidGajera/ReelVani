# HANDOFF: Reelvani session resume state

Last updated: `2026-12-30 11:48 +0530`
Product: **Reelvani** by Gajera Innovations (Phase 1: business setup + short-form video editing SaaS)
Git: branch `main`, base HEAD `799b56e`. Uncommitted scaffold audit (Entry 7) + PostgreSQL 16+ rules pivot (Entry 16) are in the working tree.

> [!IMPORTANT]
> **MAJOR PIVOT (Entry 16)**: `AGENTS.md` switched from MySQL 8.4 to **PostgreSQL 16+ (`asyncpg`) with Row-Level Security (`business_id`)**, NO SQLite anywhere, Hostinger KVM VPS (Ubuntu LTS, systemd, nginx + TLS, localhost-only PG/Redis, ports 22/80/443), and `scripts/dev_db.sh` (`dev_readonly` local-only). Existing `apps/api/` code (`pymysql`/`aiomysql`/`0001_initial.py`, `tenant_id`, `ULID`, `ENUM`) still reflects the earlier MySQL scaffold and must be migrated when the user instructs Step 1b/2.

## 1. Resume reading order (every new session)
1. `AGENTS.md` / `CLAUDE.md` (permanent rules; `AGENTS.md` holds the latest rules including Performance rules a to h)
2. `docs/STATUS.md` (Steps 1 to 15 checklist, Performance budget note, what was done, what is next)
3. `docs/HANDOFF.md` (this file: current state and next step)
4. `docs/WORK_LOG.md` (top 5 entries)
5. `docs/INSTRUCTIONS_LOG.md` (full verbatim instruction history)
6. `docs/PROMPT_REELVANI.md` (Part 1 permanent rules + Part 2 step prompts)
7. Before Steps 7, 9, 10: `docs/PRODUCT_DECISIONS.md` (decisions D1 to D5)

> [!WARNING]
> **Pending clarifications (from Entries 4 and 5)**:
> - `docs/STATUS.md` has Steps 1 to 15 unchecked as `TBD` placeholders because `docs/PROMPT_REELVANI.md` only defines Steps 0 to 13. Confirm the 15-step playbook titles.
> - `AGENTS.md` specifies **Redis queue (+ transactional outbox + DLQ)**, **short-lived access JWT + rotating refresh token**, **phone OTP/SMS protections**, and **Zero-AI Face Lock (no AI faces or voices)**. Older `docs/PROMPT_REELVANI.md` said no Redis (MySQL `jobs` table), `httpOnly` cookie sessions, and email-code-first v1 (phone contact-only until DLT). Confirm before Step 2+ so `docs/PROMPT_REELVANI.md` and `docs/PRODUCT_DECISIONS.md` stay aligned.

## 2. Current progress by step (PROMPT_REELVANI.md Part 2)

| Step | Title | Status | Notes |
|---|---|---|---|
| 0 | Validate with 3 pilot shops | Owner task | Track outside code; record in `docs/WORK_LOG.md`. |
| 1 | Web scaffold + P1-01 (`/start/business`) | **Done** (visual diff pending) | All checks green: lint, typecheck, vitest (10/10), build, Playwright (4/4 at 390 and 1440 px). |
| 2 | API scaffold and database (MySQL 8.4) | **Next** | Skeleton + `0001_initial.py` exist; venv/alembic round-trip/isolation tests still to run on real MySQL. |
| 3 | Storage adapter + `verify_media.py` | Not started | Local + S3 drivers behind one interface. |
| 4 | Customer auth (email code) | Not started | Save `docs/QA_BASELINE.json` after Step 4. |
| 5 to 13 | Brand/logo, upload, workers, jobs, studio, billing, admin, hardening, launch | Not started | One step at a time. |

## 3. Architecture snapshot (what exists today)

| Area | Path | State |
|---|---|---|
| Contracts (frozen) | `packages/shared-contracts/` | `job.schema.json`, `captions.schema.json`, `error.schema.json` (do not hand-copy; API OpenAPI feeds web later) |
| Web app | `apps/web/` | **Scaffolded (Step 1)**: Next.js 16.5.3 (App Router, Turbopack), React 19.3.1, TS 5.9.3 strict, Tailwind 4.3.5, ESLint 9.39.5, Zod 4.6.7, Vitest 5.1.2, Playwright 1.66.1 (`mobile-390`, `desktop-1440`), PWA manifest (`/manifest.webmanifest`) |
| Web routes | `apps/web/src/app/` | `/` (landing preview), `/start/business` (P1-01 form), `/manifest.webmanifest`, `/_not-found`; `loading.tsx`, `error.tsx`, `not-found.tsx` on `/` and `/start/business`, plus `global-error.tsx` |
| Web UI kit | `apps/web/src/components/ui/` | `Button`, `Input`, `Select`, `Sheet`, `Badge`, `Container`, `Skeleton`, `Toast`, `icons.tsx` (inline SVG, no `xmlns` URLs) |
| Web i18n | `apps/web/src/i18n/` | `gu`, `hi`, `mr`, `en` message files with key parity and zero em dashes (tested in `tests/i18n.test.ts`) |
| Web lib | `apps/web/src/lib/` | `env.ts` (fixed for browser bundles), `urls.ts`, `routes.ts`, `api-client.ts` (includes typed unwired `saveBusinessDetails` stub), `error-map.ts`, `cn.ts`, `validation/business.ts` |
| Web styles | `apps/web/src/styles/tokens.css` + `src/app/globals.css` | 85/10/5 tokens mapped into Tailwind `@theme inline`; fonts via `next/font/google`: Nunito, Plus Jakarta Sans, Noto Sans Gujarati, Noto Sans Devanagari |
| API skeleton | `apps/api/` | **Audited & upgraded (Entry 7)**: FastAPI + SQLAlchemy 2 (async + sync pools from env) + Alembic (`0001_initial.py`), single `Settings` (no hard-coded secrets), Redis pool, structured JSON logging (`request_id`), Brotli/GZip + timing (>500 ms slow warning) + `Cache-Control: no-store`, outbound `httpx` timeouts/retries, `GET /health` + `GET /ready` (MySQL/Redis/storage) + `/api/v1/health*` aliases, `app/{core,models,schemas,routers,services,deps}`. **No feature endpoints yet.** |
| Workers | `apps/worker/` | **Scaffolded (Entry 7)**: stateless job framework (`job.py`, `logging.py`, `runner.py` with idempotency, retries, DLQ, 6 states) + task stubs (`transcribe`, `analyze`, `render`, `thumbnail`). `segments/` READMEs preserved. |
| Contracts (frozen + OpenAPI) | `packages/shared-contracts/` | `job/captions/error.schema.json` + exported `openapi.json` (4 paths) + generated `api-types.ts` (synced to `apps/web/src/lib/api-types.ts` via `scripts/openapi-sync.sh`). |
| Infra & scripts | `infra/`, `scripts/`, `.pre-commit-config.yaml`, `.github/workflows/ci.yml` | `dev.sh`, `openapi-sync.sh`, `export_openapi.py`, `check_env_names.py`, `verify_media.py`, backup scripts, pre-commit hooks, CI running API + worker (`ruff`, `mypy`, `pytest`) + web (`lint`, `typecheck`, `test`) + repo checks. |
| Tracking docs | `docs/` | `INSTRUCTIONS_LOG.md` (verbatim chronological log), `WORK_LOG.md` (newest-first results), `HANDOFF.md` (this resume snapshot) |

## 4. Key fixes & gotchas discovered in Step 1 (do not re-introduce)
1. **Browser-bundle env reads (`apps/web/src/lib/env.ts`)**: Originally ran `schema.safeParse(process.env)` which crashed `"use client"` components importing `api-client.ts` (Next.js does not populate `process.env` as an object in browser bundles, and `API_INTERNAL_URL` is server-only). Fixed to use literal `process.env.NEXT_PUBLIC_*` reads for client bundles while keeping `API_INTERNAL_URL` validated server-side.
2. **Production build env vars**: `next build` sets `NODE_ENV=production`, so `env.ts` rejects `http://` and `localhost` during `next build`. Pass HTTPS non-localhost values for `NEXT_PUBLIC_SITE_URL`, `NEXT_PUBLIC_API_URL`, `NEXT_PUBLIC_MEDIA_BASE_URL`, and `API_INTERNAL_URL` when running local production builds.
3. **Zod empty-string error overwrite (`apps/web/src/lib/validation/business.ts`)**: Chained `.min(1).min(2)` emitted both issues and `mapError` kept the last one (`nameTooShort`). Switched `business_name` to `superRefine` so empty input emits only `nameRequired`.
4. **Next.js 16 peer bounds**: `eslint-config-next` 16.5.3 requires `typescript <6.1.0` and `eslint >=9`. Pinned `typescript@5.9.3` and `eslint@9.39.5` (ESLint 10 breaks plugin peers).
5. **Auto-generated `apps/web/AGENTS.md`**: Created by Next.js 16 `next dev`. Contains em dashes inside Next.js boilerplate text, which would trigger the CI `grep` check on `apps/` unless excluded or handled.
6. **Non-fatal Vitest warning**: `vitest.config.ts` uses ESM syntax in a CommonJS-loaded config (renaming to `vitest.config.mts` removes the warning later if desired).
7. **Uncommitted prior API setup changes**: Before Step 1 started, `.env.example`, `README.md`, `apps/api/app/core/config.py`, and `scripts/dev.sh` already had uncommitted modifications from the `Setup verification fixes` entry in `docs/WORK_LOG.md`. Step 1 did not touch those files, Alembic migrations, `security.py`, or `errors.py`.

## 5. Last verified command results
- **Web (verified 2026-12-29 in Step 1)**:
  - `npm run lint` (`eslint .`): exit 0
  - `npm run typecheck` (`tsc --noEmit`): exit 0
  - `npm run test` (`vitest run`): 3 files passed, 10 tests passed (813ms)
  - `npm run build` (`next build`, staging-style HTTPS env vars): exit 0; static routes `/`, `/_not-found`, `/manifest.webmanifest`, `/start/business`
  - `npm run test:e2e` (`playwright test`): 4 passed (12.7s) on `mobile-390` (390x844) and `desktop-1440` (1440x900)
  - `python scripts/check_env_names.py`: `ok` (exit 0)
  - Hardcoded URLs / direct `fetch(` in `apps/web/src` and em dashes in `apps/web/src`, `apps/web/tests`, `docs`, `README.md`: clean
- **API (prior `docs/WORK_LOG.md` entry, NOT re-run in Step 1)**:
  - `pytest` in `apps/api`: 18 passed, 1 skipped (tenant isolation needs real MySQL 8.4)

## 6. Open items & blockers before next milestones
- **Visual design diff for P1-01**: Chrome remote debugging was unavailable (`DevToolsActivePort` ENOENT), so `https://claude.ai/artifact/LVUqrKDV6JsHRLLnAzzSNP` (board P1-01) was not visually compared yet. Enable `chrome://inspect/#remote-debugging` or share a screenshot to complete visual parity check.
- **Uncommitted working tree**: Decide when to commit Step 1 web scaffold and the prior setup verification fixes. Also consider adding `test-results/` and `playwright-report/` to `.gitignore`.
- **Open product decisions (`docs/PRODUCT_DECISIONS.md`)**: D1 (AI TTS vs owner voice, needed before Step 7), D2 (watermark free/paid, Step 10), D3 (pricing/limits, Step 10), D4 (launch languages, Step 7), D5 (hosting, Step 13).
- **Local MySQL 8.4**: Needed for Step 2 (`alembic upgrade head`, downgrade, upgrade, and real MySQL `test_tenant_isolation.py`).

## 7. Quick start for next session (Step 2)
Exact next prompt scope from `docs/PROMPT_REELVANI.md`:
- Create `apps/api/.venv`, install `requirements.txt`, run `alembic upgrade head`, `downgrade base`, `upgrade head` on real local MySQL 8.4.
- Implement real tests in `apps/api/tests/test_tenant_isolation.py` (two tenants, brands, assets, jobs; prove `TenantRepo` and every query helper never leak).
- Confirm/complete least-privilege MySQL users (`reelvani_app`, `reelvani_worker`, `reelvani_backup`) and Mermaid ER diagram in `docs/DATABASE.md` (already drafted; verify against actual `0001_initial.py` schema).
- Update `docs/WORK_LOG.md`, `docs/INSTRUCTIONS_LOG.md`, and `docs/HANDOFF.md` in the same turn.
