#!/bin/bash
# Checks everything the agent needs, from inside the background job, so that macOS asks for every permission during the setup
# and for the right program. process.sh runs it when check.request exists ("full", or "quiet" = no test messages).
# Writes check.result line by line: folder, downloads, claude, clipboard, one line per delivery method, done=1.
set -u
umask 077
APP_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1090
source "${STUDY_AGENT_CONF:-$APP_DIR/config.env}"
MODE="${1:-full}"; LOG="$APP_DIR/agent.log"; R="$APP_DIR/check.result"
log() { printf '%s check: %s\n' "$(date '+%F %T')" "$(printf '%s' "$*" | LC_ALL=C tr -d '\000-\037\177')" >> "$LOG"; }
put() { printf '%s=%s\n' "$1" "$2" >> "$R"; log "$1=$2"; }
# shellcheck disable=SC1091
source "$APP_DIR/notify.sh"
: > "$R"

writable() { # reading and writing; blocks while macOS shows its question
  local p="$1/.studying-agent-probe.$$"
  [ -d "$1" ] || { echo missing; return; }
  if ls "$1" >/dev/null 2>>"$LOG" && : > "$p" && rm -f "$p"; then echo ok; else echo denied; fi 2>>"$LOG"
}
put folder "$(writable "$WATCH_DIR")"
D="${DONE_DIR:-$HOME/Downloads}"; mkdir -p "$D" 2>/dev/null
put downloads "$(writable "$D")"

if [ "$MODE" = full ]; then
  ping_claude() { ( cd "$APP_DIR" && if command -v perl >/dev/null 2>&1; then perl -e 'alarm shift; exec @ARGV' 120 "$@"; else "$@"; fi ) </dev/null; }
  out="$(ping_claude "$CLAUDE_BIN" -p "Reply with the single word: ok" --model "${MODEL:-claude-opus-5-5}" --tools "" --setting-sources "" 2>&1)" && put claude ok || { log "claude said: $(printf '%.300s' "$out")"; put claude fail; }
  if [ "${CLIPBOARD:-1}" = 1 ]; then
    # copying needs no permission; the clipboard is not touched here, it may hold something of yours
    if command -v "${CLIP_CMD:-pbcopy}" >/dev/null 2>&1; then put clipboard ok; else put clipboard fail; fi
  fi
  T="$(mktemp "$APP_DIR/.check.XXXXXX")"
  for b in $(printf '%s' "${NOTIFY:-imessage}" | tr ',' ' '); do
    case "$b" in macos|ntfy|imessage) ;; *) continue;; esac
    : > "$T"
    if LOG="$T" _notify_try "$b" "Test message: the study agent can reach you." "Study agent"; then put "$b" ok
    elif grep -q -e '-1743' -e 'Not authori' "$T"; then put "$b" denied
    else put "$b" fail; fi
    cat "$T" >> "$LOG"
  done
  rm -f "$T"
fi
put done 1
