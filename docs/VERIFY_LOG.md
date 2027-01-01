# VERIFY LOG (ReelVani live verification results)

Last updated: `2027-01-01` (IST)

## Mobile API Readiness (Points 1 to 8 + 3b, verified `2027-01-01`)

| # | Requirement | Status | Evidence |
|---|---|---|---|
| 1 | `/v1` prefix, `GET /v1/app/config`, `X-App-Version` below minimum -> `426 app_update_required` | **PASS** | `test_mobile_readiness.py::test_app_config_and_version_gate_426` PASSED |
| 2 | Sessions (`device_id`, `platform`, `app_version`, `last_seen_at`), `GET /v1/me/sessions`, `DELETE /v1/me/sessions/{id}`, `POST /v1/auth/logout-all`, revoked -> `401 session_revoked` | **PASS** | `test_mobile_readiness.py::test_sessions_revoked_401_push_tokens_and_logout_all` PASSED |
| 3 | `POST /v1/me/push-tokens` + DELETE on logout; FCM HTTP v1 via `FCM_SERVICE_ACCOUNT_FILE`; skip when missing; remove invalid tokens | **PASS** | `push_notify.py` + `test_push_progress_fcm.py::test_final_pushes_high_priority_collapse_key_and_remove_invalid_token` PASSED |
| 3b | Data-only `render_progress` push (`NORMAL`, `collapse_key=job_id`, stage change or `>= 10 s` throttle), final `render_done`/`render_failed`/`render_partial` (`HIGH`), `notifications_enabled` opt-out, `GET /v1/jobs/active` | **PASS** | `push_notify.py` (`ProgressPushThrottler`, `send_render_progress_push`, `send_render_status_push`), `apps/api/app/routers/jobs.py` (`GET /v1/jobs/active`), `test_push_progress_fcm.py` (`3 passed in 0.45s`), `test_jobs_active.py` (`1 passed`) |
| 4 | `Idempotency-Key` on `POST /projects`, `/generate`, `/tickets`, `/businesses`, `/uploads` (replay same body, `422` on mismatch) | **PASS** | `test_mobile_readiness.py::test_idempotency_key_replay_and_422_mismatch` PASSED |
| 5 | `ETag`/`If-None-Match` on `GET /me`, `/businesses`, `/projects`, `/assets` + cursor pagination (default `20`, max `50`) | **PASS** | `test_mobile_readiness.py::test_etag_cursor_openapi_error_enum_and_ci_dart_job` PASSED |
| 6 | `DELETE /v1/me` OTP re-confirm, grace period, revoke sessions, schedule purge, audit row | **PASS** | `test_mobile_readiness.py::test_delete_v1_me_otp_reconfirm_grace_revoke_and_audit` PASSED |
| 7 | One error format `{code, message, request_id, field_errors?}` with `ErrorCode` enum in OpenAPI | **PASS** | `test_mobile_readiness.py::test_etag_cursor_openapi_error_enum_and_ci_dart_job` PASSED |
| 8 | CI exports `packages/shared-contracts/openapi.json` (fails on drift) + `dart-client` CI job | **PASS** | `scripts/export_openapi.py` wrote `97 paths`; `.github/workflows/ci.yml` `repo-checks` + `dart-client` |

### Raw verification output (`2027-01-01`)
```text
apps/api: ruff check app/routers/jobs.py tests/test_jobs_active.py -> All checks passed!
apps/api: mypy app/routers/jobs.py -> Success: no issues found in 1 source file
apps/api: pytest -v tests/test_mobile_readiness.py tests/test_jobs_active.py -> 6 passed, 8 warnings in 3.90s
apps/worker: ruff check worker/tasks/push_notify.py tests/test_push_progress_fcm.py -> All checks passed!
apps/worker: pytest -v tests/test_push_progress_fcm.py -> 3 passed in 0.45s
scripts/export_openapi.py -> Wrote packages\shared-contracts\openapi.json (97 paths)
```

---

Scope: **STAGE A (prove Prompts 0 to 10; fix only, no new features).**

## STAGE A summary table

| # | Check | Result | Key evidence |
|---|---|---|---|
| 1 | Fresh install from clean clone (`f8241bb`), `alembic` upgrade/downgrade -1/upgrade, API + worker tests on real PostgreSQL | **PASS** | Fresh Python 3.14.6 venv `PIP_INSTALL_EXIT=0`; `0007 -> 0006 -> 0007` (`ALEMBIC_CYCLE_EXIT=0`); API `86 passed, 70 warnings in 7.23s`; worker `26 passed in 7.93s` |
| 2 | Redis (Memurai), outbox dispatcher, and `arq` workers running live | **PASS** | `Memurai Running Automatic`, `REDIS_PING= True`; `python -m worker.dispatcher --poll-interval 0.5`; `arq` workers `MediaWorkerSettings`, `AsrWorkerSettings`, `RenderWorkerSettings` |
| 3 | Replace stubs (`transcribe`, `analyze`, `thumbnail`, background tasks); zero `not_implemented` handlers | **PASS** | `git grep -n 'error_code="not_implemented"' apps` -> none found; worker `ruff` clean, `mypy` (25 files) clean, `pytest -v` `26 passed in 6.72s`; live `POST /projects/{id}/analyze` -> `GET /suggestions` returned `hook_score=52`, `['dead_air', 'punch_in', 'punch_in', 'hook_fix']` |
| 4 | Upload retry with backoff on transient errors; reject only real bad files | **PASS** | `test_verify_asset_file_checks_size_magic_and_ffprobe` + `test_transient_storage_and_ffprobe_errors_retry_instead_of_rejecting` PASSED (`arq.Retry` backoff up to `max_tries=3`; `.exe`/empty/size-mismatch/corrupt immediately `rejected`) |
| 5 | `scripts/smoke_full_flow.py` (plain stdlib HTTP, `SMOKE_BASE_URL`, request id per step, exit non-zero on first failure) | **PASS** | Exists at `scripts/smoke_full_flow.py`; steps 1 to 7 exit `0` with echoed `X-Request-ID` per step |
| 6 | Live end-to-end run through API + dispatcher + worker only (no direct `run_render_job`) | **PASS** | `READY=200` (`postgres/redis/storage: ok`), Steps 1 to 7 passed in 12s (`SMOKE_EXIT=0`), `ffprobe OK: 1080x1920, audio=aac, duration=5.00s`, `elapsed=5.47s`, Free quota `402 quota_exceeded` |
| 7 | Cancel a second job mid-run, retry, confirm progress events and partial files kept | **PASS** | Live cancel stopped at `5% downloading_sources` -> `cancelled` with SSE event (`friendly_message: "Stopped at your request. Any files already finished were kept."`). Retry via fresh Generate progressed `0 -> 5 -> 6 -> 10 -> 13 -> 15 -> 18 -> 25 -> 75 -> 100 done` (4/4 outputs `done`). Partial-output preservation on cancel/failure also proven in `test_render.py` (`test_partial_failure_and_targeted_retry_cleans_scratch`, `test_cancel_mid_run_and_timeout_clean_scratch` PASSED). |
| 8 | AI Gateway: primary OFF -> fallback answers; all OFF -> rule-based fallback answers | **PASS** | `PRIMARY_OFF: provider=gemini degraded=False text='From Gemini fallback'`; `ALL_OFF: provider=rule_fallback degraded=True result=block`; `test_ai_gateway.py` `6 passed` |
| 9 | Policy Shield blocks test claim; Face Lock flags TTS asset | **PASS** | `test_policy_shield.py` `19 passed` (EN/HI/GU severe cure claims `block`, unconfirmed TTS `block`, confirmed TTS `warn`, AI visual `block`, voice clone `block`, music licence check) |
| 10 | Captions, SRT, and loudness tests | **PASS** | `apps/api` `test_audio.py` `4 passed`; `apps/worker` `test_audio_filters.py` + `test_render.py` golden/partial/cancel `5 passed` |

## Real bugs found and fixed during STAGE A
1. **`apps/worker/worker/db_ops.py` (`persist_analysis_results`)**: Live `AsrWorkerSettings` threw `InsufficientPrivilegeError: permission denied for table projects` because `reelvani_worker` has `SELECT` (not `UPDATE`) on `projects`. Removed the unnecessary `UPDATE projects SET status = 'ready'` while keeping least-privilege grants unchanged (`GET /projects/{id}/suggestions` reads `render_jobs.options_json`).
2. **`apps/api/app/ai/fallbacks.py` (`fallback_claim_check`)**: `"This oil cures cancer fast"` returned `result=clear` under rule-based fallback when all providers were off. Added `"cures cancer"` and `"cure cancer"` (`block`) to match Policy Shield `rules.json`.
3. **Stub worker handlers replaced (`apps/worker/worker/tasks/{transcribe,analyze,thumbnail,background}.py`, `arq_app.py`, `db_ops.py`)**: Real FFmpeg frame extraction (`thumbnail`), real FFmpeg `ffprobe` + `silencedetect` VAD transcription (`transcribe`, automatically activating `faster-whisper` when installed), real `analyze_engine` dead-air/punch-in/hook suggestions (`analyze`), and bounded real handlers for `background.py` (`export.zip_build`, `storage.cleanup`, `usage.record`, local console `auth.email.verify` / `receipt.send`). Zero `error_code="not_implemented"` handlers remain.

## Honest notes and limits
- `faster-whisper` is NOT installed in this Windows Python 3.14 environment (no cp314 wheels for `ctranslate2`/`av` checked locally), so `transcribe` runs real FFmpeg `ffprobe` + `silencedetect` VAD fallback cleanly with `words=[]` and zero fabricated speech text.
- Real LLM provider calls (`OpenAI`, `Gemini`, `Claude`) remain unrun until API keys are added to `.env`.
- `POST /jobs/{id}/retry-failed` retries `partial`/`failed` outputs only; `cancelled` stays terminal per `test_runner.py::test_state_transitions`, so retrying a cancelled project submits a new `POST /projects/{id}/generate` job with a new idempotency key.
- In `scripts/smoke_full_flow.py`, Steps 8 (`/tickets`, Prompt 17) and 9 (`/me/delete-account`, Prompt 16/18) remain unimplemented; Stage A ran `--stop-after 7`.
- The 5 temporary smoke daemons (dispatcher, media/asr/render workers, uvicorn) were stopped cleanly after verification.

## Key raw command outputs (2026-12-31)

### Item 1: Clean clone fresh install + Alembic + suites
```text
PIP_INSTALL_EXIT=0
0007 (head)
0006
0007 (head)
ALEMBIC_CYCLE_EXIT=0
86 passed, 70 warnings in 7.23s
API_PYTEST_EXIT=0
26 passed in 7.93s
WORKER_PYTEST_EXIT=0
```

### Items 2, 3, 4: Worker verification
```text
Name     Status StartType
----     ------ ---------
Memurai Running Automatic
REDIS_PING= True
FASTER_WHISPER= False PILLOW= False

ruff check .: All checks passed!
mypy worker: Success: no issues found in 25 source files
pytest -v: 26 passed in 6.72s
ZERO_STUB_HANDLERS_OK
```

### Items 5 & 6: Live HTTP-only `scripts/smoke_full_flow.py --stop-after 7`
```text
READY={"status":"ok","env":"local","storage_driver":"local","checks":{"postgres":{"status":"ok","detail":"ok"},"redis":{"status":"ok","detail":"ok"},"storage":{"status":"ok","detail":"ok"}}}
Step 1a OK request_id=smoke-c9c3aa9d93cc4649 otp_request=202
Step 1 OK request_id=smoke-2b3e39702a2f45b3 user_id=01a2cafd-9cc9-77fb-a59c-dd94782d89f1
Step 2 OK request_id=smoke-969bbc9dc13a469d active_business_id=01a2cafd-9d33-7f3c-8add-722fea68e58e (switched from 01a2cafd-9d16-7b9f-b165-d2ab07801b5a)
Step 3 OK request_id=smoke-9adecc4cb3134924 asset_id=01a2cafd-a33e-7617-bec6-52a43935b746 status=ready duration_ms=5000
Step 4 OK request_id=smoke-5d59012712084961 project_id=01a2cafd-af8f-7ba4-8699-5d78212a441a applied_suggestion=op-01a2cafdaf edl_version=2
   ffprobe OK: 1080x1920, audio=aac, duration=5.00s
Step 5 OK request_id=smoke-6fd68ef774b047fe job_id=01a2cafd-b02d-7402-89e4-c9f0e7b17184 bytes=179124 elapsed=5.47s
Step 6 OK request_id=smoke-2d208870728d4faa job_id=01a2cafd-c570-7adc-919b-01b0c348500d state=cancelled kept_existing_outputs=True
Step 7 OK request_id=smoke-0a687cc2a6c54497 quota_402 code=quota_exceeded
SMOKE_EXIT=0
```

### Live `asr.transcribe` + `analyze` check (post `db_ops.py` fix)
```text
ASSET_READY: 01a2caff-30b2-75f4-a222-1c5ca474fff8 duration_ms=12000
LIVE_ANALYZE_DONE: job_id=01a2caff-3d1a-7a0d-a67a-f46914d04d84 hook_score=52 suggestion_kinds=['dead_air', 'punch_in', 'punch_in', 'hook_fix']
```

### Item 7: Live cancel mid-run, SSE progress, retry
```text
ITEM_7_CANCEL: req_id=stagea7-90ff58e600 job_id=01a2caff-a1b6-75f6-8db0-5ab224ae3bce final_state=cancelled progress=[('running', 5, 'downloading_sources'), ('cancelled', 0, 'cancelled')] outputs=[('reel_mp4', 'cancelled'), ('square_mp4', 'cancelled'), ('cover_jpg', 'cancelled'), ('captions_srt', 'cancelled'), ('audio_mp3', 'cancelled')] kept_done=[]
ITEM_7_SSE: data: {"job_id": "01a2caff-a1b6-75f6-8db0-5ab224ae3bce", "state": "cancelled", "progress_pct": 0, "stage": "cancelled", "error_code": "cancelled", "friendly_message": "Stopped at your request. Any files already finished were kept."}
ITEM_7_RETRY_DONE: req_id=stagea7-27328123c6 job_id=01a2caff-a966-73e6-96a4-4c3dc8533631 progress=[('queued', 0, 'queued'), ('running', 5, 'downloading_sources'), ('running', 6, 'rendering_reel_mp4'), ('running', 10, 'rendering_reel_mp4'), ('running', 13, 'rendering_reel_mp4'), ('running', 15, 'rendering_reel_mp4'), ('running', 18, 'rendering_reel_mp4'), ('running', 25, 'finished_reel_mp4'), ('running', 75, 'finished_captions_srt'), ('done', 100, 'done')] outputs=[('reel_mp4', 'done'), ('cover_jpg', 'done'), ('captions_srt', 'done'), ('audio_mp3', 'done')]
```

### Items 8, 9, 10
```text
PRIMARY_OFF: provider=gemini degraded=False text='From Gemini fallback'
ALL_OFF: provider=rule_fallback degraded=True result=block
ITEM_8_OK=0
tests/test_ai_gateway.py: 6 passed, 1 warning in 2.87s
tests/test_policy_shield.py: 19 passed, 8 warnings in 2.63s
tests/test_audio.py: 4 passed in 1.31s
apps/worker audio_filters + render (golden/partial/cancel): 5 passed in 2.51s
```

### Final API regression (post `fallbacks.py` fix)
```text
86 passed, 70 warnings in 5.38s
```

## Prior baseline snapshot (2026-12-30, superseded by above)
Prior offline-only run on `2026-12-30` was blocked by missing `PGPASSWORD`, old `mysql+pymysql` URLs, and Redis not yet installed. All three blockers are now resolved and verified live above.

## Mobile API Readiness verification (2026-12-31, Entry 66)

| # | Requirement | Result | Evidence |
|---|---|---|---|
| 1 | Everything under `/v1`, `GET /v1/app/config`, `X-App-Version` below min -> `426 app_update_required` | **PASS** | `/v1` mounts all API routers (root aliases kept `include_in_schema=False`); `test_app_config_and_version_gate_426` PASSED |
| 2 | Sessions (`device_id`, `platform`, `app_version`, `last_seen_at`), `GET /v1/me/sessions`, `DELETE /v1/me/sessions/{id}`, `POST /v1/auth/logout-all`, revoked -> `401 session_revoked` | **PASS** | Migration `0009` applied (`0009 -> 0008 -> 0009 (head)`); `test_sessions_revoked_401_push_tokens_and_logout_all` PASSED |
| 3 | Push (`POST /v1/me/push-tokens`, delete on logout) + worker FCM HTTP v1 (`FCM_SERVICE_ACCOUNT_FILE` env, skip if missing, delete invalid tokens) | **PASS** | `device_push_tokens` table + `apps/worker/worker/tasks/push_notify.py`; `apps/worker/tests/test_push_notify.py` PASSED (missing env skipped cleanly, invalid token removed) |
| 4 | `Idempotency-Key` header on POST `/projects`, `/generate`, `/businesses`, `/uploads` (same body replays; different body -> `422`) | **PASS** | `idempotency_keys` table + `app/services/idempotency.py`; `test_idempotency_key_replay_and_422_mismatch` PASSED. Note: `/tickets` awaits Prompt 17. |
| 5 | `ETag` + `If-None-Match` (`304`) on GET `/me`, `/businesses`, `/projects`, `/assets` + cursor pagination (default `20`, max `50`) | **PASS** | `app/core/http_cache.py` wired on all 4 GET routes; `test_etag_cursor_openapi_error_enum_and_ci_dart_job` PASSED |
| 6 | `DELETE /v1/me` (OTP re-confirm, grace period, revoke sessions, delete push tokens, `account.purge` outbox, audit row) | **PASS** | `test_delete_v1_me_otp_reconfirm_grace_revoke_and_audit` PASSED |
| 7 | One error format `{code, message, request_id, field_errors?}` with `ErrorCode` enum in OpenAPI | **PASS** | `ErrorCode`, `FieldError`, and `ApiErrorResponse` exported in `packages/shared-contracts/openapi.json` (`55 paths`); `openapi-typescript` `OPENAPI_TS_EXIT=0` (`259ms`) |
| 8 | CI exports OpenAPI spec + fails if uncommitted; CI `dart-client` job (`openapi-generator`, `dart-dio` -> `packages/dart_client`) | **PASS** | `.github/workflows/ci.yml` updated and asserted in `test_etag_cursor_openapi_error_enum_and_ci_dart_job` (Docker generator executes in CI) |

Raw counts (2026-12-31):
```text
alembic: 0009 (head) -> 0008 -> 0009 (head)
apps/api: ruff All checks passed!, mypy app 82 source files clean, pytest -q 94 passed, 77 warnings in 7.63s
apps/worker: ruff All checks passed!, mypy worker 27 source files clean, pytest -q 30 passed in 9.02s
openapi: Wrote packages\shared-contracts\openapi.json (55 paths); OPENAPI_TS_EXIT=0 (259ms)
```
