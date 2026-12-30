#!/usr/bin/env bash
# Daily encrypted PostgreSQL custom-format dump with 30-day retention.
# Uses PGHOST/PGPORT/PGUSER/PGDATABASE or ~/.pgpass for credentials (never hard-coded).
set -euo pipefail
: "${BACKUP_GPG_RECIPIENT:?set BACKUP_GPG_RECIPIENT}"
DB_NAME="${PGDATABASE:-reelvani}"
DEST="${BACKUP_DIR:-$HOME/backups/postgres}"
mkdir -p "$DEST"
FILE="$DEST/${DB_NAME}-$(date -u +%Y%m%dT%H%M%SZ).dump.gpg"
pg_dump --format=custom --no-owner --no-acl "$DB_NAME" | gpg --encrypt --recipient "$BACKUP_GPG_RECIPIENT" > "$FILE"
find "$DEST" -name "${DB_NAME}-*.dump.gpg" -mtime +30 -delete
echo "wrote $FILE"
