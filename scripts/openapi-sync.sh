#!/usr/bin/env bash
# Export FastAPI OpenAPI spec to packages/shared-contracts and generate TypeScript types for apps/web.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PY="${ROOT}/apps/api/.venv/bin/python"
if [ ! -x "$PY" ]; then
  PY="${ROOT}/apps/api/.venv/Scripts/python.exe"
fi
if [ ! -x "$PY" ]; then
  PY="python3"
fi

"$PY" "$ROOT/scripts/export_openapi.py"

cd "$ROOT/apps/web"
npx openapi-typescript "$ROOT/packages/shared-contracts/openapi.json" -o "$ROOT/packages/shared-contracts/api-types.ts"
cp "$ROOT/packages/shared-contracts/api-types.ts" "$ROOT/apps/web/src/lib/api-types.ts"
echo "Synced packages/shared-contracts/openapi.json, packages/shared-contracts/api-types.ts, and apps/web/src/lib/api-types.ts"
