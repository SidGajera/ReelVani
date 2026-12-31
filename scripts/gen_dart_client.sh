#!/usr/bin/env bash
# Generate the typed Dart dio client into packages/dart_client from OpenAPI spec.
# Never hand-write API models inside apps/mobile.
#
# Usage:
#   bash scripts/gen_dart_client.sh
#
# Requires one of:
#   - openapi-generator-cli (npm install -g @openapitools/openapi-generator-cli)
#   - openapi-generator (Homebrew / package manager)
#   - docker (fallback in CI using openapitools/openapi-generator-cli:v7.10.0)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SPEC="$ROOT/packages/shared-contracts/openapi.json"
OUT="$ROOT/packages/dart_client"

[ -f "$SPEC" ] || { echo "ERROR: OpenAPI spec not found at $SPEC" >&2; exit 1; }

GEN_ARGS=(
  generate
  -i "$SPEC"
  -g dart-dio
  -o "$OUT"
  --additional-properties=pubName=reelvani_api,pubVersion=0.1.0,serializationLibrary=built_value
)

mkdir -p "$OUT"
if command -v openapi-generator-cli >/dev/null 2>&1; then
  openapi-generator-cli "${GEN_ARGS[@]}"
elif command -v openapi-generator >/dev/null 2>&1; then
  openapi-generator "${GEN_ARGS[@]}"
elif command -v docker >/dev/null 2>&1; then
  docker run --rm -v "$ROOT:/workspace" openapitools/openapi-generator-cli:v7.10.0 \
    generate \
    -i /workspace/packages/shared-contracts/openapi.json \
    -g dart-dio \
    -o /workspace/packages/dart_client \
    --additional-properties=pubName=reelvani_api,pubVersion=0.1.0,serializationLibrary=built_value
else
  echo "ERROR: Install openapi-generator-cli, openapi-generator, or docker to generate packages/dart_client." >&2
  exit 1
fi

if command -v dart >/dev/null 2>&1; then
  (
    cd "$OUT"
    dart pub get
    dart run build_runner build --delete-conflicting-outputs || true
  )
fi

echo "Generated Dart client in $OUT"
