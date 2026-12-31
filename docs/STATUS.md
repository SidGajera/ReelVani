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
- [ ] 12 Plans, quota and usage
- [ ] 13 Security hardening
- [ ] 14 Observability and load testing
- [ ] 15 Deployment on Hostinger VPS
- [ ] 15b Export, backup and portability kit
- [ ] 15c Offsite backups and move-out plan

## Performance
- **Step 11 delivery UI & API (`apps/web/src/app/studio/*`, `apps/api/app/routers/{projects,jobs,assets}.py`, `apps/web/lighthouserc.json`)**:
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
- Created `scripts/smoke_full_flow.py` (plain stdlib HTTP, `SMOKE_BASE_URL` env, echoed `X-Request-ID` printed on every step, exits non-zero on first failure, reusable for Prompt 15 and Prompt 18 post-deploy smoke checks).
- Ran `scripts/smoke_full_flow.py` live against real API, dispatcher, `arq` media/render workers, PostgreSQL, Memurai, and FFmpeg 8.0.1:
  - **Steps 1 to 7 all PASSED live** (OTP + `/me`, profile + 2 businesses + switch, resumable 5s upload -> `ready`, project + analyze + suggestion apply, Generate -> `done` `1080x1920` `aac` `5.00s` in `6.47s`, cancel second job `kept_existing_outputs=True`, Free quota hit `402 quota_exceeded`).
  - **Step 8 (`POST /tickets`) honestly exited `1`** (`HTTP 404`, `request_id=smoke-aa56710c344d4728`) because support tickets (Prompt 17) and account deletion (Step 9, Prompt 16/18) are not implemented yet.
- Stopped all 4 smoke daemons cleanly. `ruff check scripts/smoke_full_flow.py`: `All checks passed!`; `check_env_names.py`: `ok`; `em-dash-check`: `clean`.

## What is next
1. Once Prompt 16/17/18 add `/tickets`, `/admin/tickets/{id}/replies`, and `/me/delete-account`, re-run `scripts/smoke_full_flow.py` for full 9/9 green pass (Prompt 15 & 18 post-deploy gate).
2. Note: `POST /projects/{id}/analyze` still uses the stubbed `asr.transcribe` worker (`failed / not_implemented`), so Step 4 falls back cleanly to `POST /projects/{id}/instructions/preview` when suggestions are empty.
3. Proceed to **Step 12 (`Plans, quota and usage`)** or commit/push when ready.
