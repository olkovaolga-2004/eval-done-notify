#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
BIN="$ROOT/bin/eval-done"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

failures=0

check() {
  local name=$1 expected=$2 actual=$3
  if [ "$expected" = "$actual" ]; then
    printf 'ok   %s\n' "$name"
  else
    printf 'FAIL %s: expected [%s] got [%s]\n' "$name" "$expected" "$actual"
    failures=$((failures + 1))
  fi
}

cat >"$TMP/eval-notify.toml" <<'EOF'
[notify]
backend = "terminal"
urgency = "low"
app_name = "eval-notify-test"
timeout_ms = 1500
EOF

set +e
out=$("$BIN" --config "$TMP/eval-notify.toml" --label smoke -- true 2>&1)
code=$?
set -e
check "success exit code" 0 "$code"
case "$out" in
  *"(exit 0)"*) check "success summary" ok ok ;;
  *) check "success summary" ok missing ;;
esac

set +e
out=$("$BIN" --config "$TMP/eval-notify.toml" --label broken -- sh -c 'exit 3' 2>&1)
code=$?
set -e
check "failure exit code" 3 "$code"
case "$out" in
  *"(exit 3)"*) check "failure summary" ok ok ;;
  *) check "failure summary" ok missing ;;
esac

set +e
out=$("$BIN" --config "$TMP/eval-notify.toml" --quiet --label hush -- true 2>&1)
code=$?
set -e
check "quiet exit code" 0 "$code"
case "$out" in
  *$'\a'*) check "quiet suppresses bell" ok bell ;;
  *) check "quiet suppresses bell" ok ok ;;
esac

set +e
"$BIN" --config "$TMP/eval-notify.toml" >/dev/null 2>&1
code=$?
set -e
check "missing command exits 64" 64 "$code"

set +e
out=$("$BIN" --config "$TMP/absent.toml" --label defaults -- true 2>&1)
code=$?
set -e
check "missing config falls back" 0 "$code"

if [ "$failures" -ne 0 ]; then
  printf '%d check(s) failed\n' "$failures"
  exit 1
fi
printf 'all checks passed\n'
