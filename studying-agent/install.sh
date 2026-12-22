#!/bin/bash
# usage: ./install.sh +420XXXXXXXXX [/path/to/watch/folder] [/install/dir (default ~/.studying-agent)] [/path/to/guide.md]
# notifications (environment variables, all optional; default NOTIFY=imessage, which needs the phone argument):
#   NOTIFY=imessage,macos,ntfy,telegram,pushover   (comma separated)
#   NTFY_TOPIC (generated if unset) NTFY_SERVER NTFY_PRIORITY NTFY_TOKEN
#   TELEGRAM_BOT_TOKEN TELEGRAM_CHAT_ID   PUSHOVER_TOKEN PUSHOVER_USER   MACOS_SOUND   NOTIFY_DELAY SEND_DELAY
# example: NOTIFY=ntfy,macos ./install.sh "" "/folder" "/dir" guide.md
set -eu
umask 077 # config, logs and plist are owner-only
# no arguments in a terminal: start the interactive menu
if [ "$#" -eq 0 ] && [ -t 0 ]; then exec "$(cd "$(dirname "$0")" && pwd)/setup.sh"; fi
[ "$(uname)" = Darwin ] || { echo "macOS required"; exit 1; }
PHONE="${1:-}"; WATCH_DIR="${2:-}"; APP="${3:-$HOME/.studying-agent}"; GUIDE_SRC="${4:-}"
NOTIFY="${NOTIFY:-imessage}"; NOTIFY="${NOTIFY//[[:space:]]/}"
has_backend() { case ",$NOTIFY," in *",$1,"*) return 0;; esac; return 1; }
_n=0
for _b in $(printf '%s' "$NOTIFY" | tr ',' ' '); do
  case "$_b" in imessage|macos|ntfy|telegram|pushover) _n=$((_n+1));; *) echo "unknown NOTIFY backend '$_b' (use imessage,macos,ntfy,telegram,pushover)"; exit 1;; esac
done
[ "$_n" -gt 0 ] || { echo "NOTIFY is empty"; exit 1; }
if has_backend imessage && [ -z "$PHONE" ]; then read -r -p "iMessage recipient (e.g. +420123456789): " PHONE; fi
[ -n "$WATCH_DIR" ] || read -r -p "Folder to watch (full path): " WATCH_DIR
PHONE="${PHONE//[[:space:]]/}"
if [ "$(printf '%s' "$WATCH_DIR$APP$PHONE" | LC_ALL=C tr -d '\000-\037\177')" != "$WATCH_DIR$APP$PHONE" ] || case "$WATCH_DIR$APP$PHONE" in *$'\n'*) true;; *) false;; esac; then echo "control characters (newline, escape, ...) are not allowed in the folder, install dir or phone number"; exit 1; fi
AUTO_UPDATE="${AUTO_UPDATE:-1}" # automatic updates are on unless switched off
HERE="$(cd "$(dirname "$0")" && pwd)"
if has_backend ntfy && [ -z "${NTFY_TOPIC:-}" ]; then
  NTFY_TOPIC="studying-$( (openssl rand -hex 16 2>/dev/null || od -An -N16 -tx1 /dev/urandom | tr -d ' \n') | tr -d '\n')"
  NTFY_TOPIC_GENERATED=1
fi
case "${NTFY_SERVER:-https://}" in https://*) ;; *) [ "${NTFY_ALLOW_HTTP:-}" = 1 ] || { echo "NTFY_SERVER must start with https:// (answers and tokens would travel unencrypted); set NTFY_ALLOW_HTTP=1 to override"; exit 1; };; esac
if has_backend telegram && { [ -z "${TELEGRAM_BOT_TOKEN:-}" ] || [ -z "${TELEGRAM_CHAT_ID:-}" ]; }; then
  echo "NOTIFY includes telegram: set TELEGRAM_BOT_TOKEN and TELEGRAM_CHAT_ID"; exit 1
fi
if has_backend pushover && { [ -z "${PUSHOVER_TOKEN:-}" ] || [ -z "${PUSHOVER_USER:-}" ]; }; then
  echo "NOTIFY includes pushover: set PUSHOVER_TOKEN and PUSHOVER_USER"; exit 1
fi
LABEL="com.studying-agent.$(printf '%s' "$APP" | shasum | cut -c1-8)"
# the official installer puts claude in ~/.local/bin, which a fresh Mac does not have in PATH
CLAUDE_BIN="$(command -v claude || PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin" command -v claude || true)"
[ -x "$CLAUDE_BIN" ] || { echo "claude CLI not found in PATH (install Claude Code and log in)"; exit 1; }

echo "Checking Claude CLI..."
"$CLAUDE_BIN" -p "Reply with the single word: ok" >/dev/null 2>&1 || { echo "claude CLI is installed but not logged in. Run 'claude' once and log in."; exit 1; }
mkdir -p "$APP" "$WATCH_DIR"
chmod 700 "$APP"
# copy to a temporary name and rename: a running copy of a script (launchd job, autoupdate) keeps reading its old file
for _f in process.sh notify.sh send_imessage.applescript notify_macos.applescript uninstall.sh control.sh autoupdate.sh; do
  cp "$HERE/$_f" "$APP/.new.$_f" && mv -f "$APP/.new.$_f" "$APP/$_f" || { echo "could not copy $_f"; exit 1; }
done
chmod +x "$APP/process.sh" "$APP/notify.sh" "$APP/uninstall.sh" "$APP/control.sh" "$APP/autoupdate.sh"
if [ -n "$GUIDE_SRC" ]; then
  [ -f "$GUIDE_SRC" ] || { echo "guide file not found: $GUIDE_SRC (path is relative to the current folder)"; exit 1; }
  GUIDE_SRC="$(cd "$(dirname "$GUIDE_SRC")" && pwd)/$(basename "$GUIDE_SRC")"
  cp "$GUIDE_SRC" "$APP/guide.md"
fi
VERSION="$(git -C "$HERE" describe --tags --always --match "agent-v*" 2>/dev/null | sed "s/^agent-v//" || true)"; [ -n "$VERSION" ] || { [ -f "$HERE/RELEASE_VERSION" ] && VERSION="$(tr -cd "0-9A-Za-z._-" < "$HERE/RELEASE_VERSION")"; }; [ -n "$VERSION" ] || VERSION=unknown
printf '%s' "$VERSION" > "$APP/VERSION"
# every value is written with %q: config.env is sourced by bash, so a folder named x$(cmd) must stay inert text
# settings that were added to config.env by hand survive a reinstall (their lines are copied as they are)
KEEP=""
if [ -f "$APP/config.env" ]; then
  for _v in NTFY_SERVER NTFY_PRIORITY NTFY_TOKEN MACOS_SOUND NOTIFY_DELAY SEND_DELAY AUTO_UPDATE_HOURS \
            MODEL DONE_DIR CLIPBOARD MAX_ANSWER_LINES MAX_ANSWER_BYTES MAX_FILE_BYTES MAX_FILES_PER_RUN CLAUDE_TIMEOUT; do
    case "$_v" in NTFY_*|MACOS_SOUND|*_DELAY|AUTO_*) [ -z "${!_v+x}" ] || continue;; esac # given to this call: written below
    _l="$(LC_ALL=C grep -a "^$_v=" "$APP/config.env" | tail -n 1 || true)"
    [ -z "$_l" ] || KEEP="$KEEP$_l"$'\n'
  done
fi
install -m 600 /dev/null "$APP/config.env"
{
  printf 'WATCH_DIR=%q\n' "$WATCH_DIR"
  printf 'PHONE=%q\n' "$PHONE"
  printf 'CLAUDE_BIN=%q\n' "$CLAUDE_BIN"
  printf 'SEND_SCRIPT=%q\n' "$APP/send_imessage.applescript"
  printf 'LABEL=%q\n' "$LABEL"
  printf 'NOTIFY=%q\n' "$NOTIFY"
  if [ -n "$GUIDE_SRC" ]; then printf 'GUIDE_FILE=%q\n' "$APP/guide.md"; printf 'GUIDE_SRC=%q\n' "$GUIDE_SRC"; fi
} > "$APP/config.env"
# optional notification settings (written with %q so tokens are quoted safely); config.env is chmod 600
for _v in NTFY_SERVER NTFY_TOPIC NTFY_PRIORITY NTFY_TOKEN TELEGRAM_BOT_TOKEN TELEGRAM_CHAT_ID PUSHOVER_TOKEN PUSHOVER_USER MACOS_SOUND NOTIFY_DELAY SEND_DELAY AUTO_UPDATE AUTO_UPDATE_HOURS; do
  if [ -n "${!_v:-}" ]; then printf '%s=%q\n' "$_v" "${!_v}" >> "$APP/config.env"; fi
done
printf '%s' "$KEEP" >> "$APP/config.env"
chmod 600 "$APP/config.env"

xe() { printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; } # XML-escape values placed in the plist
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
cat > "$PLIST" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
 <key>Label</key><string>$LABEL</string>
 <key>ProgramArguments</key><array><string>/bin/bash</string><string>$(xe "$APP")/process.sh</string></array>
 <key>WatchPaths</key><array><string>$(xe "$WATCH_DIR")</string></array>
 <key>RunAtLoad</key><true/>
 <key>StartInterval</key><integer>60</integer>
 <key>ThrottleInterval</key><integer>10</integer>
 <key>EnvironmentVariables</key><dict><key>PATH</key><string>$(xe "$(dirname "$CLAUDE_BIN")"):/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string></dict>
 <key>StandardOutPath</key><string>$(xe "$APP")/launchd.out</string>
 <key>StandardErrorPath</key><string>$(xe "$APP")/launchd.err</string>
</dict></plist>
P
launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
if [ "${KEEP_OFF:-}" = 1 ]; then echo "The agent was OFF and stays OFF."; else # KEEP_OFF=1: an update of an agent that is turned off
  launchctl enable "gui/$(id -u)/$LABEL" 2>/dev/null || true # a previous "off" disabled the label
  launchctl bootstrap "gui/$(id -u)" "$PLIST"
fi

if has_backend ntfy; then
  echo
  echo "ntfy: install the ntfy app on your phone (iOS App Store / Google Play), tap +, subscribe to topic:"
  echo "    ${NTFY_TOPIC}"
  [ -z "${NTFY_SERVER:-}" ] || echo "    (use another server: ${NTFY_SERVER})"
  echo "  The topic name is the only secret: do not share it. Test notification follows."
fi
if has_backend macos; then echo "macos: if no banner appears, open System Settings > Notifications > Script Editor and allow notifications (and check Focus mode)."; fi
echo
echo "Installed. Sending test notification via: $NOTIFY$(has_backend imessage && echo " (approve the Automation prompt for Messages if asked)")..."
bash "$APP/notify.sh" "Study agent installed. Watching $WATCH_DIR" || echo "WARNING: at least one notification backend failed, see above and $APP/agent.log"
echo "Installed version: $VERSION (guide: ${GUIDE_SRC:-none})"
echo "Log: $APP/agent.log"
echo "Test a backend later: NOTIFY=ntfy bash $APP/notify.sh \"test\"   (or any of imessage,macos,ntfy,telegram,pushover)"
