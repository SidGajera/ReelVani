#!/usr/bin/env bash
# Nightly media storage sync to an OFFSITE bucket (Cloudflare R2 or Backblaze B2).
# Copies new/changed objects with checksum verification and keeps deleted/overwritten
# objects protected for 30 days under a dated `deleted/YYYY-MM-DD/` prefix.
#
# Uses rclone when installed (recommended), else falls back to scripts/migrate_storage.py.
# Never prints credentials.
#
# Env vars:
#   SRC_REMOTE_PATH         (rclone mode, e.g. garage:reelvani-prod)
#   OFFSITE_REMOTE_PATH     (rclone mode, e.g. r2backup:reelvani-offsite)
#   S3_BUCKET / BACKUP_MEDIA_S3_BUCKET (fallback migrate_storage.py mode)
#   BACKUP_S3_ENDPOINT_URL  (must differ from live S3_ENDPOINT_URL)
#   MEDIA_SYNC_STAMP_FILE   (default: /var/backups/reelvani/offsite-last-media-sync.ts)
set -euo pipefail

TODAY="$(date -u +%Y-%m-%d)"
STAMP_FILE="${MEDIA_SYNC_STAMP_FILE:-/var/backups/reelvani/offsite-last-media-sync.ts}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

if [ "${BACKUP_REQUIRE_OFFSITE:-0}" = "1" ] && [ -n "${S3_ENDPOINT_URL:-}" ] && [ -n "${BACKUP_S3_ENDPOINT_URL:-}" ]; then
  if [ "$BACKUP_S3_ENDPOINT_URL" = "$S3_ENDPOINT_URL" ]; then
    echo "[offsite_media_sync] ERROR: BACKUP_S3_ENDPOINT_URL matches live S3_ENDPOINT_URL." >&2
    exit 1
  fi
fi

if command -v rclone >/dev/null 2>&1 && [ -n "${SRC_REMOTE_PATH:-}" ] && [ -n "${OFFSITE_REMOTE_PATH:-}" ]; then
  echo "[offsite_media_sync] Syncing via rclone with checksum verification (30-day delete protection)..."
  rclone sync "$SRC_REMOTE_PATH" "${OFFSITE_REMOTE_PATH}/current" \
    --checksum \
    --fast-list \
    --backup-dir "${OFFSITE_REMOTE_PATH}/deleted/${TODAY}" \
    --transfers 4 \
    --checkers 8 \
    --retries 3 \
    --stats 30s

  echo "[offsite_media_sync] Pruning delete-protection archive older than 30 days..."
  rclone delete --min-age 30d "${OFFSITE_REMOTE_PATH}/deleted"
  rclone rmdirs --leave-root "${OFFSITE_REMOTE_PATH}/deleted"
else
  echo "[offsite_media_sync] rclone remotes not configured; running SHA-256 verified S3 copy fallback..."
  : "${S3_BUCKET:?S3_BUCKET required}"
  : "${BACKUP_MEDIA_S3_BUCKET:?BACKUP_MEDIA_S3_BUCKET required}"
  SRC_S3_ENDPOINT_URL="${S3_ENDPOINT_URL:-}" \
  DST_S3_ENDPOINT_URL="${BACKUP_S3_ENDPOINT_URL:-}" \
  python3 "$SCRIPT_DIR/migrate_storage.py" \
    --src-bucket "$S3_BUCKET" \
    --dst-bucket "$BACKUP_MEDIA_S3_BUCKET"
  # Note: migrate_storage.py never deletes destination objects; configure a 30-day
  # lifecycle rule (noncurrent/deleted versions) on the offsite bucket (docs/MOVE_OUT.md).
fi

mkdir -p "$(dirname "$STAMP_FILE")"
date -u +%s > "$STAMP_FILE"
echo "[offsite_media_sync] Complete. Stamp updated: $STAMP_FILE"
