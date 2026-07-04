#!/usr/bin/env bash
# Backend detection and dispatch for desktop notifications.

notify_detect() {
  if command -v notify-send >/dev/null 2>&1; then
    printf 'notify-send'
  elif command -v osascript >/dev/null 2>&1; then
    printf 'osascript'
  else
    printf 'terminal'
  fi
}

notify_urgency_flag() {
  case "$NOTIFY_URGENCY" in
    low|critical) printf '%s' "$NOTIFY_URGENCY" ;;
    *) printf 'normal' ;;
  esac
}

notify_has_command() {
  case "$1" in
    notify-send|osascript) command -v "$1" >/dev/null 2>&1 ;;
    terminal) return 0 ;;
    *) return 1 ;;
  esac
}

# Sends one notification. Unknown or unavailable backends fall back to a
# terminal bell so the wrapper never fails on notification trouble.
notify_send() {
  local summary=$1 body=$2 status=$3
  local backend=$NOTIFY_BACKEND
  if [ "$backend" = "auto" ]; then
    backend=$(notify_detect)
  fi
  if ! notify_has_command "$backend"; then
    backend=terminal
  fi
  case "$backend" in
    notify-send)
      notify-send --app-name="$NOTIFY_APP_NAME" \
        --urgency="$(notify_urgency_flag)" \
        --expire-time="$NOTIFY_TIMEOUT" \
        "$summary" "$body" || true
      ;;
    osascript)
      osascript -e "display notification \"$body\" with title \"$summary\"" >/dev/null 2>&1 || true
      ;;
    *)
      printf '\a[%s] %s (exit %s)\n' "$NOTIFY_APP_NAME" "$summary" "$status"
      ;;
  esac
  return 0
}
