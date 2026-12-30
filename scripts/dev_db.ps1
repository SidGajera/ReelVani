# Offline local PostgreSQL 16+ setup for Windows PowerShell (AGENTS.md rule d1).
# Creates reelvani and reelvani_test databases, reelvani_owner, reelvani_app (NOBYPASSRLS),
# reelvani_worker (NOBYPASSRLS), and LOCAL-ONLY dev_readonly (SELECT + BYPASSRLS).
# Refuses to run when APP_ENV is not "local". Never prints or logs passwords.
param(
  [string]$PgHost = "127.0.0.1",
  [int]$PgPort = 5432,
  [string]$AdminUser = "postgres",
  [string]$DbName = "reelvani",
  [string]$TestDbName = "reelvani_test",
  [string]$OwnerRole = "reelvani_owner",
  [string]$AppRole = "reelvani_app",
  [string]$WorkerRole = "reelvani_worker",
  [string]$OutboxRole = "reelvani_outbox",
  [string]$ReadonlyRole = "dev_readonly"
)

$ErrorActionPreference = "Stop"

$appEnv = if ($env:APP_ENV) { $env:APP_ENV } else { "local" }
if ($appEnv -ne "local") {
  Write-Error "scripts/dev_db.ps1 refuses to run when APP_ENV='$appEnv' (must be 'local'). dev_readonly (BYPASSRLS) must NEVER be created outside local development."
  exit 1
}

if (-not (Get-Command psql -ErrorAction SilentlyContinue)) {
  $pgDirs = Get-ChildItem "C:\Program Files\PostgreSQL" -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -match '^\d+$' -and (Test-Path (Join-Path $_.FullName "bin\psql.exe")) } |
    Sort-Object { [int]$_.Name } -Descending
  if ($pgDirs) {
    $env:Path = (Join-Path $pgDirs[0].FullName "bin") + ";" + $env:Path
  }
}
if (-not (Get-Command psql -ErrorAction SilentlyContinue)) {
  throw "psql not found. Install PostgreSQL 16+ and add its bin folder to PATH."
}

pg_isready -h $PgHost -p $PgPort -q
if ($LASTEXITCODE -ne 0) {
  throw "PostgreSQL is not accepting connections on ${PgHost}:${PgPort}."
}

function Read-PlainSecret([string]$Prompt, [string]$EnvValue) {
  if ($EnvValue) { return $EnvValue }
  $sec = Read-Host -Prompt $Prompt -AsSecureString
  $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
  try {
    return [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
  } finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
  }
}

$adminPw    = Read-PlainSecret "Enter PostgreSQL '$AdminUser' password" $env:PGPASSWORD
$ownerPw    = Read-PlainSecret "Choose password for '$OwnerRole'" $env:OWNER_PASSWORD
$appPw      = Read-PlainSecret "Choose password for '$AppRole'" $env:APP_PASSWORD
$workerPw   = Read-PlainSecret "Choose password for '$WorkerRole'" $env:WORKER_PASSWORD
$outboxPw   = Read-PlainSecret "Choose password for '$OutboxRole'" $env:OUTBOX_PASSWORD
$readonlyPw = Read-PlainSecret "Choose password for local-only '$ReadonlyRole'" $env:READONLY_PASSWORD

$oldPgPw = $env:PGPASSWORD
$env:PGPASSWORD = $adminPw
try {
  $rolesSql = @"
SELECT format('CREATE ROLE %I LOGIN NOSUPERUSER NOBYPASSRLS NOCREATEDB NOCREATEROLE PASSWORD %L', '$OwnerRole', '$($ownerPw.Replace("'","''"))')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '$OwnerRole') \gexec

SELECT format('CREATE ROLE %I LOGIN NOSUPERUSER NOBYPASSRLS NOCREATEDB NOCREATEROLE PASSWORD %L', '$AppRole', '$($appPw.Replace("'","''"))')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '$AppRole') \gexec

SELECT format('CREATE ROLE %I LOGIN NOSUPERUSER NOBYPASSRLS NOCREATEDB NOCREATEROLE PASSWORD %L', '$WorkerRole', '$($workerPw.Replace("'","''"))')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '$WorkerRole') \gexec

SELECT format('CREATE ROLE %I LOGIN NOSUPERUSER NOBYPASSRLS NOCREATEDB NOCREATEROLE PASSWORD %L', '$OutboxRole', '$($outboxPw.Replace("'","''"))')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '$OutboxRole') \gexec

SELECT format('CREATE ROLE %I LOGIN NOSUPERUSER BYPASSRLS NOCREATEDB NOCREATEROLE PASSWORD %L', '$ReadonlyRole', '$($readonlyPw.Replace("'","''"))')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '$ReadonlyRole') \gexec
"@
  $rolesSql | psql -v ON_ERROR_STOP=1 -h $PgHost -p $PgPort -U $AdminUser -d postgres -q | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "Failed creating roles." }

  foreach ($db in @($DbName, $TestDbName)) {
    $createDbSql = "SELECT format('CREATE DATABASE %I OWNER %I ENCODING ''UTF8''', '$db', '$OwnerRole') WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = '$db') \gexec"
    $createDbSql | psql -v ON_ERROR_STOP=1 -h $PgHost -p $PgPort -U $AdminUser -d postgres -q | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Failed creating database $db." }

    $grantsSql = @"
ALTER SCHEMA public OWNER TO "$OwnerRole";
GRANT USAGE ON SCHEMA public TO "$AppRole", "$WorkerRole", "$OutboxRole", "$ReadonlyRole";
DO `$`$
BEGIN
  IF to_regclass('public.outbox_events') IS NOT NULL THEN
    GRANT SELECT, UPDATE ON TABLE public.outbox_events TO "$OutboxRole";
    DROP POLICY IF EXISTS outbox_events_dispatcher_rw ON public.outbox_events;
    CREATE POLICY outbox_events_dispatcher_rw ON public.outbox_events
      FOR ALL TO "$OutboxRole"
      USING (true)
      WITH CHECK (true);
  END IF;
END `$`$;
ALTER DEFAULT PRIVILEGES FOR ROLE "$OwnerRole" IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO "$AppRole";
ALTER DEFAULT PRIVILEGES FOR ROLE "$OwnerRole" IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES TO "$AppRole";
ALTER DEFAULT PRIVILEGES FOR ROLE "$OwnerRole" IN SCHEMA public
  GRANT SELECT ON TABLES TO "$ReadonlyRole";
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
"@
    $grantsSql | psql -v ON_ERROR_STOP=1 -h $PgHost -p $PgPort -U $AdminUser -d $db -q | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Failed configuring schema/grants on $db." }
  }

  Write-Host "=== Role bypass RLS verification ==="
  psql -v ON_ERROR_STOP=1 -h $PgHost -p $PgPort -U $AdminUser -d postgres -c "SELECT rolname, rolbypassrls FROM pg_roles WHERE rolname LIKE 'reelvani%' OR rolname = '$ReadonlyRole' ORDER BY rolname;"
  Write-Host "Done. Databases created: $DbName, $TestDbName"
  Write-Host "Update .env DATABASE_URL and TEST_DATABASE_URL to postgresql+asyncpg://${AppRole}:<password>@${PgHost}:${PgPort}/<db>"
  Write-Host "Update .env OUTBOX_DATABASE_URL to postgresql+asyncpg://${OutboxRole}:<password>@${PgHost}:${PgPort}/${DbName}"
} finally {
  $env:PGPASSWORD = $oldPgPw
  $adminPw = $null; $ownerPw = $null; $appPw = $null; $workerPw = $null; $outboxPw = $null; $readonlyPw = $null
}
