# STATUS: ReelVani Phase 1 checklist

Updated at the end of every task with what was done, what is next, and its `Performance` budget note (queries per request, cache keys, queue used).

## Playbook checklist
- [x] 0 Project rules (`AGENTS.md`)
- [ ] 1 Monorepo, config, shared contracts
- [ ] 1b Switch scaffold from MySQL to PostgreSQL
- [ ] 2 Database schema and migrations
- [ ] 3 Phone OTP authentication
- [ ] 4 Business details, logo, brand memory and onboarding UI
- [ ] 5 Upload pipeline
- [x] 6 Job queue and workers (live HTTP -> outbox dispatcher -> `arq` -> worker verified 2026-12-31)
- [ ] 6b AI Gateway and admin panel
- [ ] 7 Edit engine and analysis
- [ ] 8 Voiceover, captions and audio
- [x] 9 Render pipeline (live HTTP Generate -> MP4 download -> `ffprobe` verified 2026-12-31)
- [x] 10 Policy Shield and Face Lock (verified 2026-12-31: 85/85 API tests on live PG, GU/HI/EN rules + Face Lock + music licence)
- [x] 11 Progress, download and share UI (verified 2026-12-31: 86/86 API tests on live PG, web lint/typecheck/vitest/build exit 0, Playwright 390px + 1440px 2/2 passed)
- [x] 12 Plans, quota and usage (verified 2026-12-31: migration `0008`, 89/89 API tests + 28/28 worker tests, OpenAPI 50 paths synced)
- [x] 13 Security hardening (verified 2026-12-31: 100/100 API tests incl. live PG RLS + security pass, 32/32 worker tests, OpenAPI 56 paths, `docs/SECURITY.md` updated)
- [ ] 14 Observability and load testing
- [ ] 15 Deployment on Hostinger VPS
- [ ] 15b Export, backup and portability kit
- [ ] 15c Offsite backups and move-out plan

## Performance
- **Step 12 plans, metering, Razorpay checkout, and webhooks (`apps/api/app/routers/billing.py`, `app/services/{billing,payments}.py`, `apps/worker/worker/tasks/billing_webhook.py`, `0008_billing_webhooks_and_flags.py`)**:
  - Queries per request: `GET /plans` (0 DB queries on Redis hit `cache:plans:v1` TTL `BILLING_CACHE_TTL_SECONDS=300`, invalidated via `invalidate_plans_cache()`; 1 SELECT on miss); `GET /usage` (1 subscription/plan join + 1 indexed `SUM(usage_events.units)` on `ix_usage_events_business_created`); `POST /billing/checkout` (0 open DB tx during provider call, releases tx before Razorpay HTTP call with `HTTP_TIMEOUT_SECONDS=10.0`, no card data touches server); `POST /webhooks/razorpay` (constant-time HMAC-SHA256 + 1 idempotency lookup + 1 `billing_webhook_events` INSERT + 1 `outbox_events` INSERT, returns `200` immediately).
  - Queue & metrics: webhooks processed asynchronously via `outbox_events` topic `billing.webhook.process` -> `media` queue -> `apply_billing_webhook_idempotent` (`FOR UPDATE` idempotency guard + RLS `app.business_id` upsert on `subscriptions`). Aggregate-only Redis checkout counters: `metrics:checkout:started`, `metrics:checkout:succeeded`, `metrics:checkout:failed` (zero PII). Feature flag `BILLING_ENABLED=false` during pilot.
- **Step 11 audit + live plan default (`apps/web/src/components/studio/{generate-options,job-progress-ready}.tsx`, `src/lib/api-client.ts`, `tests/e2e/step11-flow.spec.ts`)**: wired `fetchUsage(businessId)` (`GET /usage`) into P1-17 Generate options so the real active plan default (`free`/`studio`) and usage count (`used/limit` or unlimited) load automatically; added SSE early-disconnect polling fallback in `job-progress-ready.tsx`. Verified `lint=0`, `typecheck=0`, `test=0` (`10/10`), `build=0` (`14/14` routes), Playwright `2 passed (19.7s)` at `mobile-390` + `desktop-1440`. `lhci` CLI not installed locally (`lighthouserc.json` configured for mobile `>= 0.9`); total raw JS across all 42 chunks is `1212.5 KB` (not gzipped per-route).
  - Queries per request: `GET /projects` (1 indexed SELECT capped at 50); `GET /jobs/{id}` (1 job SELECT + 1 `render_outputs` SELECT); `POST /jobs/{id}/download-all` (2 SELECTs + 1 `outbox_events` INSERT, never zips inline); `POST /assets/{id}/share-link` (1 SELECT + 1 `audit_log` INSERT); `GET /share/{token}` (0 DB queries, redirects to fresh `<= 900s` signed storage URL).
  - Web optimization: `VideoEditor` code-split via `next/dynamic` (`video-editor-loader.tsx`, `ssr: false`) so editor JS stays off `/intro`, auth, and `/studio`; `router.prefetch(routes.signIn)` added in `intro-slider.tsx`; Lighthouse CI config (`apps/web/lighthouserc.json`) asserting mobile performance `>= 0.9` on `/` and `/intro`. (Note: Lighthouse CLI was not installed/run locally in this environment.)
- **Step 10 Policy Shield and Face Lock (`apps/api/app/routers/policy.py`, `apps/api/app/services/policy_shield.py`, `apps/api/app/policy/rules.json`)**:
  - Queries per request: `POST /projects/{id}/policy-check` (1 project SELECT + optional 1 `music_tracks` indexed SELECT + 1 `policy_checks` INSERT); `GET /projects/{id}/policy-check` (1 indexed SELECT on `ix_policy_checks_project_created`).
  - Zero LLM calls on the pre-export checker: compiled regex rules from `rules.json` are cached in memory (`lru_cache`) for sub-millisecond evaluation. No new DB migration required.
- **Step 9 render pipeline (`apps/api/app/routers/render.py`, `apps/api/app/services/render.py`, `apps/worker/worker/tasks/render.py`, `apps/worker/worker/fair_queue.py`)**:
  - Queries per request: `POST /projects/{id}/generate` (1 project SELECT + 1 idempotency SELECT + 1 Policy Shield SELECT + 1 `FOR UPDATE` tenant lock + 1 plan/subscription join + 1 usage sum + 2 count SELECTs + transactional INSERTs for `render_job`, `render_outputs`, `usage_events`, `outbox_events`, `audit_log`); `POST /jobs/{id}/retry-failed` (1 job SELECT + 1 outputs SELECT + UPDATE + `outbox_events` + `audit_log`).
  - Worker fairness & limits: `FairRoundRobinQueue` pulls one job per business round-robin so no heavy user starves others; `QueueWaitMetrics` records `count`, `avg_s`, `max_s`, `p95_s`, `last_s`. FFmpeg runs with `-threads` cap (`RENDER_FFMPEG_THREADS=2`), per-job timeout (`RENDER_JOB_TIMEOUT_SECONDS=180`), POSIX `RLIMIT_AS` memory cap (`RENDER_MEMORY_LIMIT_MB=1024`), runaway terminate/kill escalation, and guaranteed scratch dir cleanup in `finally`.
  - Encoding spec: H.264 High profile, AAC, `1080x1920` (or `1080x1080`), `30 fps`, `+faststart`, CRF `20`, `veryfast`, `-14.0 LUFS` loudness. Target: 30 s reel renders in under 2 minutes on one CPU worker (real 5 s golden-file fixture rendered and verified in under 4.4 s total suite time).
- **Step 8 voiceover, captions, and audio (`apps/api/app/routers/audio.py`, `app/services/audio.py`, `app/ai/tts_provider.py`, `apps/worker/worker/tasks/audio_filters.py`, `0006_music_tracks.py`)**:
  - Queries per request: `GET /projects/{id}/captions.srt` (1 SELECT via `get_project_edl`, in-memory SRT formatting); `GET /music-tracks` (1 indexed SELECT on `ix_music_tracks_active_mood`, capped at 50); `POST /music/policy-check` (0 DB queries); `POST /projects/{id}/voiceover/tts` (0 DB queries; calls `TtsProvider` with `TTS_TIMEOUT_SECONDS=15.0`).
  - FFmpeg audio mastering (`audio_filters.py`, arg lists only) runs strictly in worker processes, never inside API requests: EQ presets (`voice_clarity`, `warm`), `sidechaincompress` ducking under voice, and `loudnorm=I=-14.0` target validated within `1.0 LU`.
  - Non-tenant `music_tracks` table has required unique `licence_id` and read-only `SELECT` grants for `reelvani_app` and `reelvani_worker`.
- **Step 7 non-destructive edit engine (`apps/api/app/routers/projects.py`, `apps/worker/worker/tasks/analyze_engine.py`, `apps/web/src/app/studio/[projectId]/edit`)**:
  - Queries per request: `GET /projects/{id}/edl` (1 indexed SELECT); `PUT /projects/{id}/edl` (1 SELECT + 1 optimistic-locked UPDATE); `POST /projects/{id}/analyze` (1 SELECT + 2 INSERTs via `outbox_events`, zero inline FFmpeg/Whisper); `GET /projects/{id}/suggestions` (2 SELECTs); `POST /instructions/preview` (AI Gateway cached + redacted); `POST /suggestions/{sid}/apply` (2 SELECTs + 1 UPDATE).
  - Preview plays **client-side from the 720p proxy video** applying EDL JSON (`in_ms`/`out_ms`, `speed`, `scale()` punch-in keyframes, captions, preview-only `"Tailored for [Business]"`). Zero server renders during editing.
- **Step 6b AI Gateway and admin panel (`apps/api/app/ai/`, `app/routers/admin_ai.py`, `apps/web/src/app/admin/ai`, `scripts/ai_eval/`)**:
  - Single gateway for all 8 capabilities (`transcribe`, `clean_captions`, `translate`, `hook_suggest`, `claim_check`, `edit_instruction_to_ops`, `caption_style_suggest`, `tts`).
  - Cost & resilience: Redis cache keyed by `sha256(task, prompt_version, redacted_input)` (0 cost on hit), 20 s call timeout, 1 JSON validation retry, circuit breaker (5 failures in 60 s -> open, retry after 60 s), per-business daily/monthly budgets + global monthly cap alert at 80 percent, global kill switch (`AI_GLOBAL_ENABLED` + DB flag).
  - Privacy & RLS: phone/email redacted before every LLM call; no video/audio sent to LLMs; Zero-AI Face Lock enforced; admin cost dashboard reads `ai_usage` through narrow rule-`t5` role `reelvani_admin_ro` (`0005_admin_ai_rls_and_flags.py`).
  - Eval baseline (`scripts/ai_eval/run_eval.py`, 50 gu/hi/mr/en cases): `rule_fallback` 100.0% accuracy, 0 micro-USD, 0.039 ms avg.
- **Step 6 job queue and workers (`apps/api/app/routers/jobs.py`, `apps/worker/worker/{queues,dlq,outbox_dispatcher,arq_app,cli}.py`)**:
  - Separate `arq` queues: `media` (SMS, email, usage metering, receipts, cleanup, thumbnails/variants, ZIP building), `asr` (transcription), `render` (heavy video renders).
  - Queries per request: `POST /jobs` (1 idempotency SELECT + 2 count SELECTs + 2 INSERTs in one transaction); `GET /jobs/{id}` (1 indexed SELECT); `GET /jobs/{id}/events` (1 SELECT + Redis pub/sub SSE stream); `POST /jobs/{id}/cancel` (1 SELECT + Redis flag + optional 1 UPDATE).
  - Concurrency & resilience: per-business cap (`WORKER_MAX_JOBS_PER_BUSINESS=2`), global cap (`WORKER_GLOBAL_MAX_RUNNING_JOBS=20`), max 3 attempts with exponential backoff, graceful shutdown requeueing running jobs, DLQ (`dlq:{queue}`) with alert when count > 0 and admin CLI (`dlq-list`, `dlq-requeue`).
  - Outbox dispatcher: `FOR UPDATE SKIP LOCKED` safe across multiple instances, running as low-privilege `reelvani_outbox` (`t5`, narrow policy on `outbox_events` only, never `BYPASSRLS`).
- **Step 5 upload pipeline (`apps/api/app/routers/assets.py`, `apps/worker/worker/tasks/verify_and_process.py`, `apps/web/src/app/studio/{new,clips}`)**:
  - Queries per request: `POST /assets/uploads` (1 INSERT + disk guard + S3 multipart init); `POST /assets/uploads/{id}/complete` (1 SELECT + 1 UPDATE + 1 `outbox_events` INSERT); `GET /assets` (1 indexed SELECT on `assets(business_id, kind, created_at)` capped at 50); `GET /assets/{id}/url` (1 SELECT + local SigV4 signing); `DELETE /assets/{id}` (1 SELECT + 1 UPDATE).
  - Image & caching budget: immutable hashed variant keys (`64/128/256/320/640/1080` in WebP/AVIF/JPEG) served via CDN with `Cache-Control: public, max-age=31536000, immutable`. Lists return **only `320`** (`<= 150 KB`), with `width`/`height`, lazy loading, and blur placeholders. Signed URLs `<= 900 s` (`Cache-Control: no-store` on `/url`).
  - Queue used: `outbox_events` topic `asset.verify_and_process` (magic-byte validation, `ffprobe`, 720p 9:16 low-bitrate proxy transcode, thumbnail, waveform, image variants; never runs inside a request).
- **Step 4 onboarding (`apps/api/app/routers/onboarding.py`, `apps/web/src/app/{intro,sign-in,businesses,start/*}`)**:
  - Queries per request: `GET /me/profile` (1 SELECT via `get_current_user`); `PUT /me/profile` (1 optional unique-email SELECT + 1 UPDATE + optional 1 `outbox_events` INSERT); `GET /businesses` (1 joined SELECT capped at 50); `POST /businesses` (3 writes + 3 default `brand_memory` INSERTs in one transaction); `PUT /businesses/{id}` / `DELETE /businesses/{id}` (1 membership SELECT + 1 business SELECT + 1 UPDATE); `GET /brand-memory` (1 indexed SELECT capped at 50); `PUT /brand-memory` (1 SELECT + upserts in one transaction).
  - Cache keys: none cached for profile/brand-memory mutations yet (Redis read cache with invalidation on write can be added if reads show load; default `Cache-Control: no-store`).
  - Queue used: `outbox_events` topic `auth.email.verify` on email change (never sends email inline).
  - Web: static routes `/`, `/intro`, `/sign-in`, `/sign-in/verify`, `/start/business`, `/start/logo`, `/businesses`; all browser API calls go through `src/lib/api-client.ts` with generated `api-types.ts`.
- **Step 3 phone OTP auth (`apps/api/app/routers/auth.py`, `app/services/auth.py`, `app/deps/auth.py`)**:
  - Queries per request: `POST /auth/otp/request` (1 indexed SELECT on `otp_codes(phone_e164, created_at)` + 3 INSERTs for `otp_codes`, `outbox_events`, `audit_log` in one transaction; 0 inline SMS calls); `POST /auth/otp/verify` (2 SELECTs + up to 3 writes in one transaction); `POST /auth/refresh` (2 SELECTs + 1 UPDATE/INSERT); `POST /auth/logout` (1 SELECT + 1 UPDATE + 1 INSERT); `GET /me` (1 SELECT on `users` + 1 joined SELECT capped at 50 on `business_members` + `businesses`).
  - Cache keys: none cached (sensitive auth data; `Cache-Control: no-store`, `Pragma: no-cache`). Redis used only for hashed rate-limit buckets `rl:otp:phone:<sha256>` and `rl:otp:ip:<sha256>` (TTL 3600 s).
  - Queue used: transactional `outbox_events` topic `otp.sms.send`, handled by `apps/worker/worker/tasks/send_sms.py` (timeout, 1 retry, fallback provider).
  - Metrics tracked: `login_success_rate` and `otp_delivery_avg_ms` / `otp_delivery_last_ms` in `app/services/auth_metrics.py` (aggregate only, zero PII).
- **Step 2 schema and migrations (`0001_phase1_baseline.py`, `0002_auth_refresh_family.py`)**: 22 PostgreSQL 16+ tables (`UUIDv7`, `TIMESTAMPTZ`, `JSONB`, `VARCHAR` + `CHECK`, zero `ENUM`), composite hot-path indexes (`ix_assets_business_kind_created`, `ix_projects_business_updated`, `ix_render_jobs_state_created`, `ix_render_jobs_business_created`, `ix_outbox_events_status_created`, `ix_refresh_tokens_family_id`), `uq_users_email_lower`, seeded plans (`free`, `studio`), `ENABLE` + `FORCE ROW LEVEL SECURITY` on 14 tenant tables using `app.business_id`, narrow DML-only grants for `reelvani_app` and `reelvani_worker`, and `tests/explain_helper.py` index verification helper.
- **Existing Step 1/1b API scaffold (`apps/api/`)**: `GET /health` uses 0 DB queries; `GET /ready` checks `postgres`, `redis`, and `storage` concurrently with bounded timeouts; async `asyncpg` pool configured from env; Redis pool; Brotli/GZip compression; default `Cache-Control: no-store`; outbound `httpx` timeouts/retries; slow-request warnings over 500 ms.
- **Existing web scaffold (`apps/web/`)**: `/` and `/start/business` prerendered statically; 0 API/DB queries (submit is an unwired stub).

## What was done in this task
- Completed **Step 13 (`Security hardening`)** and ticked it in `docs/STATUS.md`:
  - **Rate limits**: added per-IP, per-user, and per-endpoint Redis policies (`RATE_LIMIT_POLICIES`, `resolve_rate_rule`, `enforce_request_rate_limits`) in `apps/api/app/services/rate_limit.py`.
  - **Security headers & CORS**: locked CORS to `SITE_URL` + `ADMIN_URL` (no wildcards), added `Content-Security-Policy: default-src 'none'; frame-ancestors 'none'; base-uri 'none'`, `X-Frame-Options: DENY`, and `Strict-Transport-Security` (staging/prod/HTTPS) alongside `nosniff` and `Referrer-Policy: no-referrer`.
  - **Strict validation**: verified via AST test (`test_every_request_body_model_forbids_extra_fields`) that every request `*Body` model enforces `extra="forbid"`.
  - **Signed URLs & cross-tenant `404`**: verified `<= 900s` clamp, scope mismatch `403`, expiry `403`, tamper `403`, path traversal `400`, and User B getting `404 business_not_found` across Business A endpoints (`test_security_pass.py`). Re-ran all 4 live PG rule `t4` RLS tests.
  - **Antivirus hook & DPDP data rights**: added optional ClamAV TCP `INSTREAM` scanner (`apps/worker/worker/tasks/antivirus.py`, wired in `verify_and_process.py` via `CLAMAV_HOST`/`CLAMAV_PORT`), DPDP export endpoint (`GET /v1/me/export`), and `account.purge` worker handler (`apps/worker/worker/tasks/account_purge.py`).
  - **CI**: added `npm audit --audit-level=high` and `gitleaks/gitleaks-action@v2` secret-scan job alongside `pip-audit`, OpenAPI diff check, and `dart-client` job.
  - **Docs**: updated `docs/SECURITY.md` with threat model summary, all 12 non-tenant tables (rule `t6`), both cross-tenant job roles (rule `t5`), and launch checklist.
- Verified: API `100 passed, 86 warnings in 6.44s` (`ruff` clean, `mypy` 82 files clean); worker `32 passed in 7.68s` (`ruff` clean, `mypy` 29 files clean); OpenAPI `56 paths` (`OPENAPI_TS_EXIT=0`); `check_env_names.py` `ok`; `em_dash_clean`.

## What is next
1. Proceed to **Step 14 (`Observability and load testing`)**, **Step 15 (`Deployment on Hostinger VPS`)**, or commit/push all verified changes.
2. Provide `docs/schema/phase1-schema.sql` (Entry 63) if you want those remaining schema additions migrated.
3. Add `/tickets` (Prompt 17) when ready to wire its `Idempotency-Key` and complete Step 8 of `smoke_full_flow.py`.
