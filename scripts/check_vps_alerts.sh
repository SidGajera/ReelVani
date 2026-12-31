#!/usr/bin/env bash
# Lightweight VPS health and alert checker (cron or systemd timer every 5 min).
# Checks:
#   - disk usage > 70%
#   - RAM usage > 85%
#   - 15m load average > CPU count
#   - failed systemd units
#   - Redis dead-letter queues (dlq:*) > 0
#   - newest backup older than 26 hours
#   - local /health endpoint
# Exits non-zero if any alert triggers. Never prints secrets.
set -euo pipefail

BACKUP_DIR="${BACKUP_DIR:-/var/backups/reelvani/daily}"
OFFSITE_DB_STAMP="${OFFSITE_DB_STAMP:-/var/backups/reelvani/offsite-last-db-backup.ts}"
OFFSITE_MEDIA_STAMP="${OFFSITE_MEDIA_STAMP:-/var/backups/reelvani/offsite-last-media-sync.ts}"
RESTORE_DRILL_STAMP="${RESTORE_DRILL_STAMP:-/var/backups/reelvani/last-restore-drill.date}"
BACKUP_LOG_FILE="${BACKUP_LOG_FILE:-/opt/reelvani/current/docs/BACKUP_LOG.md}"
HEALTH_URL="${HEALTH_URL:-http://127.0.0.1:8000/health}"
ENV_FILE="${ENV_FILE:-/etc/reelvani/production.env}"

ALERTS=()

DISK_PCT="$(df -P / | awk 'NR==2 {gsub("%",""); print $5}')"
if [ "${DISK_PCT:-0}" -gt 70 ]; then
  ALERTS+=("DISK_HIGH: / is at ${DISK_PCT}% (> 70%)")
fi

MEM_USED_PCT="$(free | awk '/Mem:/ {printf("%d", ($3/$2)*100)}')"
if [ "${MEM_USED_PCT:-0}" -gt 85 ]; then
  ALERTS+=("RAM_HIGH: memory is at ${MEM_USED_PCT}% (> 85%)")
fi

NPROC="$(nproc)"
LOAD15="$(awk '{print $3}' /proc/loadavg)"
if awk -v l="$LOAD15" -v c="$NPROC" 'BEGIN { exit !(l > c) }'; then
  ALERTS+=("LOAD_HIGH: 15m load ${LOAD15} exceeds CPU count ${NPROC}")
fi

FAILED_UNITS="$(systemctl --failed --no-legend --plain | awk '{print $1}' | tr '\n' ' ' | sed 's/[[:space:]]*$//')"
if [ -n "$FAILED_UNITS" ]; then
  ALERTS+=("SYSTEMD_FAILED: ${FAILED_UNITS}")
fi

if [ -f "$ENV_FILE" ] && command -v redis-cli >/dev/null 2>&1; then
  REDIS_URL_VAL="$(grep '^REDIS_URL=' "$ENV_FILE" | head -n1 | cut -d= -f2- || true)"
  if [ -n "$REDIS_URL_VAL" ]; then
    DLQ_TOTAL=0
    for q in media asr render; do
      cnt="$(REDISCLI_AUTH="" redis-cli -u "$REDIS_URL_VAL" LLEN "dlq:${q}" 2>/dev/null || echo 0)"
      if [ "${cnt:-0}" -gt 0 ]; then
        DLQ_TOTAL=$((DLQ_TOTAL + cnt))
        ALERTS+=("DLQ_NONEMPTY: dlq:${q} has ${cnt} items")
      fi
    done
  fi
fi

if [ -d "$BACKUP_DIR" ]; then
  NEWEST="$(find "$BACKUP_DIR" -type f -name '*.dump*' -printf '%T@ %p\n' 2>/dev/null | sort -n | tail -n1 | awk '{print $1}' || true)"
  if [ -z "$NEWEST" ]; then
    ALERTS+=("BACKUP_MISSING: no backup files found in ${BACKUP_DIR}")
  else
    NOW_EPOCH="$(date +%s)"
    AGE_H=$(( (NOW_EPOCH - ${NEWEST%.*}) / 3600 ))
    if [ "$AGE_H" -gt 26 ]; then
      ALERTS+=("BACKUP_STALE: newest backup is ${AGE_H}h old (> 26h)")
    fi
  fi
else
  ALERTS+=("BACKUP_DIR_MISSING: ${BACKUP_DIR}")
fi

check_stamp_age_hours() {
  local stamp_file="$1"
  local label="$2"
  local max_hours="$3"
  if [ ! -f "$stamp_file" ]; then
    ALERTS+=("${label}_MISSING: ${stamp_file} not found")
    return
  fi
  local ts
  ts="$(tr -d '[:space:]' < "$stamp_file")"
  if ! [[ "$ts" =~ ^[0-9]+$ ]]; then
    ALERTS+=("${label}_INVALID: non-numeric timestamp in ${stamp_file}")
    return
  fi
  local now_epoch age_h
  now_epoch="$(date -u +%s)"
  age_h=$(( (now_epoch - ts) / 3600 ))
  if [ "$age_h" -gt "$max_hours" ]; then
    ALERTS+=("${label}_STALE: latest run is ${age_h}h old (> ${max_hours}h)")
  fi
}

check_stamp_age_hours "$OFFSITE_DB_STAMP" "OFFSITE_DB_BACKUP" 26
check_stamp_age_hours "$OFFSITE_MEDIA_STAMP" "OFFSITE_MEDIA_SYNC" 26

# Alert if monthly restore drill is older than 35 days (check stamp file or docs/BACKUP_LOG.md).
DRILL_DATE=""
if [ -f "$RESTORE_DRILL_STAMP" ]; then
  DRILL_DATE="$(tr -d '[:space:]' < "$RESTORE_DRILL_STAMP")"
elif [ -f "$BACKUP_LOG_FILE" ]; then
  DRILL_DATE="$(grep -E '^\|[[:space:]]*[0-9]{4}-[0-9]{2}-[0-9]{2}.*\|[[:space:]]*PASS[[:space:]]*\|' "$BACKUP_LOG_FILE" | tail -n1 | awk -F'|' '{gsub(/[[:space:]]/,"",$2); print $2}' || true)"
fi
if [ -z "$DRILL_DATE" ]; then
  ALERTS+=("RESTORE_DRILL_MISSING: no PASS restore drill date found (> 35 days policy)")
else
  DRILL_EPOCH="$(date -u -d "$DRILL_DATE" +%s 2>/dev/null || echo 0)"
  NOW_EPOCH="$(date -u +%s)"
  if [ "$DRILL_EPOCH" -le 0 ]; then
    ALERTS+=("RESTORE_DRILL_INVALID: could not parse date '${DRILL_DATE}'")
  else
    DRILL_AGE_DAYS=$(( (NOW_EPOCH - DRILL_EPOCH) / 86400 ))
    if [ "$DRILL_AGE_DAYS" -gt 35 ]; then
      ALERTS+=("RESTORE_DRILL_STALE: latest PASS restore drill is ${DRILL_AGE_DAYS}d old (> 35d)")
    fi
  fi
fi

if ! curl -fsS --max-time 5 "$HEALTH_URL" >/dev/null 2>&1; then
  ALERTS+=("HEALTH_DOWN: ${HEALTH_URL} failed")
fi

if [ "${#ALERTS[@]}" -gt 0 ]; then
  printf 'ALERT: %s\n' "${ALERTS[@]}" >&2
  exit 1
fi

echo "OK: disk=${DISK_PCT}% ram=${MEM_USED_PCT}% load15=${LOAD15}/${NPROC} systemd=ok dlq=0 backup=fresh health=ok"
