# STATUS: ReelVani Phase 1 checklist

Updated at the end of every task with what was done, what is next, and its `Performance` budget note (queries per request, cache keys, queue used).

## Playbook checklist (all unchecked)
- [ ] 0 Project rules (`AGENTS.md`)
- [ ] 1 Monorepo, config, shared contracts
- [ ] 1b Switch scaffold from MySQL to PostgreSQL
- [ ] 2 Database schema and migrations
- [ ] 3 Phone OTP authentication
- [ ] 4 Business details, logo, brand memory and onboarding UI
- [ ] 5 Upload pipeline
- [ ] 6 Job queue and workers
- [ ] 6b AI Gateway and admin panel
- [ ] 7 Edit engine and analysis
- [ ] 8 Voiceover, captions and audio
- [ ] 9 Render pipeline
- [ ] 10 Policy Shield and Face Lock
- [ ] 11 Progress, download and share UI
- [ ] 12 Plans, quota and usage
- [ ] 13 Security hardening
- [ ] 14 Observability and load testing
- [ ] 15 Deployment on Hostinger VPS
- [ ] 15b Export, backup and portability kit
- [ ] 15c Offsite backups and move-out plan

## Performance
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
- Updated `AGENTS.md` stack rule per latest direction: customer mobile app is **Flutter** (`apps/mobile`, Riverpod + `dio` OpenAPI-generated Dart client), **Next.js** (`apps/web`) is **only** for the landing page and admin panel, and the **API is the product** (finish and test every feature via API before Flutter screens).
- Built **Step 9: Render pipeline** (`P1-21` partial retry, `POST /projects/{id}/generate`):
  - API (`apps/api/app/schemas/render.py`, `services/render.py`, `routers/render.py`): `POST /projects/{project_id}/generate` (idempotency first, Policy Shield `409` block check, atomic `FOR UPDATE` quota check with `402` on Free 3/month, Studio unlimited `watermark_free=true`, creates 1 `render_job` + 1 `render_output` per option up to 10 outputs, writes `outbox_events` `render.job` + `audit_log` `export.generate_requested`, includes reassurance line) and `POST /jobs/{job_id}/retry-failed` (P1-21 targeted retry keeping `done` outputs). Added `queued` transition from `partial` in both API and worker state machines.
  - Config (`apps/api/app/core/config.py`, `.env.example`): `RENDER_JOB_TIMEOUT_SECONDS=180`, `RENDER_MEMORY_LIMIT_MB=1024`, `RENDER_FFMPEG_THREADS=2`, `RENDER_SCRATCH_ROOT`.
  - Worker (`apps/worker/worker/tasks/render.py`, `apps/worker/worker/fair_queue.py`): refuses `/proxy.mp4` sources, builds single arg-list FFmpeg filter graph (cuts, speed, punch-in crop, `libass` captions with Noto fonts + gold `kesar`, logo overlay, EQ/ducking/`-14 LUFS`, H.264 High/AAC/`1080x1920`/`30 fps`/`+faststart`/CRF 20/`veryfast`), hard-blocks `"Tailored for"` in exports, adds Reelvani mark on Free plan only, parses `-progress pipe:1`, renders each output independently (`partial` state), enforces timeout/POSIX memory limit/runaway kill, always cleans scratch in `finally`, and provides fair per-business round-robin queue + queue-wait metrics.
  - Tests: `apps/api/tests/test_generate.py` and `apps/worker/tests/test_render.py` (including real FFmpeg 8.0.1 5-second golden-file render checking duration, resolution, codec/profile, fps, and loudness within `1.0 LU`, plus partial failure + retry, cancel mid-run, timeout, proxy guard, and fair queue metrics).
  - Synced OpenAPI (`41 paths`), `api-types.ts`, and `docs/API.md`.

## What is next
1. Unblock live PostgreSQL + Redis verification (see `docs/VERIFY_LOG.md`) before marking Steps 1 to 9 done in `docs/STATUS.md`.
2. Proceed to **Step 10 (`Policy Shield and Face Lock`)**, **Step 12 (`Plans, quota and usage`)**, or scaffold `apps/mobile` (Flutter) once API features are complete.
3. Optional cleanup: confirm whether existing customer routes in `apps/web` should be removed now that Next.js is landing page + admin panel only.
