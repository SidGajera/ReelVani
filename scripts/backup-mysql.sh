#!/usr/bin/env bash
# Daily encrypted MySQL dump with 30 day retention. Needs BACKUP_GPG_RECIPIENT and ~/.my.cnf for credentials.
set -euo pipefail
: "${BACKUP_GPG_RECIPIENT:?set BACKUP_GPG_RECIPIENT}"
DEST="${BACKUP_DIR:-$HOME/backups/mysql}"; mkdir -p "$DEST"
FILE="$DEST/reelvani-$(date -u +%Y%m%dT%H%M%SZ).sql.gz.gpg"
mysqldump --single-transaction --routines --triggers reelvani | gzip | gpg --encrypt --recipient "$BACKUP_GPG_RECIPIENT" > "$FILE"
find "$DEST" -name 'reelvani-*.sql.gz.gpg' -mtime +30 -delete
echo "wrote $FILE"
