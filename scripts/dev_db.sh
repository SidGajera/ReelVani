#!/usr/bin/env bash
# Offline local PostgreSQL 16+ setup (AGENTS.md rule d1).
# Creates databases (reelvani, reelvani_test), owner role, non-owner app/worker roles,
# and a LOCAL-ONLY dev_readonly role (SELECT + BYPASSRLS for local GUI browsing).
# Refuses to create dev_readonly when APP_ENV is not "local".
set -euo pipefail

APP_ENV="${APP_ENV:-local}"
PGHOST="${PGHOST:-127.0.0.1}"
PGPORT="${PGPORT:-5432}"
PGADMIN_USER="${PGADMIN_USER:-postgres}"
DB_NAME="${DB_NAME:-reelvani}"
TEST_DB_NAME="${TEST_DB_NAME:-reelvani_test}"

OWNER_ROLE="${DB_OWNER_ROLE:-reelvani_owner}"
APP_ROLE="${DB_APP_ROLE:-reelvani_app}"
WORKER_ROLE="${DB_WORKER_ROLE:-reelvani_worker}"
OUTBOX_ROLE="${DB_OUTBOX_ROLE:-reelvani_outbox}"
READONLY_ROLE="${DB_READONLY_ROLE:-dev_readonly}"

if [ "$APP_ENV" != "local" ]; then
  echo "ERROR: scripts/dev_db.sh refuses to run when APP_ENV='$APP_ENV' (must be 'local')." >&2
  echo "dev_readonly (BYPASSRLS) must NEVER be created outside local development." >&2
  exit 1
fi

command -v psql >/dev/null || { echo "ERROR: psql not found. Install PostgreSQL 16+." >&2; exit 1; }
command -v pg_isready >/dev/null || { echo "ERROR: pg_isready not found." >&2; exit 1; }
pg_isready -h "$PGHOST" -p "$PGPORT" -q || { echo "ERROR: PostgreSQL is not running on $PGHOST:$PGPORT." >&2; exit 1; }

: "${OWNER_PASSWORD:?Set OWNER_PASSWORD in env (never hard-code)}"
: "${APP_PASSWORD:?Set APP_PASSWORD in env (never hard-code)}"
: "${WORKER_PASSWORD:?Set WORKER_PASSWORD in env (never hard-code)}"
: "${OUTBOX_PASSWORD:?Set OUTBOX_PASSWORD in env (never hard-code)}"
: "${READONLY_PASSWORD:?Set READONLY_PASSWORD in env (never hard-code)}"

psql_admin() {
  psql -v ON_ERROR_STOP=1 -h "$PGHOST" -p "$PGPORT" -U "$PGADMIN_USER" "$@"
}

echo "Creating roles and databases on $PGHOST:$PGPORT (APP_ENV=$APP_ENV)..."
psql_admin -d postgres \
  -v owner_role="$OWNER_ROLE" -v owner_pw="$OWNER_PASSWORD" \
  -v app_role="$APP_ROLE" -v app_pw="$APP_PASSWORD" \
  -v worker_role="$WORKER_ROLE" -v worker_pw="$WORKER_PASSWORD" \
  -v outbox_role="$OUTBOX_ROLE" -v outbox_pw="$OUTBOX_PASSWORD" \
  -v ro_role="$READONLY_ROLE" -v ro_pw="$READONLY_PASSWORD" <<'SQL'
SELECT format('CREATE ROLE %I LOGIN NOSUPERUSER NOBYPASSRLS NOCREATEDB NOCREATEROLE PASSWORD %L', :'owner_role', :'owner_pw')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'owner_role') \gexec

SELECT format('CREATE ROLE %I LOGIN NOSUPERUSER NOBYPASSRLS NOCREATEDB NOCREATEROLE PASSWORD %L', :'app_role', :'app_pw')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'app_role') \gexec

SELECT format('CREATE ROLE %I LOGIN NOSUPERUSER NOBYPASSRLS NOCREATEDB NOCREATEROLE PASSWORD %L', :'worker_role', :'worker_pw')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'worker_role') \gexec

SELECT format('CREATE ROLE %I LOGIN NOSUPERUSER NOBYPASSRLS NOCREATEDB NOCREATEROLE PASSWORD %L', :'outbox_role', :'outbox_pw')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'outbox_role') \gexec

SELECT format('CREATE ROLE %I LOGIN NOSUPERUSER BYPASSRLS NOCREATEDB NOCREATEROLE PASSWORD %L', :'ro_role', :'ro_pw')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'ro_role') \gexec
SQL

for db in "$DB_NAME" "$TEST_DB_NAME"; do
  psql_admin -d postgres -v db_name="$db" -v owner_role="$OWNER_ROLE" <<'SQL'
SELECT format('CREATE DATABASE %I OWNER %I ENCODING ''UTF8''', :'db_name', :'owner_role')
WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = :'db_name') \gexec
SQL
  psql_admin -d "$db" \
    -v owner_role="$OWNER_ROLE" -v app_role="$APP_ROLE" \
    -v worker_role="$WORKER_ROLE" -v outbox_role="$OUTBOX_ROLE" -v ro_role="$READONLY_ROLE" <<'SQL'
ALTER SCHEMA public OWNER TO :"owner_role";
GRANT USAGE ON SCHEMA public TO :"app_role", :"worker_role", :"outbox_role", :"ro_role";
DO $$
BEGIN
  IF to_regclass('public.outbox_events') IS NOT NULL THEN
    GRANT SELECT, UPDATE ON TABLE public.outbox_events TO reelvani_outbox;
    DROP POLICY IF EXISTS outbox_events_dispatcher_rw ON public.outbox_events;
    CREATE POLICY outbox_events_dispatcher_rw ON public.outbox_events
      FOR ALL TO reelvani_outbox
      USING (true)
      WITH CHECK (true);
  END IF;
END $$;
ALTER DEFAULT PRIVILEGES FOR ROLE :"owner_role" IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO :"app_role";
ALTER DEFAULT PRIVILEGES FOR ROLE :"owner_role" IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES TO :"app_role";
ALTER DEFAULT PRIVILEGES FOR ROLE :"owner_role" IN SCHEMA public
  GRANT SELECT ON TABLES TO :"ro_role";
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
SQL
done

echo "Done. Databases: $DB_NAME, $TEST_DB_NAME"
echo "Roles: $OWNER_ROLE (owner/migrations), $APP_ROLE (NOBYPASSRLS), $WORKER_ROLE (NOBYPASSRLS), $OUTBOX_ROLE (NOBYPASSRLS), $READONLY_ROLE (LOCAL-ONLY SELECT+BYPASSRLS)"
echo "Next (once Prompt 2 creates migrations): run alembic upgrade head as $OWNER_ROLE."
