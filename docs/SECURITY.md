# Security (tick before every release; details in AGENTS.md and PROMPT_REELVANI.md)

## Tenant isolation (PostgreSQL 16+ RLS, rules t1 to t7)
- [ ] Every tenant table has `business_id`, `ENABLE ROW LEVEL SECURITY`, `FORCE ROW LEVEL SECURITY`, and a policy using `business_id = NULLIF(current_setting('app.business_id', true), '')::uuid`
- [ ] API connects as `reelvani_app` and workers as `reelvani_worker` (`rolsuper = false`, `rolbypassrls = false`, no `CREATE`/`ALTER`/`DROP`)
- [ ] Migrations run only as `reelvani_owner` via `MIGRATION_DATABASE_URL`
- [ ] Each request and worker job binds business context with transaction-scoped `set_config('app.business_id', :id, true)` (PgBouncer runs in transaction mode)
- [ ] App-level `business_members` check stays enabled as lock #1 (RLS is lock #2)
- [ ] Isolation test exists and passes on real PostgreSQL 16+ with 0 skipped

### Non-tenant tables (rule t6: checked code paths only)
| Table | Purpose | Access rule |
|---|---|---|
| `users` | Personal profiles (`lower(email)` unique, `phone_e164` unique) | Auth & `/me/profile` endpoints scoped to verified `user_id` only |
| `plans` | Public plan catalog (`free`, `studio`) | Read-only for app/worker; writable only by migrations/admin |
| `otp_codes` | Hashed phone OTP codes | Auth service path only; never returned by API |
| `refresh_tokens` | Hashed rotating refresh tokens | Auth service path scoped to `user_id`/family |
| `admin_users` | Platform admin roles (`owner`, `support`, MFA required) | Separate admin auth path & cookie |
| `ai_routes` | Admin-controlled ordered AI provider routing | Read-only for AI Gateway; writable only by audited admin endpoints |
| `ai_provider_settings` | Admin on/off flags per provider (keys in env `600`) | Read-only for AI Gateway; writable only by audited admin endpoints |
| `prompt_templates` | Versioned AI prompt templates | Read-only for AI Gateway; writable only by audited admin endpoints |
| `music_tracks` | Licensed background music catalog (`licence_id` required) | Read-only (`SELECT`) for app and worker |

### Cross-tenant jobs (rule t5: no `bypassrls` inside the app)
- Outbox dispatcher runs as low-privilege role `reelvani_outbox` (`SELECT`/`UPDATE` on `outbox_events` only via narrow policy `outbox_events_dispatcher_rw` in `0004_outbox_dispatcher_policy.py`; `NOSUPERUSER NOBYPASSRLS`, no DDL).
- Admin AI cost dashboard reads `ai_usage` as low-privilege role `reelvani_admin_ro` (`SELECT` only via narrow policy `ai_usage_admin_ro_select` in `0005_admin_ai_rls_and_flags.py`; `NOSUPERUSER NOBYPASSRLS`, no DDL).
- Usage rollups must likewise use narrow per-table policies or separate low-privilege audited roles (never `bypassrls` on `reelvani_app` or `reelvani_worker`).

## Auth
- [ ] Codes hashed, short expiry, single use, 5 attempts then lockout
- [ ] Short-lived access JWT + rotating refresh token (reuse revokes family)
- [ ] Same response for existing and unknown accounts
- [ ] Admin: argon2id, mandatory TOTP, separate cookie and code path

## Files and media
- [ ] Customer files private, signed access under 15 minutes
- [ ] Type checked by magic bytes, size and duration limits on API and worker
- [ ] FFmpeg called with args list only
- [ ] `verify_media.py` clean; originals never modified

## App and ops
- [ ] Production boot fails on missing, http, or localhost URLs and on placeholder secrets
- [ ] AI provider keys live only in server env file (permissions `600`), never in DB, browser, or git
- [ ] CSP with nonces, HSTS, nosniff, frame deny, exact CORS
- [ ] Rate limits on sign in, verify, upload, generate, webhooks
- [ ] Webhooks verified and idempotent
- [ ] No secrets in git, bundle, or logs; pre-commit secret scan; `scripts/check_env_names.py`
- [ ] `pip-audit` and `npm audit` clean for high and critical
- [ ] Encrypted backups, restore tested; Sentry and uptime on
- [ ] PostgreSQL and Redis listen on `localhost` only; only ports `22`, `80`, and `443` open

## Privacy
- [ ] DPDP notice and logged consent, export, deletion that removes files
- [ ] Terms, Privacy, Refunds live
