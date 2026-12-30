# Database (PostgreSQL 16+)

PostgreSQL 16 or newer (`UTF8`, `TIMESTAMPTZ` UTC, `JSONB`, `VARCHAR` + `CHECK` constraints, Row-Level Security).
**NO SQLite anywhere** (not local dev, not tests, not CI, not caching).

Migrations live in `apps/api/alembic/versions/`. Baseline migration `0001_phase1_baseline.py` creates all 22 Phase 1 tables with UUIDv7 `UUID` primary keys, `TIMESTAMPTZ` UTC (`created_at`/`updated_at`), `JSONB`, `VARCHAR` + `CHECK` constraints (zero `ENUM`), `FORCE ROW LEVEL SECURITY`, narrow role grants, and seeded plans (`free`, `studio`).

```mermaid
erDiagram
  users ||--o{ businesses : owns
  users ||--o{ business_members : joins
  businesses ||--o{ business_members : has
  businesses ||--o{ brand_memory : stores
  businesses ||--o{ assets : owns
  businesses ||--o{ projects : owns
  projects ||--o{ project_assets : links
  assets ||--o{ project_assets : used_in
  projects ||--o{ render_jobs : renders
  render_jobs ||--o{ render_outputs : produces
  projects ||--o{ policy_checks : checked_by
  plans ||--o{ subscriptions : defines
  businesses ||--o{ subscriptions : subscribes
  businesses ||--o{ usage_events : metered
  businesses ||--o{ ai_usage : billed
  businesses ||--o{ audit_log : audited
  businesses ||--o{ outbox_events : emits
```

## Local setup (one command, offline)
- **Windows**: `scripts/dev_db.ps1`
- **Linux / server**: `scripts/dev_db.sh`

Both scripts create the exact same databases (`reelvani`, `reelvani_test`) and roles: `reelvani_owner` (migrations only), `reelvani_app` and `reelvani_worker` (non-owner, `rolbypassrls = false`), and a LOCAL-ONLY `dev_readonly` role (`SELECT` only, `BYPASSRLS`). Both refuse to run when `APP_ENV` is not `local` (including `production`).

Windows (PowerShell; prompts securely without echoing passwords):
```powershell
$env:APP_ENV = "local"
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\dev_db.ps1
```

Linux / server (Bash; passwords via shell env, never committed):
```bash
APP_ENV=local \
OWNER_PASSWORD='...' \
APP_PASSWORD='...' \
WORKER_PASSWORD='...' \
READONLY_PASSWORD='...' \
bash scripts/dev_db.sh
```

## Roles and least privilege
| Role | Rights | RLS | Used by |
|---|---|---|---|
| `reelvani_owner` | Owns DB and schema; runs DDL migrations | Owner (migrations only) | Alembic release step |
| `reelvani_app` | `SELECT, INSERT, UPDATE, DELETE` | `NOBYPASSRLS` (enforced via `set_config('app.business_id', ..., true)`) | FastAPI runtime |
| `reelvani_worker` | Scoped per table in Prompt 2 | `NOBYPASSRLS` (sets business id per job) | `apps/worker` runtime |
| `dev_readonly` | `SELECT` only (**local only**) | `BYPASSRLS` | Local DBeaver / pgAdmin only |

## Tenant isolation (two locks)
1. **App layer**: every query filters by `business_id` (`TenantRepo`).
2. **Database layer (RLS)**: every tenant table enables `ROW LEVEL SECURITY` and `FORCE ROW LEVEL SECURITY` with:
   ```sql
   business_id = NULLIF(current_setting('app.business_id', true), '')::uuid
   ```
   Each request sets `SELECT set_config('app.business_id', '<uuid>', true)` (same as `SET LOCAL`) inside its transaction (never plain `SET`, so pooled connections cannot leak tenant context).

## Browsing with DBeaver or pgAdmin (`AGENTS.md` rule d2)
- **Local dev**: connect to `127.0.0.1:5432` using `dev_readonly` only. Never browse with `reelvani_owner` or `reelvani_app`.
- **Staging / production**:
  - The PostgreSQL port (`5432`) is NEVER exposed to the public internet (listens on `localhost` only on the Hostinger VPS).
  - Connect strictly through an SSH tunnel (`ssh -L 5432:127.0.0.1:5432 deploy@<vps-host>`).
  - Use an audited, time-limited read-only role that is **subject to RLS**. To inspect one business inside your session:
    ```sql
    BEGIN;
    SELECT set_config('app.business_id', '01950000-0000-7000-8000-000000000000', true);
    SELECT id, name FROM businesses;
    COMMIT;
    ```
  - Exceptions require a separate audited support role. Never run manual `UPDATE` or `DELETE` from a GUI on production.

## Slow query log and `pg_stat_statements` (local & VPS)
Enable both in `postgresql.conf` (and restart PostgreSQL after changing `shared_preload_libraries`):
```ini
shared_preload_libraries = 'pg_stat_statements'
pg_stat_statements.track = all
pg_stat_statements.max = 5000

log_min_duration_statement = 200   # log any query slower than 200 ms
log_line_prefix = '%m [%p] %u@%d '
log_checkpoints = on
log_lock_waits = on
```
Enable the extension inside each database (`scripts/dev_db.ps1` and `scripts/dev_db.sh` do this automatically for local dev):
```sql
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
```
Check the slowest queries during development or load testing:
```sql
SELECT calls,
       round(mean_exec_time::numeric, 2) AS mean_ms,
       round(total_exec_time::numeric, 2) AS total_ms,
       query
FROM pg_stat_statements
ORDER BY mean_exec_time DESC
LIMIT 10;
```

## Archiving
Append-only tables (`usage_events`, `ai_usage`, `audit_log`) get a scheduled job archiving rows older than 12 months to compressed files in object storage (`AGENTS.md` rule d3).
