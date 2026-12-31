#!/usr/bin/env bash
# Restore a PostgreSQL backup (.dump or .sql) into an EMPTY target database,
# then run scripts/verify_db_restore.py (row counts per table + FK integrity checks).
#
# Usage:
#   bash scripts/db_restore.sh --file path/to/backup.dump --target-url postgresql://... [--counts path/to/counts.json]
#
# Safety: refuses to restore into a non-empty database (public tables > 0).
set -euo pipefail

BACKUP_FILE=""
TARGET_URL=""
COUNTS_FILE=""

while [ $# -gt 0 ]; do
  case "$1" in
    --file) BACKUP_FILE="$2"; shift 2 ;;
    --target-url) TARGET_URL="$2"; shift 2 ;;
    --counts) COUNTS_FILE="$2"; shift 2 ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done

[ -n "$BACKUP_FILE" ] || { echo "ERROR: --file is required." >&2; exit 2; }
[ -n "$TARGET_URL" ] || { echo "ERROR: --target-url is required." >&2; exit 2; }
[ -f "$BACKUP_FILE" ] || { echo "ERROR: Backup file not found: $BACKUP_FILE" >&2; exit 1; }

CLEAN_URL="${TARGET_URL/postgresql+psycopg:\/\//postgresql://}"
CLEAN_URL="${CLEAN_URL/postgresql+asyncpg:\/\//postgresql://}"

# Refuse non-empty target database.
TABLE_COUNT="$(psql --dbname="$CLEAN_URL" -Atq -v ON_ERROR_STOP=1 -c "SELECT count(*) FROM pg_tables WHERE schemaname = 'public';")"
if [ "${TABLE_COUNT:-0}" -gt 0 ]; then
  echo "ERROR: Target database is NOT empty (${TABLE_COUNT} tables in public). Restore into an empty database." >&2
  exit 1
fi

RESTORE_FILE="$BACKUP_FILE"
TMP_DEC=""
cleanup() {
  if [ -n "$TMP_DEC" ] && [ -f "$TMP_DEC" ]; then
    rm -f "$TMP_DEC"
  fi
}
trap cleanup EXIT

if [[ "$BACKUP_FILE" == *.age ]]; then
  : "${BACKUP_AGE_IDENTITY:?Set BACKUP_AGE_IDENTITY path to your private age key file to decrypt .age backups.}"
  TMP_DEC="$(mktemp --suffix=.dump)"
  age --decrypt -i "$BACKUP_AGE_IDENTITY" -o "$TMP_DEC" "$BACKUP_FILE"
  RESTORE_FILE="$TMP_DEC"
elif [[ "$BACKUP_FILE" == *.gpg ]]; then
  TMP_DEC="$(mktemp --suffix=.dump)"
  gpg --batch --yes --decrypt --output "$TMP_DEC" "$BACKUP_FILE"
  RESTORE_FILE="$TMP_DEC"
fi

case "$RESTORE_FILE" in
  *.sql)
    echo "[db_restore] Restoring plain SQL dump into empty database..."
    psql --dbname="$CLEAN_URL" -v ON_ERROR_STOP=1 --single-transaction -f "$RESTORE_FILE"
    ;;
  *)
    echo "[db_restore] Restoring custom-format dump into empty database..."
    pg_restore --no-owner --no-acl --single-transaction --exit-on-error --dbname="$CLEAN_URL" "$RESTORE_FILE"
    ;;
esac

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
VERIFY_ARGS=(--target-url "$CLEAN_URL")
if [ -n "$COUNTS_FILE" ]; then
  VERIFY_ARGS+=(--expected-counts "$COUNTS_FILE")
fi
echo "[db_restore] Running row-count and foreign-key verification..."
python3 "$SCRIPT_DIR/verify_db_restore.py" "${VERIFY_ARGS[@]}"
echo "[db_restore] Restore and verification PASSED."
