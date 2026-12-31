# API Reference (Scaffold)

Base URL is configured exclusively via env (`API_PUBLIC_URL` / `NEXT_PUBLIC_API_URL`).
Interactive docs (`/docs`, `/redoc`) are disabled when `APP_ENV=production`.

## Standard headers
- `X-Request-ID`: accepted from incoming request or generated as a UUID hex; echoed on every response and included in every JSON log line.
- `X-Response-Time-Ms`: server processing time in milliseconds. Requests slower than `SLOW_REQUEST_THRESHOLD_MS` (default `500` ms) log a `WARNING` with `"slow_request": true`.
- `Cache-Control`: defaults to `no-store` for API responses. Public or cacheable GET endpoints override explicitly with `Cache-Control` and `ETag`.
- `X-Content-Type-Options`: `nosniff`.
- `Referrer-Policy`: `no-referrer`.
- `Content-Encoding`: `br` (Brotli) or `gzip` for eligible responses >= 500 bytes.

## Error format (RFC 9457 Problem Details)
All API errors return `application/problem+json` matching `packages/shared-contracts/error.schema.json`:
```json
{
  "type": "urn:reelvani:error:validation_error",
  "title": "Check the highlighted fields",
  "status": 422,
  "code": "validation_error",
  "request_id": "...",
  "errors": [{ "field": "name", "message": "Field required" }]
}
```
Stack traces, SQL queries, and secrets never appear in API responses.

## Endpoints currently implemented

### `GET /health` (liveness)
Also aliased at `GET /api/v1/health`. Does not hit external dependencies.
- `200 OK`: `{ "status": "ok" }`

### `GET /ready` (readiness)
Also aliased at `GET /api/v1/health/deep`. Checks PostgreSQL (`SELECT 1`), Redis (`PING`), and storage (`local` directory R/W or `s3` `head_bucket`) concurrently with bounded timeouts. Server-side JSON logs record exception class and password-redacted messages; HTTP responses stay generic (`"unreachable"` / `"timeout"`).
- `200 OK` when all checks pass:
```json
{
  "status": "ok",
  "env": "development",
  "storage_driver": "local",
  "checks": {
    "postgres": { "status": "ok", "detail": "ok" },
    "redis": { "status": "ok", "detail": "ok" },
    "storage": { "status": "ok", "detail": "ok" }
  }
}
```
- `503 Service Unavailable` when any dependency fails (`"status": "degraded"`).

### `POST /auth/otp/request` (P1-00)
Queues a 6-digit phone OTP via transactional outbox (`outbox_events.topic = "otp.sms.send"`). Never calls an SMS provider inline inside the request. Enforces per-phone and per-IP Redis rate limits and a 30-second resend cooldown. Always returns `Cache-Control: no-store`.
- `202 Accepted`: `{ "status": "queued", "expires_in_seconds": 300, "resend_after_seconds": 30 }`
- `429 Too Many Requests`: `otp_cooldown` or `rate_limited` (with `Retry-After` header)

### `POST /auth/otp/verify` (P1-00b)
Verifies the 6-digit OTP in constant time (max 5 attempts, 5-minute TTL). On first verify, creates only the `users` row (`phone_e164`). Personal profile and business profile forms come after login. Issues a 15-minute access JWT and a 30-day opaque rotating refresh token (stored HMAC-hashed with `family_id`).
- `200 OK`: `{ "access_token": "...", "refresh_token": "...", "token_type": "bearer", "expires_in_seconds": 900, "is_new_user": true }`
- `401 Unauthorized`: `otp_invalid` or `otp_expired`
- `429 Too Many Requests`: `otp_locked`

### `POST /auth/refresh`
Rotates the refresh token within the same `family_id` and returns a new 15-minute access JWT. If a previously rotated/revoked refresh token is reused, the entire `family_id` is revoked immediately and an `auth.refresh.reuse_detected` audit log row is recorded.
- `200 OK`: `TokenPairResponse` (`is_new_user: false`)
- `401 Unauthorized`: `refresh_invalid`, `refresh_expired`, `refresh_token_reused`, or `account_inactive`

### `POST /auth/logout`
Revokes the supplied refresh token and writes an `auth.logout` audit log row.
- `200 OK`: `{ "status": "logged_out" }`

### `GET /me`
Requires `Authorization: Bearer <access_jwt>`. Returns personal profile fields and accessible businesses (`business_members`).
- `200 OK`: `MeResponse`
- `401 Unauthorized`: `not_authenticated`, `token_expired`, `token_invalid`, or `account_inactive`

### Active business header (`X-Business-Id`)
All business-scoped endpoints use the `get_current_business` dependency, which validates `X-Business-Id` against `business_members` for the signed-in user (`400` if missing, `404` if invalid or not a member) and runs `set_config('app.business_id', :id, true)` for the request transaction so PostgreSQL RLS enforces the second lock.

### Step 4 onboarding endpoints (`apps/api/app/routers/onboarding.py`)
- `GET /me/profile`: returns personal profile (`first_name`, `last_name`, `email`, `email_verified`, pre-filled `phone_e164` with `phone_verified: true`, `language`).
- `PUT /me/profile`: updates personal fields only; changing `email` checks case-insensitive uniqueness (`409` on conflict), clears `email_verified_at`, and queues `outbox_events` (`topic="auth.email.verify"`).
- `GET /businesses`: lists active businesses for the user (`business_members`, capped at 50).
- `POST /businesses`: creates business + `owner` membership, checks WCAG AA contrast on `brand_tint_hex` if given, and seeds category default `brand_memory` rows (`tone`, `caption_style`, and locked `"Never blame customers"`).
- `PUT /businesses/{business_id}`: updates business details (owner/member check, `404` if not a member).
- `DELETE /businesses/{business_id}`: soft-deletes (archives) the business (`204`).
- `POST /businesses/{business_id}/logo`: wired to Step 5 presigned PUT URL generation (checks membership, disk guard, saves WCAG AA `brand_tint_hex`, creates `assets` row in `uploading`).
- `GET /brand-memory` & `PUT /brand-memory`: active-business scoped via `get_current_business` (`X-Business-Id`).

### Step 5 media upload and gallery endpoints (`apps/api/app/routers/assets.py`)
All scoped by `get_current_business` (`X-Business-Id` + PostgreSQL RLS). Video bytes never pass through the API.
- `POST /assets/uploads` (`201`): enforces disk guard (warn 70%, reject 85%), validates declared MIME/size/duration (max 500 MB, max 3 min for `source_video`; jpg/png/webp for images), creates `assets` row in `uploading`, returns S3 multipart `upload_id` and presigned part URLs (`<= 15 min`).
- `POST /assets/uploads/{asset_id}/complete` (`200`): completes multipart upload and queues `outbox_events` (`topic="asset.verify_and_process"`) for worker magic-byte check, `ffprobe`, proxy transcode (720p 9:16), thumbnail, waveform, and immutable image variants (`64/128/256/320/640/1080` WebP/AVIF/JPEG).
- `GET /assets` (`200`): paginated (max 50), optional `kind` filter; returns `width`, `height`, `blur_placeholder`, and **only the `320` variant** (`<= 150 KB` budget).
- `GET /assets/{asset_id}/url` (`200`): signed GET URL (`<= 900 s`, `404` if cross-tenant).
- `DELETE /assets/{asset_id}` (`204`): soft delete (`deleted_at`).

### Step 6 job queue, SSE progress, and cancel endpoints (`apps/api/app/routers/jobs.py`)
All scoped by `get_current_business` (`X-Business-Id` + PostgreSQL RLS). `render_jobs` is the source of truth; Redis (`arq` queues `media`, `asr`, `render`) only carries work.
- `POST /jobs` (`202` created, `200` duplicate idempotency key): double tap never creates two jobs; checks per-business concurrency cap (default `2`) and returns `queue_position` when capped. Writes `outbox_events` (`queue.{queue}.job`) in the same DB transaction.
- `GET /jobs/{job_id}` (`200`): polling fallback returning `state`, `progress_pct`, `stage`, `attempt`, `error_code`, and `friendly_message`.
- `GET /jobs/{job_id}/events` (`text/event-stream`): Server-Sent Events streaming Redis pub/sub updates until terminal state (`done`, `failed`, `cancelled`).
- `POST /jobs/{job_id}/cancel` (`200`): sets `job:{id}:cancel` flag in Redis so the worker stops between stages while keeping completed files (`kept_existing_outputs: true`).

### Step 6b Admin AI Gateway endpoints (`apps/api/app/routers/admin_ai.py`)
Separate `admin_users` role (MFA required) + CSRF token required on every state-changing write. API keys stay ONLY in server env (`chmod 600`); endpoints return ONLY `key_set` and `key_last4`. Every change writes an `audit_log` row.
- `GET /admin/ai/providers` & `PUT /admin/ai/providers/{provider}`: enable/disable `openai`, `gemini`, or `claude` immediately with no deploy.
- `POST /admin/ai/providers/{provider}/test`: connection probe using server env key.
- `GET /admin/ai/routes` & `PUT /admin/ai/routes/{task}`: ordered provider list per task + `"rule-based fallback will be used"` warning when zero enabled providers exist.
- `PUT /admin/ai/kill-switch`: global AI kill switch forcing rule-based fallbacks.
- `GET /admin/ai/dashboard`: cost/cap alert at 80 percent, missing-provider warnings, provider statuses, and routes. Reads `ai_usage` via rule-`t5` `reelvani_admin_ro` role.

### Step 7 non-destructive edit engine (`apps/api/app/routers/projects.py`)
All scoped by `get_current_business` (`X-Business-Id` + PostgreSQL RLS). EDL schema exported to `packages/shared-contracts/edl.schema.json` (`overlays.tailored_for_mark.preview_only` hard-locked to `true`).
- `GET /projects/{project_id}/edl`: returns `edl_version` and `edl` JSON.
- `PUT /projects/{project_id}/edl`: saves EDL with optimistic locking (`expected_edl_version`; returns `409 edl_version_conflict` if stale).
- `POST /projects/{project_id}/analyze`: queues Whisper transcription (`asr.transcribe`) + silence/jump-cut/punch-in/hook check via `outbox_events`.
- `GET /projects/{project_id}/suggestions`: returns analysis suggestions and P1-16 hook score/fix.
- `POST /projects/{project_id}/instructions/preview`: converts typed edit instructions (`"cut the pauses"`, `"zoom on the price"`) via AI Gateway `edit_instruction_to_ops` into an approval preview.
- `POST /projects/{project_id}/suggestions/{sid}/apply`: applies an approved suggestion non-destructively onto `projects.edl_json` and bumps `edl_version`.

### Step 8 voiceover, captions, and audio (`apps/api/app/routers/audio.py`)
All project-scoped routes use `get_current_business` (`X-Business-Id` + PostgreSQL RLS). Caption style presets include gold `kesar` (`#F59E0B`), and burn-in selects `Noto Sans Gujarati` / `Noto Sans Devanagari` / `Plus Jakarta Sans`.
- `GET /projects/{project_id}/captions.srt`: exports timed EDL captions as UTF-8 SubRip (`.srt`) with `X-Caption-Font` header.
- `GET /music-tracks`: lists active licensed tracks from `music_tracks` (verified unique `licence_id`, max 50).
- `POST /music/policy-check`: Policy Shield warning when an uploaded music track has no `licence_id`.
- `POST /projects/{project_id}/voiceover/tts`: narration TTS behind `TtsProvider` env selection (`TTS_PROVIDER`). Zero-AI Face Lock enforced: requires explicit `user_confirmed_narration=true`, refuses `voice_clone_requested=true`, and returns a labeled narration response.

### Step 9 render pipeline (`apps/api/app/routers/render.py`)
All scoped by `get_current_business` (`X-Business-Id` + PostgreSQL RLS).
- `POST /projects/{project_id}/generate` (`202` created, `200` duplicate `idempotency_key`): checks idempotency first, then Policy Shield (blocks on latest `result='block'`, `409`), then atomic plan quota (`SELECT ... FOR UPDATE` on `businesses`; `402` when Free 3/month reached; Studio unlimited and `watermark_free=true`). Creates 1 `render_job` and 1 `render_output` per option (`reel_9_16` always on, `square_1_1`, `cover_with_logo`, `srt`, `mp3`, `hindi_version`, `english_version`, 3 `hook_variants`), queues `outbox_events` (`topic="render.job"`), and writes `audit_log` (`export.generate_requested`). Includes reassurance line: `"Nothing posts without your approval. Easy undo anytime."`.
- `POST /jobs/{job_id}/retry-failed` (`202`): P1-21 targeted retry resetting only `failed` `render_output` rows back to `queued` while keeping `done` outputs intact, enqueueing `outbox_events` with `only_output_ids`.

### Step 10 Policy Shield and Face Lock (`apps/api/app/routers/policy.py`)
All scoped by `get_current_business` (`X-Business-Id` + PostgreSQL RLS). Configurable rules file at `apps/api/app/policy/rules.json`. `warn` never blocks export; `block` stops `POST /projects/{id}/generate` with `409`.
- `POST /projects/{project_id}/policy-check` (`200`): checks music licence against `music_tracks`, risky claims (health cures, guaranteed results, unproven organic claims) and customer-blame copy via LLM-free keyword/regex pass (English, Hindi, Gujarati), and Zero-AI Face Lock (flags AI-generated visuals, voice cloning, and TTS narration). Stores a new `policy_checks` row on every run so users can fix and re-check.
- `GET /projects/{project_id}/policy-check` (`200`): returns the latest saved `policy_checks` row (`404` if none run yet).

### Step 11 delivery, progress, download, share, and Your Studio (`apps/api/app/routers/{projects,jobs,assets}.py`)
All business-scoped endpoints use `get_current_business` (`X-Business-Id` + PostgreSQL RLS). Storage URLs remain strictly `<= 900` seconds.
- `GET /projects` (`200`): lists recent non-deleted projects for Your Studio (`P1-23`), indexed on `ix_projects_business_updated`, capped at 50.
- `GET /jobs/{job_id}` (`200`): now includes per-output `outputs[]` (`id`, `kind`, `variant`, `state`, `asset_id`, `error_code`, `progress_pct`).
- `POST /jobs/{job_id}/download-all` (`202`): enqueues `outbox_events` (`topic="export.zip_build"`) to build a ZIP in the worker (never inline in the request).
- `GET /assets/{asset_id}/url?download=1` (`200`): returns `<= 900s` signed URL with `Content-Disposition: attachment; filename="..."`.
- `POST /assets/{asset_id}/share-link` (`200`): mints a 7-day HMAC-signed opaque share link (`audit_log` `export.share_link_created`) with reassurance `"Nothing posts without your approval. Easy undo anytime."`.
- `GET /share/{token}` (`307`): resolves valid 7-day token into a fresh `<= 900s` signed storage redirect (`403` on tampered/expired token).

## OpenAPI contract sync
Export the FastAPI schema and regenerate TypeScript types for `apps/web`:
```bash
bash scripts/openapi-sync.sh
```
Outputs:
- `packages/shared-contracts/openapi.json`
- `packages/shared-contracts/api-types.ts`
- `apps/web/src/lib/api-types.ts`

## Performance budgets
- Reads: p95 under 300 ms.
- Writes: p95 under 500 ms.
- List pagination: cursor-based, max 50 items per page.
