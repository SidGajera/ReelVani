# Security (tick before every release; details in AGENTS.md and PROMPT_REELVANI.md)

## Threat model summary (Phase 1)
| Threat | Mitigation |
|---|---|
| Cross-tenant data leak | Two locks: app `business_members` check + PostgreSQL 16+ `ENABLE`/`FORCE ROW LEVEL SECURITY` on `app.business_id` (`reelvani_app` / `reelvani_worker` have `rolbypassrls = false`, `rolsuper = false`). |
| Unauthorized media access | Private object storage only (no public listing or ACLs), HMAC/SigV4 signed URLs max 15 min (`900 s`), path-traversal rejected, customer prefix `{business_id}/{asset_id}/...`. |
| Malicious upload / container exploit | Magic-byte check + declared byte match + `ffprobe` validation + size/duration caps + optional ClamAV `INSTREAM` hook (`CLAMAV_HOST`). FFmpeg runs with argument lists only (never `shell=True`). |
| OTP brute force / session hijack | 6-digit HMAC-hashed OTP, 5-min TTL, 5-attempt lockout, resend cooldown, Redis per-phone/IP/user/endpoint limits, rotating refresh tokens (reuse revokes entire family), revoked `sid` returns `401 session_revoked`. |
| Payment / webhook spoofing & replay | Razorpay hosted checkout (no card data touches servers), constant-time HMAC-SHA256 webhook verification, unique `event_id` deduplication in `billing_webhook_events`, async worker processing. |
| AI privacy / hallucination / face cloning | LLM receives redacted transcript text only (phone/email stripped; never video/audio). Zero-AI Face Lock enforced by Policy Shield. Provider keys live only in server env (`chmod 600`), never DB/browser/git. |
| Browser / transport attacks | Strict CORS locked to `SITE_URL` and `ADMIN_URL` (no wildcards), `Content-Security-Policy` with `frame-ancestors 'none'`, `HSTS` on HTTPS/staging/prod, `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: no-referrer`. |

## Tenant isolation (PostgreSQL 16+ RLS, rules t1 to t7)
- [x] Every tenant table has `business_id`, `ENABLE ROW LEVEL SECURITY`, `FORCE ROW LEVEL SECURITY`, and a policy using `business_id = NULLIF(current_setting('app.business_id', true), '')::uuid`
- [x] API connects as `reelvani_app` and workers as `reelvani_worker` (`rolsuper = false`, `rolbypassrls = false`, no `CREATE`/`ALTER`/`DROP`)
- [x] Migrations run only as `reelvani_owner` via `MIGRATION_DATABASE_URL`
- [x] Each request and worker job binds business context with transaction-scoped `set_config('app.business_id', :id, true)` (PgBouncer runs in transaction mode)
- [x] App-level `business_members` check stays enabled as lock #1 (RLS is lock #2)
- [x] Isolation test exists (`apps/api/tests/test_tenant_isolation.py`) and passes on real PostgreSQL 16+ with 0 skipped

### Non-tenant tables (rule t6: checked code paths only)
| Table | Purpose | Access rule |
|---|---|---|
| `users` | Personal profiles (`lower(email)` unique, `phone_e164` unique, deletion grace timestamps) | Auth, `/me`, `/me/profile`, `/me/export`, and `DELETE /v1/me` scoped to verified `user_id` only |
| `plans` | Public plan catalog (`free`, `studio`) | Read-only for app/worker; writable only by migrations/admin |
| `otp_codes` | Hashed phone OTP codes | Auth & account-deletion OTP check paths only; never returned by API |
| `refresh_tokens` | Hashed rotating refresh tokens + session metadata (`device_id`, `platform`, `app_version`, `last_seen_at`) | Auth and `/v1/me/sessions` scoped to `user_id`/family |
| `device_push_tokens` | Mobile FCM push tokens linked to `user_id` and `session_id` | `/v1/me/push-tokens` scoped to `user_id`; deleted on logout/revoke; worker removes invalid FCM tokens |
| `idempotency_keys` | Hashed `Idempotency-Key` response cache (24h TTL) | Keyed by SHA-256 of `(actor_scope, method, path, key)`; body mismatch returns `422` |
| `billing_webhook_events` | Inbound payment webhook log (`event_id` UNIQUE, no `business_id` column) | Written by HMAC-verified webhook route; processed idempotently by worker (`FOR UPDATE`) |
| `admin_users` | Platform admin roles (`owner`, `support`, MFA required) | Separate admin auth path & cookie |
| `ai_routes` | Admin-controlled ordered AI provider routing | Read-only for AI Gateway; writable only by audited admin endpoints |
| `ai_provider_settings` | Admin on/off flags per provider (keys in env `600`) | Read-only for AI Gateway; writable only by audited admin endpoints |
| `prompt_templates` | Versioned AI prompt templates | Read-only for AI Gateway; writable only by audited admin endpoints |
| `music_tracks` | Licensed background music catalog (`licence_id` required) | Read-only (`SELECT`) for app and worker |
| `waitlist_entries` | Public pre-launch waitlist signups (phone/email, plain consent, hashed dedupe) | `POST /v1/waitlist` (honeypot + rate limit); readable/CSV-exportable only by `super_admin` in `/admin-api/waitlist` |
| `marketing_events` | Cookie-free first-party marketing analytics (`page_view`, `cta_click`, `waitlist_submit`) | Write-only from `POST /v1/analytics/event` (no cookies, no PII, no IP stored) |

### Cross-tenant job roles (rule t5: no `bypassrls` inside the app)
- **`reelvani_outbox`**: Outbox dispatcher role (`NOSUPERUSER NOBYPASSRLS`, no DDL). Narrow policy `outbox_events_dispatcher_rw` on `outbox_events` only (`0004_outbox_dispatcher_policy.py`).
- **`reelvani_admin_ro`**: Admin AI cost dashboard read-only role (`NOSUPERUSER NOBYPASSRLS`, no DDL). Narrow policy `ai_usage_admin_ro_select` on `ai_usage` only (`0005_admin_ai_rls_and_flags.py`).
- Usage rollups and future cross-tenant jobs must likewise use narrow per-table policies or separate low-privilege audited roles (never `BYPASSRLS` on `reelvani_app` or `reelvani_worker`).

## Launch checklist
### Auth
- [x] Codes hashed (HMAC-SHA256), 5-min expiry, single use, 5 attempts then lockout
- [x] Short-lived access JWT (15 min) + rotating refresh token (reuse revokes family) + `401 session_revoked`
- [x] Same response shape for existing and unknown accounts on OTP request
- [ ] Admin production TOTP enrollment + separate admin cookie domain verified on staging

### Files and media
- [x] Customer files private, signed URLs expire in 15 min max (`<= 900 s`), no public bucket listing
- [x] Magic-byte check, declared size match, `ffprobe` validation, size/duration limits
- [x] Optional ClamAV antivirus scan hook (`CLAMAV_HOST` / `CLAMAV_PORT`)
- [x] FFmpeg called with argument lists only (never `shell=True`)
- [x] Originals never modified (non-destructive EDL)

### App, CI, and ops
- [x] Production boot fails on missing, http, or localhost URLs, SQLite, or placeholder secrets
- [x] AI provider keys and `FCM_SERVICE_ACCOUNT_FILE` live only in server env (permissions `600`), never DB/browser/git
- [x] CSP with `frame-ancestors 'none'`, HSTS (staging/prod/HTTPS), `nosniff`, `X-Frame-Options: DENY`, exact CORS
- [x] Redis rate limits per IP, per user, per phone, and per endpoint
- [x] Every request `*Body` Pydantic model enforces `extra="forbid"` (verified by AST test)
- [x] Webhooks HMAC-verified and idempotent (`billing_webhook_events`)
- [x] `pip-audit`, `npm audit --audit-level=high`, `gitleaks` secret scan, OpenAPI diff check, and `dart-dio` generation in CI
- [ ] Production PostgreSQL & Redis bound to `localhost` only; firewall open only on `22`, `80`, `443` (VPS deploy Step 15)
- [ ] Encrypted offsite backups + tested restore drill (Steps 15b/15c)
- [ ] Sentry DSN & uptime monitor configured on staging/production

### Privacy (DPDP)
- [x] Data export endpoint (`GET /v1/me/export`) with audit event
- [x] In-app deletion (`DELETE /v1/me` with OTP re-confirm, grace period, session revoke, `account.purge` worker deleting storage objects & rows, audit row)
- [ ] Terms, Privacy, and Refunds pages live on production domain
