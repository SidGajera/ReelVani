#!/usr/bin/env bash
# PostgreSQL backup script with GFS retention (7 daily, 4 weekly, 12 monthly).
# Creates a custom-format dump (.dump) and optionally a plain SQL variant (--plain).
# Generates a per-table row-count manifest JSON for scripts/db_restore.sh verification.
# Uploads to a separate backup S3-compatible bucket when BACKUP_S3_BUCKET is set.
#
# Usage:
#   bash scripts/db_backup.sh [--plain] [--tier daily|weekly|monthly] [--out-dir DIR]
#
# Env vars (never hard-code secrets):
#   MIGRATION_DATABASE_URL or PGHOST/PGPORT/PGUSER/PGDATABASE/PGPASSFILE
#   BACKUP_S3_BUCKET (separate from live media bucket)
#   BACKUP_S3_ENDPOINT_URL (optional, for Garage/R2/B2)
#   BACKUP_AGE_RECIPIENT (recommended: age public key, e.g. age1...)
#   BACKUP_GPG_RECIPIENT (alternative: GPG encryption key id/email)
#   BACKUP_REQUIRE_OFFSITE (set 1 in production to reject localhost/same-VPS S3 endpoint)
#   BACKUP_STAMP_FILE (default: /var/backups/reelvani/offsite-last-db-backup.ts)
#   BACKUP_DIR (default: /var/backups/reelvani)
set -euo pipefail

WRITE_PLAIN=0
TIER=""
BACKUP_DIR="${BACKUP_DIR:-/var/backups/reelvani}"

while [ $# -gt 0 ]; do
  case "$1" in
    --plain) WRITE_PLAIN=1; shift ;;
    --tier) TIER="$2"; shift 2 ;;
    --out-dir) BACKUP_DIR="$2"; shift 2 ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done

# Auto-select GFS tier by UTC date when not forced.
DOW="$(date -u +%u)"   # 7 = Sunday
DOM="$(date -u +%d)"   # 01 = first day of month
if [ -z "$TIER" ]; then
  if [ "$DOM" = "01" ]; then
    TIER="monthly"
  elif [ "$DOW" = "7" ]; then
    TIER="weekly"
  else
    TIER="daily"
  fi
fi

STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
DB_LABEL="${PGDATABASE:-reelvani}"
DEST="$BACKUP_DIR/$TIER"
mkdir -p "$DEST" "$BACKUP_DIR/daily" "$BACKUP_DIR/weekly" "$BACKUP_DIR/monthly"

DUMP_ARGS=(--no-owner --no-acl)
CONN_URL=""
if [ -n "${MIGRATION_DATABASE_URL:-}" ]; then
  CONN_URL="${MIGRATION_DATABASE_URL/postgresql+psycopg:\/\//postgresql://}"
  CONN_URL="${CONN_URL/postgresql+asyncpg:\/\//postgresql://}"
  DUMP_ARGS+=(--dbname="$CONN_URL")
else
  DUMP_ARGS+=("$DB_LABEL")
fi

CUSTOM_FILE="$DEST/${DB_LABEL}-${STAMP}.dump"
MANIFEST_FILE="$DEST/${DB_LABEL}-${STAMP}.counts.json"

echo "[db_backup] Writing custom dump: $CUSTOM_FILE"
pg_dump --format=custom "${DUMP_ARGS[@]}" --file="$CUSTOM_FILE"

if [ "$WRITE_PLAIN" -eq 1 ]; then
  PLAIN_FILE="$DEST/${DB_LABEL}-${STAMP}.sql"
  echo "[db_backup] Writing plain SQL dump: $PLAIN_FILE"
  pg_dump --format=plain "${DUMP_ARGS[@]}" --file="$PLAIN_FILE"
fi

# Generate row-count manifest for restore verification (read-only query).
PSQL_ARGS=(-Atq -v ON_ERROR_STOP=1)
if [ -n "$CONN_URL" ]; then
  PSQL_ARGS+=(--dbname="$CONN_URL")
else
  PSQL_ARGS+=(-d "$DB_LABEL")
fi
ROW_SQL="SELECT json_object_agg(tbl, cnt) FROM (
  SELECT schemaname || '.' || tablename AS tbl,
         (xpath('/row/cnt/text()', query_to_xml(format('SELECT count(*) AS cnt FROM %I.%I', schemaname, tablename), false, true, '')))[1]::text::int AS cnt
  FROM pg_tables
  WHERE schemaname = 'public'
  ORDER BY tablename
) t;"
psql "${PSQL_ARGS[@]}" -c "$ROW_SQL" > "$MANIFEST_FILE"

# Compute SHA-256 checksums for integrity verification.
if command -v sha256sum >/dev/null 2>&1; then
  (cd "$DEST" && sha256sum "$(basename "$CUSTOM_FILE")" > "$(basename "$CUSTOM_FILE").sha256")
fi

# Refuse same-VPS/localhost endpoint when offsite mode is enforced.
if [ "${BACKUP_REQUIRE_OFFSITE:-0}" = "1" ]; then
  if [ -z "${BACKUP_S3_BUCKET:-}" ] || [ -z "${BACKUP_S3_ENDPOINT_URL:-}" ]; then
    echo "[db_backup] ERROR: BACKUP_REQUIRE_OFFSITE=1 requires BACKUP_S3_BUCKET and BACKUP_S3_ENDPOINT_URL (R2 or B2)." >&2
    exit 1
  fi
  if [[ "$BACKUP_S3_ENDPOINT_URL" == *"127.0.0.1"* ]] || [[ "$BACKUP_S3_ENDPOINT_URL" == *"localhost"* ]]; then
    echo "[db_backup] ERROR: BACKUP_S3_ENDPOINT_URL must be an offsite provider (not localhost/VPS)." >&2
    exit 1
  fi
  if [ -n "${S3_ENDPOINT_URL:-}" ] && [ "$BACKUP_S3_ENDPOINT_URL" = "$S3_ENDPOINT_URL" ]; then
    echo "[db_backup] ERROR: BACKUP_S3_ENDPOINT_URL matches live S3_ENDPOINT_URL; use a different provider." >&2
    exit 1
  fi
fi

# Encrypt before upload (prefers age if BACKUP_AGE_RECIPIENT is set, else gpg).
UPLOAD_FILE="$CUSTOM_FILE"
if [ -n "${BACKUP_AGE_RECIPIENT:-}" ] && command -v age >/dev/null 2>&1; then
  age -r "$BACKUP_AGE_RECIPIENT" -o "${CUSTOM_FILE}.age" "$CUSTOM_FILE"
  UPLOAD_FILE="${CUSTOM_FILE}.age"
  echo "[db_backup] Encrypted dump with age: $UPLOAD_FILE"
elif [ -n "${BACKUP_GPG_RECIPIENT:-}" ] && command -v gpg >/dev/null 2>&1; then
  gpg --batch --yes --encrypt --recipient "$BACKUP_GPG_RECIPIENT" --output "${CUSTOM_FILE}.gpg" "$CUSTOM_FILE"
  UPLOAD_FILE="${CUSTOM_FILE}.gpg"
  echo "[db_backup] Encrypted dump with gpg: $UPLOAD_FILE"
elif [ "${BACKUP_REQUIRE_OFFSITE:-0}" = "1" ]; then
  echo "[db_backup] ERROR: Offsite backup requires encryption (set BACKUP_AGE_RECIPIENT or BACKUP_GPG_RECIPIENT)." >&2
  exit 1
fi

# Upload to separate offsite backup bucket (Cloudflare R2 or Backblaze B2).
if [ -n "${BACKUP_S3_BUCKET:-}" ]; then
  if command -v aws >/dev/null 2>&1; then
    AWS_ARGS=()
    if [ -n "${BACKUP_S3_ENDPOINT_URL:-}" ]; then
      AWS_ARGS+=(--endpoint-url "$BACKUP_S3_ENDPOINT_URL")
    fi
    PREFIX="postgres/${TIER}"
    aws "${AWS_ARGS[@]}" s3 cp "$UPLOAD_FILE" "s3://${BACKUP_S3_BUCKET}/${PREFIX}/$(basename "$UPLOAD_FILE")"
    aws "${AWS_ARGS[@]}" s3 cp "$MANIFEST_FILE" "s3://${BACKUP_S3_BUCKET}/${PREFIX}/$(basename "$MANIFEST_FILE")"
    echo "[db_backup] Uploaded to s3://${BACKUP_S3_BUCKET}/${PREFIX}/"
    # Record UTC epoch stamp for 26-hour freshness alert (scripts/check_vps_alerts.sh).
    STAMP_FILE="${BACKUP_STAMP_FILE:-$BACKUP_DIR/offsite-last-db-backup.ts}"
    mkdir -p "$(dirname "$STAMP_FILE")"
    date -u +%s > "$STAMP_FILE"
    # Enforce remote GFS retention: 7 daily, 4 weekly, 12 monthly.
    prune_remote_keep_n() {
      local rprefix="$1"
      local keep="$2"
      aws "${AWS_ARGS[@]}" s3 ls "s3://${BACKUP_S3_BUCKET}/${rprefix}/" 2>/dev/null \
        | awk '{print $4}' | grep -E "^${DB_LABEL}-.*\.dump(\.(age|gpg))?$" | sort -r \
        | tail -n +$((keep + 1)) | while read -r rfile; do
          [ -n "$rfile" ] || continue
          aws "${AWS_ARGS[@]}" s3 rm "s3://${BACKUP_S3_BUCKET}/${rprefix}/${rfile}"
        done
    }
    prune_remote_keep_n "postgres/daily" 7
    prune_remote_keep_n "postgres/weekly" 4
    prune_remote_keep_n "postgres/monthly" 12
  else
    echo "[db_backup] WARNING: BACKUP_S3_BUCKET is set but 'aws' CLI is not installed." >&2
  fi
fi

# Enforce GFS local retention: keep 7 daily, 4 weekly, 12 monthly.
prune_keep_n() {
  local dir="$1"
  local keep="$2"
  if [ -d "$dir" ]; then
    ls -1t "$dir"/${DB_LABEL}-*.dump* 2>/dev/null | grep -v '\.sha256$' | tail -n +$((keep + 1)) | while read -r old; do
      rm -f "$old" "${old%.age}" "${old%.gpg}.counts.json" "${old%.age}.counts.json" "${old%.gpg}.sha256" "${old%.age}.sha256" "${old%.dump}.sql"
    done
  fi
}

prune_keep_n "$BACKUP_DIR/daily" 7
prune_keep_n "$BACKUP_DIR/weekly" 4
prune_keep_n "$BACKUP_DIR/monthly" 12

echo "[db_backup] Complete (tier=$TIER): $CUSTOM_FILE"
