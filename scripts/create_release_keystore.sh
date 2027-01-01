#!/usr/bin/env bash
set -euo pipefail

# Creates a Play Store upload keystore OUTSIDE the git repository.
# Never prints passwords. Never writes inside the repo directory.
OUT_DIR="${1:-$HOME/reelvani-secrets}"
ALIAS="${2:-reelvani-upload}"
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

mkdir -p "$OUT_DIR"
chmod 700 "$OUT_DIR"
RESOLVED_OUT="$(cd "$OUT_DIR" && pwd)"

case "$RESOLVED_OUT" in
  "$REPO_ROOT"|"$REPO_ROOT"/*)
    echo "Refusing to create keystore inside the git repository." >&2
    exit 1
    ;;
esac

KEYSTORE_PATH="$RESOLVED_OUT/reelvani-upload.jks"
if [[ -e "$KEYSTORE_PATH" ]]; then
  echo "Keystore already exists at $KEYSTORE_PATH. Refusing to overwrite." >&2
  exit 1
fi

read -r -s -p "Enter keystore password (hidden): " RV_STORE_PASS
echo ""
read -r -s -p "Enter key password (hidden, Enter to reuse store password): " RV_KEY_PASS
echo ""
RV_KEY_PASS="${RV_KEY_PASS:-$RV_STORE_PASS}"

export RV_STORE_PASS RV_KEY_PASS
trap 'unset RV_STORE_PASS RV_KEY_PASS' EXIT

keytool -genkeypair \
  -storetype PKCS12 \
  -keystore "$KEYSTORE_PATH" \
  -storepass:env RV_STORE_PASS \
  -keypass:env RV_KEY_PASS \
  -alias "$ALIAS" \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -dname "CN=ReelVani, O=Gajera Innovations, C=IN"

chmod 600 "$KEYSTORE_PATH"
echo "Created keystore at: $KEYSTORE_PATH"
echo "Alias: $ALIAS"
echo "Back up this file + alias + passwords in at least two separate encrypted locations."
