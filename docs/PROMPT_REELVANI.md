# PROMPT_REELVANI.md: master build instructions

Give this file to your coding agent. Part 1 = permanent rules. Part 2 = every build step as a paste-ready prompt.
Work one step at a time. After each step: run tests, look at it in the browser against the design, commit, then continue.

Design reference (the screens to match): https://claude.ai/artifact/LVUqrKDV6JsHRLLnAzzSNP
Product decisions still open: docs/PRODUCT_DECISIONS.md (read before Steps 7, 9, 10).

---

# PART 1: PERMANENT RULES

## 1.1 Stack
- Web: latest stable Next.js (App Router, TypeScript strict, Tailwind, PWA) in apps/web.
- API: latest stable Python, FastAPI, SQLAlchemy 2, Alembic, Pydantic v2 in apps/api.
- Database: MySQL 8.4 LTS, InnoDB, utf8mb4. Tests run against real MySQL, never SQLite.
- Workers: Python in segments/*, one task per folder, FFmpeg called with an args list only.
- Media: files on disk or S3, never in MySQL. MySQL stores only RELATIVE storage keys.
- Storage adapter with two drivers by env var: "local" (media-storage/) and "s3" (any S3 compatible, production default).
- No page builders, no Docker, no Redis for now. Native setup. A MySQL jobs table is the queue until real load needs more.
- Do not add a library without saying why, what it costs and what it replaces.

## 1.2 Design
- Match the approved screens (link above) and docs/DESIGN.md tokens: 85/10/5 colours, ONE orange primary button per screen, obsidian only around the video stage.
- Real user footage only in previews. SVG for icons only. Never AI-drawn art presented as a customer's photo.
- Mobile first. Phone 390x844, desktop 1440x900. Everything works from 320 px up.

## 1.3 Content and ethics
- No fake urgency, fake reviews, fake numbers, fake testimonials. Proof numbers on the site come from the owner's verified facts only.
- No em dashes in any product copy or docs. Copy is warm, short, no blame, no pressure.
- Zero-AI Face Lock: never generate or alter faces. Voice rule depends on decision D1.
- "Tailored for [Business]" appears in preview frames only, never in an exported file. A test proves it.
- Policy Shield may only claim checks it really performs. Do not display a check that is not implemented.
- Every [PLACEHOLDER] lives in one config file and the production build fails if any remain.

## 1.4 Single source of truth for URLs
- API: only apps/api/app/core/config.py reads URL env vars (SITE_URL, ADMIN_URL, API_PUBLIC_URL, API_INTERNAL_URL, MEDIA_BASE_URL). Production refuses to boot if any is missing, not https, or localhost. CORS origins are derived from them, exact, no wildcard.
- Web: only apps/web/src/lib/env.ts (zod) reads env. Build fails if invalid.
- Exactly two files build URLs: apps/api/app/core/urls.py and apps/web/src/lib/urls.ts. All page routes are in lib/routes.ts. All API calls go through lib/api-client.ts.
- Separate .env.development, .env.staging, .env.production. Moving local to live needs only env changes.
- CI fails on hardcoded http(s)://, localhost, 127.0.0.1 outside config, urls, tests, schemas. CI fails on any NEXT_PUBLIC_ variable whose name contains SECRET, KEY, TOKEN or PASSWORD (PostHog project key is the one allowed exception).

## 1.5 Media rules
- Every stored file has its own media_assets row with a relative storage_key. No file without a row, no row without a file.
- storage_key: lowercase a-z 0-9 - _ . / only, no "..", no leading slash, max 255, ASCII binary unique. Layout: tenants/<tenant_public_id>/<yyyy-mm>/<kind>/<asset_public_id>.<ext>. The client never chooses a path.
- media_url(storage_key) is the only way to build a file URL. Changing MEDIA_BASE_URL changes every link with no database edit.
- Customer videos are PRIVATE: downloads and previews use short lived signed access (max 15 minutes). Brand logo may be public.
- Uploads: validate type by content (not extension), size (200 MB), duration (90 s), strip location metadata, scan with ClamAV when available. Re-validate in the worker.
- Originals are never modified. Exports are new rows.
- scripts/verify_media.py reconciles rows and disk and exits non zero on any problem. Run in CI on staging and after every deploy.
- Originals and exports are never committed to git. Backups: scripts/backup-media.sh to a separate place.

## 1.6 Database standards
- BIGINT UNSIGNED auto increment primary keys plus a ULID public_id for anything in a URL or API response. Never expose auto increment ids.
- Money in integer paise. Statuses are ENUMs. Every foreign key declared and indexed. Composite indexes for real query patterns.
- Never SELECT *. No N+1. Keyset pagination for lists that grow (jobs, assets, audit). All timestamps UTC.
- Alembic migrations are reversible and tested up, down, up in CI. Additive only: add columns and tables, never drop in the same release.
- Append only tables (audit_log, usage_events) have a created_at index and a retention plan.
- scripts/explain_queries (add in Step 12) runs the key queries on seeded data and fails on a full scan or a query over 50 ms.

## 1.7 Tenant isolation (MySQL has no row level security, so this is critical)
- Every customer owned table has tenant_id. Routers never query those tables directly. They use TenantRepo (apps/api/app/db/tenant_scope.py) which always filters by the signed in tenant.
- The tenant comes from the verified session, never from the request body, path or query.
- Every endpoint that takes a public_id checks it belongs to the caller's tenant and returns 404 (not 403) otherwise.
- Storage keys include the tenant public id. Any file access checks belongs_to_tenant().
- tests/test_tenant_isolation.py runs on real MySQL and proves tenant A cannot read, list, update, delete or download anything of tenant B, through every endpoint. A new endpoint without an isolation test is not done.
- Worker DB user has least privilege (segments/README.md).

## 1.8 Security
- HTTPS only, HSTS, strict CSP with nonces, security headers, exact CORS origins, CSRF protection for cookie auth.
- Pydantic validation on every endpoint. Parameterized queries only. Rate limits (behind an interface so Redis can be added) on sign in, code verify, upload, generate and webhooks, with a message that says how long to wait.
- Customers: passwordless first. Email code (6 digits, hashed, 10 minute expiry, single use, 5 attempts then lockout with backoff) or magic link. Identical responses for existing and new emails. httpOnly Secure SameSite=Lax cookie, rotation, logout everywhere, session list, email on new device.
- Phone number is contact data only in v1. Phone OTP needs an SMS provider with DLT registration in India or approved WhatsApp templates. Add only after that is arranged.
- Platform admin (your staff): argon2id, mandatory TOTP, JWT httpOnly SameSite=Strict, role permissions, audit log on every write. Separate code path and cookie from customers.
- Secrets only in env or a secret manager. Pre-commit secret scan. Least privilege MySQL users (app, worker, backup).
- Webhooks: verify signature, idempotent by event id (store it), fast 200.
- Daily encrypted MySQL backups, 30 day retention, restore tested once before launch. Sentry, uptime checks, pip-audit and npm audit in CI.
- Never log tokens, codes, full phone numbers, file contents or personal data. Request id on every log line and response.
- DPDP Act: consent notice at sign up, separate unticked marketing consent logged with version and time, data export, account deletion that removes files.

## 1.9 Quality and UX
- Mobile LCP under 2.5 s, CLS under 0.1, INP under 200 ms. JS per route under 170 KB gzip. WCAG 2.2 AA, 44 px tap targets, reduced motion respected.
- Every route has loading.tsx skeleton, error.tsx, not-found. A global-error.tsx exists. No stack traces to users.
- Every action gives feedback: disabled button with spinner while working, success confirmation, plain language error next to the field, typed data never lost on error.
- Long running work (video generation) shows real progress from jobs.progress and jobs.step. Never a fake progress bar. Cancel and retry always available.
- Copy structured for i18n so Gujarati, Hindi, Marathi and English strings live in message files, not components.
- Inputs: right types and autocomplete, 16 px fields, keyboard never hides the submit button.

## 1.10 API and error standard
- Every browser call goes through lib/api-client.ts. No component calls fetch() on the API. CI enforces it.
- Every API error is RFC 9457 problem details (type, title, status, code, request_id, optional errors[] and retry_after_seconds). Stable machine codes. Central handler. No stack traces or SQL in responses.
- 422 shows a plain sentence per field next to the field. 429 says how long to wait. 5xx shows "something went wrong, try again" with the request id in small print.
- Forms share one validation schema idea: zod on web, Pydantic on API, same rules and messages.

## 1.11 Job reliability (video work)
- Jobs are idempotent and resumable. Write to a temp file, verify, atomic rename. A failed step never leaves a half written file or a row pointing to nothing.
- Retries with backoff, max 3 attempts, timeout per job. Stuck jobs are released by a reaper.
- Partial success is a real state: Reel done, extras failed, user can download what is ready and retry only the missing files.
- Cancel sets cancel_requested; the worker checks between steps and stops cleanly.
- Corrupt, truncated, wrong type, too long or too large input is rejected early with a clear code and a friendly message.
- Cost guardrails: per tenant monthly caps on seconds processed, alerts at 80 percent of any paid API budget.

## 1.12 Documentation and work log
- Every step and change updates, in the same commit: README.md, docs/WORK_LOG.md (newest first), the Change log at the bottom of this file, the relevant docs/ file, and .env.example when variables change.
- WORK_LOG entry: date, step, what changed (and what was skipped and why), key files and migration revision, exact verification command results, commit hash. Never delete old entries. Never record secrets or personal data.
- If a rule here conflicts with new instructions, the newest instruction wins and this file is edited with a change log entry.
- At the start of every session read this file and the top 5 WORK_LOG entries.

## 1.13 No regression
- Additive only: do not remove, hide, rename or weaken a feature, route, endpoint, column or test unless the step says so and the reason is logged.
- Before a step starts run the full suite and save the baseline (docs/QA_BASELINE.json after Step 4). After the step compare. Reject the step if a passing test now fails, a route or endpoint disappeared or a bundle grew over 10 percent without reason.
- tests/smoke holds permanent flows: sign in, onboarding, upload, generate, progress, download, cancel, retry, delete account. Never delete or skip a smoke test. Fix flaky tests.

## 1.14 Runtime verification
- A step is not done until it runs: MySQL, API, media server and web started with scripts/dev.sh, the smoke flows pass, zero console errors, zero failed requests, zero broken images.
- scripts/dev.sh must fail loudly if MySQL, API or the media server is unreachable.
- Never mark a step done from reading code. Done means commands were run and their output is in the report.

## 1.15 India compliance (confirm with a CA or lawyer before launch)
- DPDP Act consent and deletion, GST on subscriptions with a GST invoice, seller details and grievance contact on the site, clear refund policy shown before payment, Terms and Privacy live before the first real user, Razorpay KYC and test mode first.
- Trademark search for "Reelvani" before spending on branding.

---

# PART 2: BUILD STEPS (paste one at a time)

## Start of every new agent session
```
Read docs/PROMPT_REELVANI.md, docs/WORK_LOG.md (top 5 entries), README.md, docs/DESIGN.md, docs/ARCHITECTURE.md, docs/SECURITY.md and docs/PRODUCT_DECISIONS.md. Follow Part 1 rules strictly. Confirm in 5 lines what is already built, then wait for my step.
```

## Step 0: Validate before building (no code)
```
Not for the agent. Owner task: sell the hand edited version to 3 pilot shops (Rs 1,500 to 3,000 a month) or get 5 written commitments. Do not start Step 1 until this is done. Record the result in docs/WORK_LOG.md.
```

## Step 1: Web scaffold
```
STEP 1. In apps/web scaffold Next.js latest stable (App Router, TypeScript strict, Tailwind, ESLint, src dir, PWA manifest). Fonts via next/font: Nunito, Plus Jakarta Sans, Noto Sans Gujarati, Noto Sans Devanagari. Wire src/styles/tokens.css into the Tailwind theme. Keep the existing lib files (env.ts, urls.ts, routes.ts, api-client.ts, error-map.ts) and add zod, vitest, Playwright (390 and 1440 projects). Build the shared UI kit: Button, Input, Sheet, Badge, Container, Skeleton, Toast, and the root layout with metadata. i18n message files for gu, hi, mr, en. Done when lint, typecheck, test and build pass.
```

## Step 2: API scaffold and database
```
STEP 2. In apps/api the skeleton exists. Create the venv, run alembic upgrade head on real local MySQL 8.4, downgrade, upgrade. Fill tests/test_tenant_isolation.py with real tests (two tenants, brands, assets, jobs; prove TenantRepo and every query helper never leak). Add least privilege MySQL users (app, worker, backup) in docs/DATABASE.md with the exact GRANT statements. Add a Mermaid ER diagram. Done when pytest passes on real MySQL and the migration round trip works.
```

## Step 3: Storage adapter and media verification
```
STEP 3. Build app/services/storage.py with local and s3 drivers behind one interface (put, get stream, delete, exists, signed_url). Enforce storage_key rules from 1.5. Signed access for customer files (15 minute max). Wire scripts/verify_media.py and run it in CI. Add a dev media server config. Tests: key validation, adapter round trip on both drivers (s3 with a local fake), cross tenant key rejected. Document in docs/MEDIA.md. Done when verify_media passes on a seeded sample.
```

## Step 4: Customer auth (email code first)
```
STEP 4. Implement section 1.8 customer auth: request code, verify code, magic link, sessions, rotation, logout, logout all, session list, new device email, rate limits, lockout. Screens: Create your studio, Enter code (match the design). Consent notice and unticked marketing checkbox logged with version. Email through Resend configured by env. Tests on real MySQL: expiry, single use, attempts lockout, enumeration safety, CSRF rejection, session rotation. Then run the baseline and save docs/QA_BASELINE.json. Done when a person can sign up, sign out and sign in again in a browser at 390 and 1440 px.
```

## Step 5: Business details and logo
```
STEP 5. Business details screen (name, language gu/hi/mr/en, tone, rules like "Never blame customers") and logo upload (png or jpg, max 2 MB, validated by content). Pick one brand tint from the logo on the server. Brand saved through TenantRepo. Studio greeting uses the real name and business. After save go to Drop your next clip. Tests: validation, ownership, bad file rejected. Done when it works end to end on real MySQL and matches the design at 390 and 1440 px.
```

## Step 6: Upload a clip
```
STEP 6. Upload flow: API issues a signed upload target after checking session, type (mp4, mov by content), size (200 MB), duration (90 s) and the monthly plan limit read from the database. Client uploads with a progress bar, then API creates the media_assets row and re-verifies. Preview uses signed short lived access. Decide and document how customer files are served privately (nginx secure_link or API stream). Tests: wrong type, oversize, too long, over limit, another tenant's key. Done when verify_media is clean after uploads.
```

## Step 7: Workers (seg-captions then seg-editor)
```
STEP 7. Read docs/PRODUCT_DECISIONS.md first. Build seg-captions and seg-editor per segments/README.md and the contracts. Claim jobs with FOR UPDATE SKIP LOCKED, validate params against job.schema.json, report progress and step names, check cancel_requested, atomic writes, timeout and 3 attempts, partial success state. Pipeline: probe, reject over 90 s, trim dead air, loudness -14 LUFS, captions in the brand language (burn plus SRT), 1080x1920 H.264 Reel, cover frame. Test on 10 real shop clips (Gujarati and Hindi) and record caption word error rate in WORK_LOG before locking the model size. FFmpeg only with args lists. Done when 10 clips export correctly and a forced crash leaves no half written file.
```

## Step 8: Generate, progress, cancel, retry
```
STEP 8. Generate options, Progress (real percent and step names from the job row, poll every 3 s with backoff), Cancel dialog, Failed or partial with Retry the missing files, Ready screen. Job is created by the API after checking plan and usage, params validated against job.schema.json. Usage events written. Tests: cancel mid job, retry only failed outputs, progress monotonic, another tenant cannot read a job. Add a test that exported files contain no "Tailored for" overlay.
```

## Step 9: Studio, download, share
```
STEP 9. Your Studio (greeting, Drop your next clip, memory chips from saved brand rules, recent videos), Ready screen with per file download via signed URLs, Share sheet using the Web Share API with Copy link fallback (nothing posts automatically), delete video, delete account (removes files and rows), data export. Done when the smoke flow sign in to download to delete passes at 390 and 1440 px.
```

## Step 10: Billing and limits
```
STEP 10. Read decisions D2 and D3. Razorpay subscriptions (test mode): create subscription on the server, webhook with signature verification and event id idempotency, plan changes only from verified webhooks, limits read from the database on every request, GST invoice for subscriptions, failed payment downgrades gently without deleting files. Tests: forged signature rejected, replayed webhook ignored, client cannot set its plan.
```

## Step 11: Platform admin (minimal)
```
STEP 11. Your own admin: login with mandatory TOTP and recovery codes, roles owner and support, tenants list (masked), jobs list with failure codes, quarantined assets, usage per tenant, audit log viewer (keyset pagination). Separate cookie and code path from customers. Every write audited. Tests for each role against each endpoint.
```

## Step 12: Hardening and performance
```
STEP 12. Security headers and CSP with nonces, rate limit review, ClamAV hook, least privilege users in place, secret scanning, Sentry, uptime checks, scripts/explain_queries on seeded data (fail on full scan or over 50 ms), OWASP ZAP baseline with no highs, encrypted backup plus a tested restore. Lighthouse mobile 90 or higher. Run docs/SECURITY.md checklist and report PASS or FAIL with evidence.
```

## Step 13: Deployment and launch
```
STEP 13. docs/DEPLOYMENT.md and infra: systemd units for api and workers, nginx with TLS, staging and production, MySQL with encrypted backups, media on object storage, deploy script with health check and rollback. Terms, Privacy and Refund pages live. Build fails if any placeholder remains. Done when staging is live over HTTPS and the launch checklist is complete.
```

## If a step drifts from the design
```
This does not match the approved design. List every difference (layout, spacing, type, colour, copy), then fix all of them before moving on.
```

## Final review prompt
```
FINAL REVIEW. Audit the whole project against PROMPT_REELVANI.md sections 1.3 to 1.15 and docs/SECURITY.md. For each section list passed, failed or not verified with evidence (command output, screenshots, file paths). Include a tenant isolation test per endpoint, a usability walk through sign up, upload, generate, download on a 390 px phone and desktop, axe and Lighthouse results, header checks, hardcoded URL check and the India compliance list. Fix every failure, then update README.md and the Change log.
```

---

# CHANGE LOG
- 2026-12-29: Created from the Backdrop Imperia master prompt, keeping only the rules that fit a multi tenant video SaaS (URLs, media, database, security, errors, docs, no regression, runtime verification) and adding tenant isolation, job reliability, private media and cost guardrails. Dropped shop, SEO, marketing tag, hero slider and preview image rules.
