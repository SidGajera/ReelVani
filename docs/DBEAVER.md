# DBeaver and GUI Database Access (Staging and Production)

Follow `AGENTS.md` rule `d2` strictly. PostgreSQL port `5432` is **never** exposed to the public internet; it listens on `localhost` (`127.0.0.1`) only.

## Rules (non-negotiable)
1. **Never** connect a GUI with `reelvani_owner`, `reelvani_app`, `reelvani_worker`, or `postgres`.
2. **Never** create `dev_readonly` (`BYPASSRLS`) in staging or production.
3. **Use only `reelvani_support_ro`** (audited read-only role, `NOSUPERUSER`, `NOBYPASSRLS`, `default_transaction_read_only = on`, `log_statement = 'all'`, `statement_timeout = '30s'`).
4. **Never save production passwords** in DBeaver (leave "Save password locally" unchecked and use a short-lived password from your password manager or rotate after the session).
5. **Never run manual `UPDATE`, `DELETE`, `INSERT`, `ALTER`, or `DROP`** from a GUI on production. Fixes go through reviewed API calls or Alembic migrations.

## Step 1: Open an SSH tunnel
```bash
ssh -N -L 15432:127.0.0.1:5432 deploy@<vps-ip-or-host>
```
Keep that terminal open while inspecting data. Using local port `15432` avoids colliding with your local dev PostgreSQL on `5432`.

## Step 2: Configure DBeaver connection
1. **New Database Connection** -> **PostgreSQL**.
2. **Host**: `127.0.0.1`
3. **Port**: `15432` (matches your SSH tunnel local port; connects directly to server `localhost:5432`, bypassing PgBouncer for interactive inspection).
4. **Database**: `reelvani` (or `reelvani_staging`).
5. **Username**: `reelvani_support_ro`.
6. **Password**: paste when prompted (do **NOT** tick "Save password locally").
7. Under **Connection settings -> General**, enable **Read-only connection**.

*(Alternative: use DBeaver's built-in SSH tab pointing to `deploy@<vps-host>:22` with your SSH private key, and set PostgreSQL Host/Port to `127.0.0.1:5432`.)*

## Step 3: Set the tenant scope (`app.business_id`)
Because `reelvani_support_ro` is subject to PostgreSQL Row-Level Security (`NOBYPASSRLS`), querying tenant tables without setting `app.business_id` returns **zero rows** (expected).

Always scope to one business inside an explicit read-only transaction:
```sql
BEGIN;
SELECT set_config('app.business_id', '01950000-0000-7000-8000-000000000000', true);

SELECT id, name, category, language_default, created_at
FROM businesses;

SELECT id, title, status, edl_version, updated_at
FROM projects
ORDER BY updated_at DESC
LIMIT 20;

COMMIT;
```
Never use session-level `SET` if your session might be reused across tickets. Always run `COMMIT;` or `ROLLBACK;` when finished.

## Step 4: Audit trail
Every statement executed by `reelvani_support_ro` is written to the PostgreSQL server log because `ALTER ROLE reelvani_support_ro SET log_statement = 'all';` is applied during `scripts/server_bootstrap.sh`. Close the SSH tunnel immediately after finishing your investigation.

## Time-limited password rotation (recommended after incident access)
```bash
sudo su - postgres -c "psql -v ON_ERROR_STOP=1" <<'SQL'
ALTER ROLE reelvani_support_ro PASSWORD '<new-random-32-char-password>';
SQL
```

## Local dev note
On your developer machine only (`APP_ENV=local`), you may use `dev_readonly` (created by `scripts/dev_db.ps1` / `scripts/dev_db.sh`) to browse `127.0.0.1:5432`. See `docs/DATABASE.md`.
