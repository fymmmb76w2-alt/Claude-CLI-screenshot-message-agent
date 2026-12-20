#!/bin/bash
# Pluggable notifier for the studying agent.
#   sourced by process.sh:  notify_text "<multi-line answer>"
#   run directly (test):    bash notify.sh "some text"     (reads config.env next to it)
#
# NOTIFY = comma separated backends (default "imessage"):
#   imessage  PHONE (+ send_imessage.applescript)           sends to your phone via Messages.app
#   macos     banner on this Mac via notify_macos.applescript   [MACOS_SOUND=Glass for a sound]
#   ntfy      NTFY_TOPIC [NTFY_SERVER=https://ntfy.sh] [NTFY_PRIORITY] [NTFY_TOKEN]
#   telegram  TELEGRAM_BOT_TOKEN, TELEGRAM_CHAT_ID
#   pushover  PUSHOVER_TOKEN, PUSHOVER_USER
# Every line is hard-split at 200 chars and delivered as its own notification.
# Delay between lines (seconds): imessage IMESSAGE_DELAY or SEND_DELAY (5); others <NAME>_DELAY or NOTIFY_DELAY (1).
# Backends run in parallel; one failing never stops the others. Failures are logged, never fatal.
# Test hooks: SEND_CMD (imessage: called as `$SEND_CMD "<line>" "<phone>"`), MACOS_CMD (`<line>` `<title>`),
#             CURL_CMD (replaces curl for ntfy/telegram/pushover), TELEGRAM_API (base URL).
# Must stay compatible with bash 3.2 (macOS).

NOTIFY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

_nlog() {
  if type log >/dev/null 2>&1; then log "$*"
  else printf '%s %s\n' "$(date '+%F %T')" "$*" >> "${LOG:-$NOTIFY_DIR/agent.log}"; fi
}

# RFC 2047 encode a header value when it contains non-ASCII (ntfy decodes it)
_hdr() {
  if printf '%s' "$1" | LC_ALL=C grep -q '[^ -~]'; then
    printf '=?UTF-8?B?%s?=' "$(printf '%s' "$1" | base64 | tr -d '\n')"
  else
    printf '%s' "$1"
  fi
}
_curl() { "${CURL_CMD:-curl}" "$@"; }

notify_imessage() { # $1 line
  [ -n "${PHONE:-}" ] || { _nlog "imessage: PHONE is not set"; return 1; }
  if [ -n "${SEND_CMD:-}" ]; then
    $SEND_CMD "$1" "$PHONE" >> "${LOG:-/dev/null}" 2>&1
  else
    osascript "${SEND_SCRIPT:-$NOTIFY_DIR/send_imessage.applescript}" "$1" "$PHONE" >> "${LOG:-/dev/null}" 2>&1
  fi
}

notify_macos() { # $1 line, $2 title
  if [ -n "${MACOS_CMD:-}" ]; then
    $MACOS_CMD "$1" "$2" >> "${LOG:-/dev/null}" 2>&1
  else
    osascript "${NOTIFY_MACOS_SCRIPT:-$NOTIFY_DIR/notify_macos.applescript}" "$1" "$2" "${MACOS_SOUND:-}" >> "${LOG:-/dev/null}" 2>&1
  fi
}

notify_ntfy() { # $1 line, $2 title
  [ -n "${NTFY_TOPIC:-}" ] || { _nlog "ntfy: NTFY_TOPIC is not set"; return 1; }
  local base="${NTFY_SERVER:-https://ntfy.sh}" out
  local args=(-sS --fail --max-time "${NOTIFY_TIMEOUT:-15}" -H "Title: $(_hdr "$2")")
  if [ -n "${NTFY_PRIORITY:-}" ]; then args+=(-H "Priority: $NTFY_PRIORITY"); fi
  if [ -n "${NTFY_TOKEN:-}" ]; then args+=(-H "Authorization: Bearer $NTFY_TOKEN"); fi
  args+=(--data-raw "$1" "${base%/}/$NTFY_TOPIC") # --data-raw: a line starting with @ must not be read as a file
  out=$(_curl "${args[@]}" 2>&1 >/dev/null) || { _nlog "ntfy: curl failed: $out"; return 1; }
}

notify_telegram() { # $1 line
  [ -n "${TELEGRAM_BOT_TOKEN:-}" ] && [ -n "${TELEGRAM_CHAT_ID:-}" ] || { _nlog "telegram: TELEGRAM_BOT_TOKEN/TELEGRAM_CHAT_ID not set"; return 1; }
  local out url="${TELEGRAM_API:-https://api.telegram.org}/bot${TELEGRAM_BOT_TOKEN}/sendMessage"
  out=$(_curl -sS --max-time "${NOTIFY_TIMEOUT:-15}" -X POST "$url" \
        --data-urlencode "chat_id=$TELEGRAM_CHAT_ID" --data-urlencode "text=$1" 2>&1) \
    || { _nlog "telegram: curl failed: ${out//"$TELEGRAM_BOT_TOKEN"/***}"; return 1; }
  case "$out" in *'"ok":true'*) return 0;; esac
  _nlog "telegram: API error: ${out//"$TELEGRAM_BOT_TOKEN"/***}"; return 1
}

notify_pushover() { # $1 line, $2 title
  [ -n "${PUSHOVER_TOKEN:-}" ] && [ -n "${PUSHOVER_USER:-}" ] || { _nlog "pushover: PUSHOVER_TOKEN/PUSHOVER_USER not set"; return 1; }
  local out
  out=$(_curl -sS --max-time "${NOTIFY_TIMEOUT:-15}" https://api.pushover.net/1/messages.json \
        --form-string "token=$PUSHOVER_TOKEN" --form-string "user=$PUSHOVER_USER" \
        --form-string "title=$2" --form-string "message=$1" 2>&1) \
    || { _nlog "pushover: curl failed: $out"; return 1; }
  case "$out" in *'"status":1'*) return 0;; esac
  _nlog "pushover: API error: $out"; return 1
}

_notify_delay() {
  case "$1" in
    imessage) printf '%s' "${IMESSAGE_DELAY:-${SEND_DELAY:-5}}";;
    macos)    printf '%s' "${MACOS_DELAY:-${NOTIFY_DELAY:-1}}";;
    ntfy)     printf '%s' "${NTFY_DELAY:-${NOTIFY_DELAY:-1}}";;
    telegram) printf '%s' "${TELEGRAM_DELAY:-${NOTIFY_DELAY:-1}}";;
    pushover) printf '%s' "${PUSHOVER_DELAY:-${NOTIFY_DELAY:-1}}";;
  esac
}

_notify_try() { # $1 backend, $2 line, $3 title; network backends get one retry
  "notify_$1" "$2" "$3" && return 0
  case "$1" in
    ntfy|telegram|pushover) sleep "${NOTIFY_RETRY_DELAY:-5}"; "notify_$1" "$2" "$3" && return 0;;
  esac
  return 1
}

# deliver every line through ONE backend, with that backend's delay; returns 1 if any line failed
_notify_run_backend() { # $1 backend, $2 lines
  local b="$1" line first=1 title="${NOTIFY_TITLE:-Study agent}" fails=0 delay
  delay=$(_notify_delay "$b")
  while IFS= read -r line; do
    [ -n "${line//[[:space:]]/}" ] || continue
    [ "$first" = 1 ] || sleep "$delay"
    first=0
    if _notify_try "$b" "$line" "$title"; then :; else _nlog "NOTIFY FAILED backend=$b line=$(printf '%.40s' "$line")"; fails=$((fails+1)); fi
    # a line like "3. Duan's estimator:" becomes the title of the following lines
    case "$line" in *:) if [ ${#line} -le 100 ]; then title="${line%:}"; fi;; esac
  done <<< "$2"
  [ "$fails" = 0 ]
}

# $1 = text. Returns 0 if every backend delivered every line, 1 otherwise.
notify_text() {
  local list="${NOTIFY:-imessage}" lines b rc=0 pid
  local pids=""
  list="${list//[[:space:]]/}"
  lines=$(printf '%s\n' "$1" | fold -s -w 200) # hard limit: no message longer than 200 characters
  local IFS=','
  for b in $list; do
    case "$b" in
      imessage|macos|ntfy|telegram|pushover) ;;
      "") continue;;
      *) _nlog "NOTIFY: unknown backend '$b' (use imessage,macos,ntfy,telegram,pushover)"; rc=1; continue;;
    esac
    ( IFS=$' \t\n'; _notify_run_backend "$b" "$lines" ) &
    pids="$pids $!"
  done
  IFS=$' \t\n'
  for pid in $pids; do wait "$pid" || rc=1; done
  return $rc
}

# --- direct run: bash notify.sh "text"  (test notifications through every configured backend) ---
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  [ $# -ge 1 ] || { echo "usage: [NOTIFY=ntfy,macos] bash notify.sh \"text\""; exit 2; }
  _keep=NOTIFY\ NTFY_SERVER\ NTFY_TOPIC\ NTFY_TOKEN\ NTFY_PRIORITY\ TELEGRAM_BOT_TOKEN\ TELEGRAM_CHAT_ID\ PUSHOVER_TOKEN\ PUSHOVER_USER\ NOTIFY_DELAY\ SEND_DELAY
  _saved=$(for _v in $_keep; do if [ -n "${!_v+x}" ]; then printf '%s=%q\n' "$_v" "${!_v}"; fi; done)
  CONF="${STUDY_AGENT_CONF:-$NOTIFY_DIR/config.env}"
  # shellcheck disable=SC1090
  [ -f "$CONF" ] && source "$CONF"
  eval "$_saved" # variables given in the environment win over config.env
  LOG="${LOG:-$NOTIFY_DIR/agent.log}"
  log() { printf '%s %s\n' "$(date '+%F %T')" "$*" >> "$LOG"; echo "$*" >&2; }
  echo "Notifying via: ${NOTIFY:-imessage}"
  if notify_text "$*"; then echo "OK: delivered via ${NOTIFY:-imessage}"; else echo "Some backend failed (details above and in $LOG)"; exit 1; fi
fi
