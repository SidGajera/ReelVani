#!/usr/bin/env bash
# Zero-guesswork deployment script for Hostinger KVM VPS (NO Docker).
# Steps:
#   1. Checkout/pull release into /opt/reelvani/releases/<UTC_TIMESTAMP>
#   2. Install Python deps (API + worker) in shared venv, build apps/web (+ apps/admin)
#   3. Take a pg_dump backup BEFORE every migration (fails fast on error)
#   4. Run alembic upgrade head strictly as reelvani_owner (MIGRATION_DATABASE_URL)
#   5. Atomically swap /opt/reelvani/current symlink
#   6. Restart systemd units one by one with /health and /ready checks
#   7. Auto-rollback to previous release if /ready fails
#   8. Keep only the last 3 releases
#
# Usage:
#   sudo bash scripts/deploy.sh [--env production|staging] [--ref <git-ref>]
#
# Never prints .env values or secrets.
set -euo pipefail

DEPLOY_ENV="production"
GIT_REF="main"
SNAPSHOT_ID="${HOSTINGER_SNAPSHOT_ID:-}"
SKIP_SNAPSHOT_CHECK=0
while [ $# -gt 0 ]; do
  case "$1" in
    --env) DEPLOY_ENV="$2"; shift 2 ;;
    --ref) GIT_REF="$2"; shift 2 ;;
    --snapshot-id) SNAPSHOT_ID="$2"; shift 2 ;;
    --skip-snapshot-check) SKIP_SNAPSHOT_CHECK=1; shift ;;
    *) echo "Unknown arg: $1" >&2; exit 2 ;;
  esac
done

if [ "$DEPLOY_ENV" != "production" ] && [ "$DEPLOY_ENV" != "staging" ]; then
  echo "ERROR: --env must be 'production' or 'staging'." >&2
  exit 2
fi

if [ "$(id -u)" -ne 0 ]; then
  echo "ERROR: run with sudo so systemd services and root-owned env files can be managed." >&2
  exit 1
fi

APP_ROOT="${APP_ROOT:-/opt/reelvani}"
REPO_URL="${REPO_URL:-}"
ENV_FILE="/etc/reelvani/${DEPLOY_ENV}.env"
BACKUP_DIR="/var/backups/reelvani/pre-migrate"
KEEP_RELEASES=3

if [ "$DEPLOY_ENV" = "staging" ]; then
  UNIT_PREFIX="reelvani-staging"
  API_PORT=18000
  WEB_PORT=13000
  RELEASES_DIR="$APP_ROOT/staging/releases"
  CURRENT_LINK="$APP_ROOT/staging/current"
  VENV_DIR="$APP_ROOT/staging/venv"
else
  UNIT_PREFIX="reelvani"
  API_PORT=8000
  WEB_PORT=3000
  RELEASES_DIR="$APP_ROOT/releases"
  CURRENT_LINK="$APP_ROOT/current"
  VENV_DIR="$APP_ROOT/venv"
fi

[ -f "$ENV_FILE" ] || { echo "ERROR: Missing $ENV_FILE" >&2; exit 1; }
chmod 600 "$ENV_FILE"

# Load env values silently without printing anything.
set -a
# shellcheck source=/dev/null
source "$ENV_FILE"
set +a

: "${MIGRATION_DATABASE_URL:?MIGRATION_DATABASE_URL missing in $ENV_FILE}"

if [ -z "$REPO_URL" ] && [ -L "$CURRENT_LINK" ] && [ -d "$CURRENT_LINK/.git" ]; then
  REPO_URL="$(git -C "$CURRENT_LINK" remote get-url origin)"
fi
[ -n "$REPO_URL" ] || { echo "ERROR: Set REPO_URL on first deploy." >&2; exit 1; }

STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
NEW_RELEASE="$RELEASES_DIR/$STAMP"
PREV_RELEASE=""
if [ -L "$CURRENT_LINK" ]; then
  PREV_RELEASE="$(readlink -f "$CURRENT_LINK")"
fi

log() { echo "[deploy:${DEPLOY_ENV}] $*"; }

# Require a confirmed Hostinger VPS snapshot before every production deploy/migration.
if [ "$DEPLOY_ENV" = "production" ] && [ "$SKIP_SNAPSHOT_CHECK" -eq 0 ]; then
  if [ -z "$SNAPSHOT_ID" ]; then
    echo "ERROR: Production deploy requires a Hostinger VPS snapshot first." >&2
    echo "Take a snapshot in Hostinger hPanel (or via API), then pass --snapshot-id <id> (or set HOSTINGER_SNAPSHOT_ID)." >&2
    echo "Emergency override: --skip-snapshot-check (document reason in docs/BACKUP_LOG.md)." >&2
    exit 1
  fi
  log "Confirmed pre-deploy Hostinger VPS snapshot: $SNAPSHOT_ID"
fi

wait_for_ready() {
  local url="$1"
  local attempts=15
  local i
  for i in $(seq 1 "$attempts"); do
    if curl -fsS --max-time 3 "$url" >/dev/null; then
      return 0
    fi
    sleep 2
  done
  return 1
}

restart_stack() {
  local units=(
    "${UNIT_PREFIX}-api.service"
    "${UNIT_PREFIX}-outbox.service"
    "${UNIT_PREFIX}-worker-media.service"
    "${UNIT_PREFIX}-worker-asr.service"
    "${UNIT_PREFIX}-worker-render.service"
    "${UNIT_PREFIX}-web.service"
  )
  for u in "${units[@]}"; do
    if systemctl list-unit-files "$u" >/dev/null 2>&1; then
      log "Restarting $u..."
      systemctl restart "$u"
      if [ "$u" = "${UNIT_PREFIX}-api.service" ]; then
        wait_for_ready "http://127.0.0.1:${API_PORT}/health" || return 1
      fi
      if [ "$u" = "${UNIT_PREFIX}-web.service" ]; then
        wait_for_ready "http://127.0.0.1:${WEB_PORT}/" || return 1
      fi
    fi
  done
  if systemctl list-unit-files "${UNIT_PREFIX}-admin.service" >/dev/null 2>&1; then
    log "Restarting ${UNIT_PREFIX}-admin.service..."
    systemctl restart "${UNIT_PREFIX}-admin.service"
  fi
  return 0
}

rollback() {
  if [ -z "$PREV_RELEASE" ] || [ ! -d "$PREV_RELEASE" ]; then
    log "ERROR: No previous release available for automatic rollback."
    exit 1
  fi
  log "Rolling back symlink to $PREV_RELEASE..."
  ln -sfn "$PREV_RELEASE" "$CURRENT_LINK"
  restart_stack || true
  if wait_for_ready "http://127.0.0.1:${API_PORT}/ready"; then
    log "Rollback succeeded; previous release is healthy."
  else
    log "CRITICAL: Previous release /ready check also failed! Check journalctl and restore pre-migrate backup."
  fi
  exit 1
}

log "1. Fetching release $GIT_REF into $NEW_RELEASE..."
mkdir -p "$RELEASES_DIR" "$BACKUP_DIR"
git clone --depth 1 --branch "$GIT_REF" "$REPO_URL" "$NEW_RELEASE"
chown -R deploy:deploy "$NEW_RELEASE"

log "2. Installing Python dependencies into $VENV_DIR..."
if [ ! -x "$VENV_DIR/bin/python" ]; then
  python3 -m venv "$VENV_DIR"
fi
"$VENV_DIR/bin/pip" install --upgrade pip >/dev/null
"$VENV_DIR/bin/pip" install -r "$NEW_RELEASE/apps/api/requirements.txt" >/dev/null
if [ -f "$NEW_RELEASE/apps/worker/requirements.txt" ]; then
  "$VENV_DIR/bin/pip" install -r "$NEW_RELEASE/apps/worker/requirements.txt" >/dev/null
fi

log "3. Building apps/web (and apps/admin if present)..."
(
  cd "$NEW_RELEASE/apps/web"
  sudo -u deploy env \
    NEXT_PUBLIC_SITE_URL="${SITE_URL}" \
    NEXT_PUBLIC_API_URL="${API_PUBLIC_URL}" \
    NEXT_PUBLIC_MEDIA_BASE_URL="${MEDIA_BASE_URL}" \
    API_INTERNAL_URL="http://127.0.0.1:${API_PORT}" \
    sh -c 'npm ci --no-audit --no-fund && npm run build'
)
if [ -f "$NEW_RELEASE/apps/admin/package.json" ]; then
  (
    cd "$NEW_RELEASE/apps/admin"
    sudo -u deploy env \
      NEXT_PUBLIC_API_URL="${API_PUBLIC_URL}" \
      sh -c 'npm ci --no-audit --no-fund && npm run build'
  )
fi

log "4. Taking pre-migration pg_dump backup..."
DUMP_URL="${MIGRATION_DATABASE_URL/postgresql+psycopg:\/\//postgresql://}"
DUMP_URL="${DUMP_URL/postgresql+asyncpg:\/\//postgresql://}"
DUMP_FILE="$BACKUP_DIR/${DEPLOY_ENV}-${STAMP}.dump"
pg_dump --format=custom --no-owner --no-acl --dbname="$DUMP_URL" --file="$DUMP_FILE"
chmod 600 "$DUMP_FILE"
log "Backup saved: $DUMP_FILE"

log "5. Running Alembic upgrade head as reelvani_owner..."
(
  cd "$NEW_RELEASE/apps/api"
  MIGRATION_DATABASE_URL="$MIGRATION_DATABASE_URL" "$VENV_DIR/bin/alembic" upgrade head
)

log "6. Switching current symlink to $NEW_RELEASE..."
ln -sfn "$NEW_RELEASE" "$CURRENT_LINK"

log "7. Restarting services and verifying /ready..."
if ! restart_stack; then
  log "ERROR: Service restart failed during deploy."
  rollback
fi

if ! wait_for_ready "http://127.0.0.1:${API_PORT}/ready"; then
  log "ERROR: /ready failed after deploy."
  rollback
fi

if [ -n "${SMOKE_BASE_URL:-}" ] || [ "${DEPLOY_RUN_SMOKE:-1}" = "1" ]; then
  TARGET_SMOKE_URL="${SMOKE_BASE_URL:-http://127.0.0.1:${API_PORT}}"
  log "8. Running post-deploy smoke test against ${TARGET_SMOKE_URL}..."
  if ! "$VENV_DIR/bin/python" "$NEW_RELEASE/scripts/smoke_full_flow.py" --base-url "$TARGET_SMOKE_URL"; then
    log "ERROR: Post-deploy smoke test failed! Rolling back."
    rollback
  fi
fi

log "9. Pruning old releases (keeping last $KEEP_RELEASES)..."
ls -1dt "$RELEASES_DIR"/*/ 2>/dev/null | tail -n +$((KEEP_RELEASES + 1)) | xargs -r rm -rf

log "Deploy complete: $NEW_RELEASE"
