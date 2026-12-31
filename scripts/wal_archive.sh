#!/usr/bin/env bash
# Optional continuous PostgreSQL WAL archiving to the offsite backup bucket (PITR).
# Configure in postgresql.conf (only after testing backup/restore):
#   wal_level = replica
#   archive_mode = on
#   archive_timeout = 300
#   archive_command = '/opt/reelvani/current/scripts/wal_archive.sh %p %f'
#
# Env vars (loaded from /etc/reelvani/wal-backup.env, mode 600):
#   BACKUP_S3_BUCKET, BACKUP_S3_ENDPOINT_URL, BACKUP_AGE_RECIPIENT (or BACKUP_GPG_RECIPIENT)
set -euo pipefail

WAL_PATH="${1:?usage: wal_archive.sh <wal_path> <wal_filename>}"
WAL_NAME="${2:?usage: wal_archive.sh <wal_path> <wal_filename>}"

if [ -f /etc/reelvani/wal-backup.env ]; then
  set -a
  # shellcheck source=/dev/null
  source /etc/reelvani/wal-backup.env
  set +a
fi

: "${BACKUP_S3_BUCKET:?BACKUP_S3_BUCKET required}"
: "${BACKUP_S3_ENDPOINT_URL:?BACKUP_S3_ENDPOINT_URL required}"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

COMPRESSED="$TMP_DIR/${WAL_NAME}.gz"
gzip -c "$WAL_PATH" > "$COMPRESSED"

UPLOAD_FILE="$COMPRESSED"
DEST_NAME="${WAL_NAME}.gz"

if [ -n "${BACKUP_AGE_RECIPIENT:-}" ] && command -v age >/dev/null 2>&1; then
  age -r "$BACKUP_AGE_RECIPIENT" -o "${COMPRESSED}.age" "$COMPRESSED"
  UPLOAD_FILE="${COMPRESSED}.age"
  DEST_NAME="${WAL_NAME}.gz.age"
elif [ -n "${BACKUP_GPG_RECIPIENT:-}" ] && command -v gpg >/dev/null 2>&1; then
  gpg --batch --yes --encrypt --recipient "$BACKUP_GPG_RECIPIENT" --output "${COMPRESSED}.gpg" "$COMPRESSED"
  UPLOAD_FILE="${COMPRESSED}.gpg"
  DEST_NAME="${WAL_NAME}.gz.gpg"
fi

aws --endpoint-url "$BACKUP_S3_ENDPOINT_URL" s3 cp "$UPLOAD_FILE" "s3://${BACKUP_S3_BUCKET}/wal/${DEST_NAME}" --only-show-errors
