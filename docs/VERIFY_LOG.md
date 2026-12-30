# VERIFY LOG (ReelVani live verification results)

Date: `2026-12-30` (IST)
Status: **No playbook step marked done yet.** Local PostgreSQL 19.0 is running, but live role creation, live `alembic` `0001` to `0005`, live `t4` RLS tests, and live Redis tests are blocked until the user sets `PGPASSWORD` + updates `.env` and installs/starts Redis on Windows.

## 1. Local PostgreSQL and Redis status
Command run:
```powershell
Get-Service *postgres* | Format-Table Name, Status, StartType -AutoSize
& "C:\Program Files\PostgreSQL\19\bin\pg_isready.exe" -h 127.0.0.1 -p 5432
Get-Service *redis*,*memurai*,*valkey*
Get-Command redis-server,redis-cli,memurai,valkey-server
Test-NetConnection -ComputerName 127.0.0.1 -Port 6379
```
Raw output:
```text
Name               Status StartType
----               ------ ---------
postgresql-x64-19 Running Automatic

PG_DIR=C:\Program Files\PostgreSQL\19
127.0.0.1:5432 - accepting connections
PG_ISREADY_EXIT=0
PGPASSWORD_SET=False
=== Redis service & binaries ===
TcpTestSucceeded RemotePort
---------------- ----------
           False       6379
```
Blockers found:
- `PGPASSWORD` is NOT set in this shell, and gitignored local `.env` still contains old `mysql+pymysql` URLs (`DATABASE_URL`, `TEST_DATABASE_URL`). Cannot authenticate as `postgres` to create roles `reelvani_owner`, `reelvani_app`, `reelvani_worker`, `reelvani_outbox`, `reelvani_admin_ro` or populate passwords.
- Redis (or Memurai/Valkey) is NOT installed or running on `127.0.0.1:6379`.

## 2. Migrations 0001 to 0005
- **Live empty-DB `upgrade head` -> re-run -> `downgrade base` -> `upgrade head`**: **NOT RUN** (blocked by missing `PGPASSWORD` / PostgreSQL role credentials in `.env`).
- **Offline PostgreSQL SQL compilation** (`MIGRATION_DATABASE_URL=postgresql+psycopg://reelvani_owner@127.0.0.1:5432/reelvani`):
  - `alembic upgrade head --sql`: exit `0` (includes `0001_phase1_baseline`, `0002_auth_refresh_family`, `0003_user_email_verified_at`, `0004_outbox_dispatcher_policy`, `0005_admin_ai_rls_and_flags`; 23 `CREATE TABLE` statements including `alembic_version`, 14 `FORCE ROW LEVEL SECURITY` policies).
  - `alembic downgrade 0005:base --sql`: exit `0` (drops all 22 app tables cleanly).

## 3. Rule `t4` RLS tests (now 4 tests total)
Added the requested 4th test `test_reelvani_app_sees_zero_other_business_and_zero_when_unset` to `apps/api/tests/test_tenant_isolation.py` (verifies `businesses` + all 13 `business_id` tables return 0 rows when `app.business_id` is unset, and 0 rows of business B when set to business A).

Raw result when run against `TEST_DATABASE_URL=postgresql+asyncpg://reelvani_app@127.0.0.1:5432/reelvani_test` (no password configured):
```text
FAILED tests/test_tenant_isolation.py::test_every_business_id_table_has_forced_rls_and_policy
FAILED tests/test_tenant_isolation.py::test_roles_cannot_bypass_rls_or_run_ddl
FAILED tests/test_tenant_isolation.py::test_rls_isolation_select_update_delete_insert_and_pool_reuse
FAILED tests/test_tenant_isolation.py::test_reelvani_app_sees_zero_other_business_and_zero_when_unset
sqlalchemy.exc.OperationalError: (psycopg.OperationalError) connection failed: connection to server at "127.0.0.1", port 5432 failed: fe_sendauth: no password supplied
```

## 4. Full test suite results (raw counts)
- **`apps/api`**: `ruff check .` -> `All checks passed!`
- **`apps/api`**: `pytest -v` (with PostgreSQL URL env overrides):
  ```text
  4 failed, 54 passed, 1 warning in 7.20s
  ```
  - All 54 passed tests use fake/in-memory doubles or `fakeredis` (NOT live PostgreSQL/Redis):
    - `test_ai_gateway.py`: 6 passed (fake providers + `fakeredis`)
    - `test_assets.py`: 3 passed (fake DB + fake storage)
    - `test_auth.py`: 9 passed (fake async session)
    - `test_config.py`: 5 passed
    - `test_errors.py`: 3 passed
    - `test_health_and_middleware.py`: 9 passed
    - `test_jobs.py`: 3 passed (fake DB + `fakeredis`)
    - `test_models_ddl.py`: 5 passed
    - `test_onboarding.py`: 2 passed (fake DB + fake storage)
    - `test_storage_key.py`: 9 passed
  - All 4 failed tests are the live PostgreSQL tests in `tests/test_tenant_isolation.py` (`fe_sendauth: no password supplied`).
- **`apps/worker`**: `pytest -v`:
  ```text
  13 passed in 0.57s
  ```
  (Uses `fakeredis` and pure unit tests; live Redis queue runtime not executed yet.)

## 5. AI Gateway fake-provider and skipped tests
- Fake-provider unit tests (`apps/api/tests/test_ai_gateway.py`): **6/6 PASSED**.
- Eval harness (`apps/api/.venv/Scripts/python.exe scripts/ai_eval/run_eval.py`):
  ```text
  provider          cases  accuracy%   cost_micro   avg_ms
  ----------------------------------------------------------
  rule_fallback        50      100.0            0    0.023
  ```
- Real LLM provider calls (`OpenAI`, `Gemini`, `Claude`): **UNRUN** (env keys `OPENAI_API_KEY`, `GEMINI_API_KEY`, `ANTHROPIC_API_KEY` are empty until the user adds them to `.env`).
- Live tests not yet passed (exact list and reason):
  1. `test_every_business_id_table_has_forced_rls_and_policy` (failed: `fe_sendauth: no password supplied`)
  2. `test_roles_cannot_bypass_rls_or_run_ddl` (failed: `fe_sendauth: no password supplied`)
  3. `test_rls_isolation_select_update_delete_insert_and_pool_reuse` (failed: `fe_sendauth: no password supplied`)
  4. `test_reelvani_app_sees_zero_other_business_and_zero_when_unset` (failed: `fe_sendauth: no password supplied`)
  5. Live `alembic upgrade head` -> re-run -> `downgrade base` -> `upgrade head` (blocked: `PGPASSWORD` unset, local `.env` has old MySQL URLs)
  6. Live Redis + `arq` worker integration (blocked: Redis/Memurai/Valkey not installed or running on `127.0.0.1:6379`)
  7. Live OpenAI/Gemini/Claude provider calls (unrun: no API keys configured in `.env`)

## 6. Exact commands for the user to unblock live verification
1. Set `PGPASSWORD` in your PowerShell session (never paste it into chat) and run:
   ```powershell
   $env:APP_ENV = "local"
   .\scripts\dev_db.ps1
   ```
2. Update gitignored local `.env` with PostgreSQL URLs (`DATABASE_URL`, `WORKER_DATABASE_URL`, `MIGRATION_DATABASE_URL`, `TEST_DATABASE_URL`) and remove the old `mysql+pymysql` lines.
3. Install/start Redis or Memurai locally on `127.0.0.1:6379` (no Docker).
4. Re-run:
   ```powershell
   cd apps\api
   .\.venv\Scripts\alembic.exe upgrade head
   .\.venv\Scripts\alembic.exe upgrade head
   .\.venv\Scripts\alembic.exe downgrade base
   .\.venv\Scripts\alembic.exe upgrade head
   .\.venv\Scripts\pytest.exe -v
   ```
