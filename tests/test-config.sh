#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source=../lib/config.sh
. "$ROOT/lib/config.sh"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

cat >"$TMP/alt.toml" <<'EOF'
[notify]
backend = "osascript"
urgency = "critical"
app_name = "sweep"
timeout_ms = 900
EOF

config_load "$TMP/alt.toml"

fail=0

expect() {
  local name=$1 expected=$2 actual=$3
  if [ "$expected" = "$actual" ]; then
    printf 'ok   %s\n' "$name"
  else
    printf 'FAIL %s: expected [%s] got [%s]\n' "$name" "$expected" "$actual"
    fail=$((fail + 1))
  fi
}

expect "backend" "osascript" "$NOTIFY_BACKEND"
expect "urgency" "critical" "$NOTIFY_URGENCY"
expect "app name" "sweep" "$NOTIFY_APP_NAME"
expect "timeout" "900" "$NOTIFY_TIMEOUT"

config_load "$TMP/missing.toml"
expect "missing file keeps values" "osascript" "$NOTIFY_BACKEND"

if [ "$fail" -ne 0 ]; then
  exit 1
fi
printf 'config checks passed\n'
