# WORK LOG (newest first, never delete entries)

## 2026-12-29: Committed and pushed to `origin/main`
- Added `test-results`, `playwright-report`, and `*.tsbuildinfo` to `.gitignore` so test/build artifacts are not committed.
- Split working tree into 3 conventional commits: setup fixes (`fix(api)`), Step 1 web scaffold + P1-01 (`feat(web)`), and tracking/rules docs (`docs`).
- Recorded Entry 6 (`push`) in `docs/INSTRUCTIONS_LOG.md` and updated `docs/STATUS.md`.
- Verified: `python scripts/check_env_names.py` (`ok`) and `git push origin main` (see report for exact commit hashes and push output).

## 2026-12-29: Added SaaS Performance rules (a to h) to `AGENTS.md` and `docs/STATUS.md`
- Updated root `AGENTS.md` with the 8 SaaS performance rules (concurrency, Redis/CDN/edge caching, image variants and 150 KB mobile list budget, async Python API targets, MySQL indexing/EXPLAIN/keyset/live-safe migrations, login/checkout protections, transactional outbox + DLQ background tasks, and per-feature `Performance` notes in `docs/STATUS.md`).
- Added a `Performance` section to `docs/STATUS.md` while keeping Steps 1 to 15 unchecked.
- Recorded Entry 5 verbatim in `docs/INSTRUCTIONS_LOG.md` and updated `docs/HANDOFF.md` (also flagging phone OTP/SMS vs email-code-first v1 delta).
- Verified: em dash check across `AGENTS.md`, `docs/STATUS.md`, `docs/HANDOFF.md`, `docs/INSTRUCTIONS_LOG.md`, `docs/WORK_LOG.md` and `python scripts/check_env_names.py`.
- Commit: none yet (HEAD `60bd214` on `main`).

## 2026-12-29: Updated root `AGENTS.md` and created `docs/STATUS.md`
- Replaced root `AGENTS.md` with the new permanent engineering rules for ReelVani (Phase 1 scope, stack including Redis queue and S3/R2, architecture rules including EDL JSON and presigned URLs, security rules including short-lived access JWT + rotating refresh token, Zero-AI Face Lock, design rules, and workflow rules) while keeping non-conflicting repo tracking/safety rules.
- Created `docs/STATUS.md` with Steps 1 to 15 unchecked (placeholders kept because `docs/PROMPT_REELVANI.md` only defines Steps 0 to 13).
- Recorded Entry 4 verbatim in `docs/INSTRUCTIONS_LOG.md` and flagged open rule conflicts (`Redis` vs MySQL queue, JWT+refresh vs cookie session wording, D1 locked to no AI voices, missing Step 14/15 titles) in `docs/HANDOFF.md` and asked the user before proceeding.
- Verified: em dash check across `AGENTS.md`, `docs/STATUS.md`, `docs/HANDOFF.md`, `docs/INSTRUCTIONS_LOG.md`, `docs/WORK_LOG.md` and `python scripts/check_env_names.py`.
- Commit: none yet (HEAD `60bd214` on `main`).

## 2026-12-29: Session handoff snapshot (`docs/HANDOFF.md`)
- Created `docs/HANDOFF.md` with the structured resume state for future sessions: reading order, step status table (Steps 0 to 13), architecture snapshot, fixes/gotchas from Step 1, last verified command results, open items/blockers, and Step 2 quick start.
- Recorded Entry 3 (verbatim architect role + handoff request) in `docs/INSTRUCTIONS_LOG.md`.
- Updated `CLAUDE.md` and `AGENTS.md` to include `docs/HANDOFF.md` in the start-of-session read list and keep it current.
- Verified: em dash check across modified docs and `python scripts/check_env_names.py` (no code changes).
- Commit: none yet (HEAD `60bd214` on `main`).

## 2026-12-29: Instructions log setup
- Created `docs/INSTRUCTIONS_LOG.md` to record all project and session instructions chronologically in a structured, append-only format (index table, baseline rules, verbatim instructions, actions, verification, open items).
- Backfilled Entries 0, 0b (from `git log` and `WORK_LOG.md`), 1 (Step 1 web scaffold + P1-01), and 2 (this instruction).
- Updated `CLAUDE.md` and `AGENTS.md` so future agent sessions keep appending every user instruction to `docs/INSTRUCTIONS_LOG.md`.
- Verified: em dash check and `python scripts/check_env_names.py` run after edits (no code changes).
- Commit: none yet.

## 2026-12-29: Step 1 (web scaffold and P1-01 business details)
- Scaffolded `apps/web` with Next.js 16.5.3 (App Router, Turbopack), React 19.3.1, TypeScript 5.9.3 (strict + `noUncheckedIndexedAccess`), Tailwind CSS 4.3.5 (`@tailwindcss/postcss`), ESLint 9.39.5 (`eslint-config-next` 16.5.3), Zod 4.6.7, Vitest 5.1.2, and Playwright 1.66.1 (`mobile-390` and `desktop-1440` projects). Kept existing `src/lib/` files and `src/styles/tokens.css`.
- Added PWA manifest (`src/app/manifest.ts`) and geometric brand icons (`public/brand/icon.svg`, `public/brand/icon-maskable.svg`).
- Loaded `Nunito`, `Plus Jakarta Sans`, `Noto Sans Gujarati`, and `Noto Sans Devanagari` via `next/font/google` in `src/app/layout.tsx`, imported `src/styles/tokens.css`, and mapped tokens into the Tailwind `@theme inline` block in `src/app/globals.css`.
- Built shared UI kit in `src/components/ui/`: `Button`, `Input`, `Select`, `Sheet`, `Badge`, `Container`, `Skeleton`, `Toast` (plus inline SVG `icons.tsx`). Added `loading.tsx`, `error.tsx`, `not-found.tsx` for `/` and `/start/business`, plus `global-error.tsx`.
- Created i18n message files in `src/i18n/` for `gu`, `hi`, `mr`, and `en` with full key parity and zero em dashes.
- Built P1-01 business details screen at `/start/business` (`src/components/onboarding/business-details-form.tsx`) with business name, language (`gu`/`hi`/`mr`/`en`), tone, and rules chip editor. Validated with Zod (`src/lib/validation/business.ts`), mapped per-field errors through `src/lib/error-map.ts`, disabled submit while submitting, and called typed `saveBusinessDetails` stub in `src/lib/api-client.ts` showing a developer "not connected yet" message in development.
- Fixes found during Playwright verification: (1) updated `src/lib/env.ts` to read literal `process.env.NEXT_PUBLIC_*` keys in browser bundles while keeping `API_INTERNAL_URL` server-only (previous `schema.safeParse(process.env)` crashed client bundles that import `api-client.ts`), (2) changed `business_name` Zod rule to `superRefine` so an empty string emits only `nameRequired` instead of being overwritten by `nameTooShort` inside `mapError`.
- Not verified visually against the approved Figma/Claude artifact (`https://claude.ai/artifact/LVUqrKDV6JsHRLLnAzzSNP`) because Chrome remote debugging was unavailable (`DevToolsActivePort` ENOENT). API changes, Alembic migrations, and core security files were not modified.
- Verified:
  - `npm run lint` (`eslint .`): exit 0
  - `npm run typecheck` (`tsc --noEmit`): exit 0
  - `npm run test` (`vitest run`): 3 test files passed, 10 tests passed (813ms)
  - `npm run build` (`next build` with staging-style HTTPS env vars): exit 0; static routes `/`, `/_not-found`, `/manifest.webmanifest`, `/start/business`
  - `npm run test:e2e` (`playwright test`): 4 passed (12.7s) across `mobile-390` and `desktop-1440`
  - `python scripts/check_env_names.py`: `ok` (exit 0)
  - Repo checks (no hardcoded URLs in `apps/web/src` outside `env.ts`/`urls.ts`, no direct `fetch(` outside `api-client.ts`, no em dashes in `apps/web/src`, `apps/web/tests`, `docs`, `README.md`): exit 0
- Dependencies added (rule 1.1): `next` 16.5.3 (App Router framework), `react`/`react-dom` 19.3.1 (Next runtime), `zod` 4.6.7 (env and form validation), `tailwindcss`/`@tailwindcss/postcss` 4.3.5 (styling), `typescript` 5.9.3 (strict types within `eslint-config-next` peer bound `<6.1.0`), `@types/node` 24 / `@types/react` 19 / `@types/react-dom` 19 (type definitions), `eslint` 9.39.5 + `eslint-config-next` 16.5.3 (linting), `vitest` 5.1.2 (unit tests), `@playwright/test` 1.66.1 (E2E at 390 and 1440 px). Zero icon or CSS component library added.
- Commit: none yet.

## 2026-12-29: Setup verification fixes
- Ran the local setup steps on a clean copy. Found and fixed: API read `.env` from the current folder instead of the repo root; `.env.example` shipped empty JWT_SECRET and CSRF_SECRET which the config rejects; `dev.sh` gave no clear message when `.env` or the web scaffold was missing; README had no verified setup order.
- Changed: apps/api/app/core/config.py, .env.example, scripts/dev.sh, README.md. MEDIA_ROOT stays `../../media-storage` (relative to apps/api).
- Verified: pytest in apps/api 18 passed, 1 skipped; config loads the root `.env` from root and from apps/api. Not run: alembic on real MySQL, verify_media against rows, web build.

## 2026-12-29: Initial skeleton
- Created repo structure, shared contracts (job, captions, error), API skeleton (config, urls, storage_key, errors, security helpers, models, tenant_scope, health, migration 0001), web lib files (env, urls, routes, api-client, error-map, tokens), scripts, CI, docs.
- Not built yet: auth, endpoints, workers, web pages, billing. Voiceover segment blocked by decision D1.
- Verified: `ruff check apps/api` clean; `pytest -q` in apps/api: 18 passed, 1 skipped (tenant isolation needs MySQL). Not run: migration on real MySQL, web build, CI.
- Commit: none yet.
