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
- **Step 2 schema and migrations (`0001_phase1_baseline.py`)**: 22 PostgreSQL 16+ tables (`UUIDv7`, `TIMESTAMPTZ`, `JSONB`, `VARCHAR` + `CHECK`, zero `ENUM`), composite hot-path indexes (`ix_assets_business_kind_created`, `ix_projects_business_updated`, `ix_render_jobs_state_created`, `ix_render_jobs_business_created`, `ix_outbox_events_status_created`), `uq_users_email_lower`, seeded plans (`free`, `studio`), `ENABLE` + `FORCE ROW LEVEL SECURITY` on 14 tenant tables using `app.business_id`, narrow DML-only grants for `reelvani_app` and `reelvani_worker`, and `tests/explain_helper.py` index verification helper. No API request queries/cache keys added yet.
- **Existing Step 1/1b API scaffold (`apps/api/`)**: `GET /health` uses 0 DB queries; `GET /ready` checks `postgres`, `redis`, and `storage` concurrently with bounded timeouts; async `asyncpg` pool configured from env; Redis pool; Brotli/GZip compression; default `Cache-Control: no-store`; outbound `httpx` timeouts/retries; slow-request warnings over 500 ms.
- **Existing web scaffold (`apps/web/`)**: `/` and `/start/business` prerendered statically; 0 API/DB queries (submit is an unwired stub).

## What was done in this task
- Created `apps/api/app/db/compat.py` (`new_uuid7()`, native `UUID`, `TIMESTAMPTZ`, `JSONB`, `rls_policy_sql()` / `rls_drop_policy_sql()` using `NULLIF(current_setting('app.business_id', true), '')::uuid`).
- Wrote all 22 Phase 1 SQLAlchemy 2 models in `apps/api/app/db/models/` (`base.py`, `user.py`, `business.py`, `media.py`, `jobs.py`, `billing_ai_audit.py`, `__init__.py`), removed obsolete pre-Prompt-2 model files (`audit.py`, `brand.py`, `job.py`, `media_asset.py`, `tenant.py`), and updated `app/models/__init__.py` + `scripts/verify_media.py`.
- Wrote `apps/api/alembic/versions/0001_phase1_baseline.py` with `upgrade()` and `downgrade()`, seeded `free` and `studio` plans, `ENABLE` + `FORCE ROW LEVEL SECURITY` on 14 tenant tables, and least-privilege DML-only role grants for `reelvani_app` and `reelvani_worker`.
- Added async RLS context helpers (`set_business_context`, `clear_business_context`, `business_session`, `BusinessScopedRepo`) in `apps/api/app/db/tenant_scope.py` and `apps/worker/worker/db_context.py`.
- Added `apps/api/tests/explain_helper.py`, updated `tests/test_models_ddl.py` (22-table compilation, `TIMESTAMPTZ`, zero `ENUM`, exhaustive RLS classification, UUIDv7, `lower(email)`), and wrote full rule-`t4` RLS isolation suite in `tests/test_tenant_isolation.py`.
- Updated `.github/workflows/ci.yml` to run `alembic upgrade head && alembic downgrade base && alembic upgrade head` on `postgres:16`, plus updated `docs/SECURITY.md` (`t5`/`t6` table lists), `docs/DATABASE.md` (22-table Mermaid ER diagram), `docs/WORK_LOG.md`, and `docs/INSTRUCTIONS_LOG.md` (Entry 29).

## What is next
1. Run `scripts/dev_db.ps1` locally (with `APP_ENV=local`) and set `DATABASE_URL`, `MIGRATION_DATABASE_URL`, and `TEST_DATABASE_URL` in `.env` so we can execute live `alembic upgrade head`, `downgrade base`, `upgrade head` and run `tests/test_tenant_isolation.py` with 0 skipped on real PostgreSQL 19.0.
2. Then proceed to **Step 3 (`Phone OTP authentication`)**.
