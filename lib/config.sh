#!/usr/bin/env bash
# Flat TOML loader for eval-notify config files.

NOTIFY_BACKEND="auto"
NOTIFY_URGENCY="normal"
NOTIFY_APP_NAME="eval-notify"
NOTIFY_TIMEOUT=6000

config_trim() {
  local value=$1
  value=${value#"${value%%[![:space:]]*}"}
  value=${value%"${value##*[![:space:]]}"}
  printf '%s' "$value"
}

config_unquote() {
  local value=$1
  value=${value%\"}
  value=${value#\"}
  printf '%s' "$value"
}

# Reads a flat table of string and integer keys. Sections and blank lines are
# skipped, inline comments are cut at the first hash.
config_load() {
  local file=$1
  if [ ! -f "$file" ]; then
    return 0
  fi
  local line key value
  while IFS= read -r line || [ -n "$line" ]; do
    line=$(config_trim "$line")
    case "$line" in
      ''|'#'*) continue ;;
      '['*) continue ;;
    esac
    key=${line%%=*}
    value=${line#*=}
    key=$(config_trim "$key")
    value=$(config_trim "$value")
    value=${value%%#*}
    value=$(config_trim "$value")
    case "$key" in
      backend) NOTIFY_BACKEND=$(config_unquote "$value") ;;
      urgency) NOTIFY_URGENCY=$(config_unquote "$value") ;;
      app_name) NOTIFY_APP_NAME=$(config_unquote "$value") ;;
      timeout_ms)
        case "$value" in
          ''|*[!0-9]*) ;;
          *) NOTIFY_TIMEOUT=$value ;;
        esac
        ;;
    esac
  done <"$file"
  return 0
}
