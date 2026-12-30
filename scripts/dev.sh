#!/usr/bin/env bash
# Starts PostgreSQL/Redis checks, API, web and the local media server. Fails loudly if down.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
fail() { echo "ERROR: $1" >&2; exit 1; }

[ -f "$ROOT/.env" ] || fail ".env missing. Run: cp .env.example .env and fill your PostgreSQL password."
[ -d "$ROOT/apps/web/node_modules/next" ] || fail "Web app not scaffolded yet. Run Step 1 first."
command -v pg_isready >/dev/null || fail "pg_isready not found. Install PostgreSQL 16+."
pg_isready -h 127.0.0.1 -p 5432 -q || fail "PostgreSQL is not running on 127.0.0.1:5432."
command -v redis-cli >/dev/null || fail "redis-cli not found. Install Redis."
redis-cli -h 127.0.0.1 -p 6379 ping >/dev/null || fail "Redis is not running on 127.0.0.1:6379."

cd "$ROOT/apps/api"
[ -d .venv ] || python3 -m venv .venv
. .venv/bin/activate
pip install -q -r requirements.txt

(uvicorn app.main:app --reload --port 8000) & API_PID=$!
(cd "$ROOT/media-storage" && python3 -m http.server 8080 --bind 127.0.0.1) & MEDIA_PID=$!
(cd "$ROOT/apps/web" && npm run dev) & WEB_PID=$!
trap 'kill $API_PID $MEDIA_PID $WEB_PID 2>/dev/null' EXIT

for url in http://127.0.0.1:8000/health http://127.0.0.1:8080/ ; do
  for i in $(seq 1 20); do curl -fs "$url" >/dev/null && break || sleep 1; [ "$i" = 20 ] && fail "$url did not come up"; done
done
echo "API :8000  media :8080  web :3000. Ctrl+C to stop."
wait
