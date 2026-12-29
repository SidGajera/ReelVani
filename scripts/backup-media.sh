#!/usr/bin/env bash
# Incremental copy of media-storage/ to a SEPARATE disk or host. Never through git.
set -euo pipefail
: "${MEDIA_BACKUP_TARGET:?set MEDIA_BACKUP_TARGET (path or user@host:/path)}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
rsync -a --delete-excluded --exclude 'tmp/' "$ROOT/media-storage/" "$MEDIA_BACKUP_TARGET/"
