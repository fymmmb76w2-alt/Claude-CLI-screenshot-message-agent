#!/bin/bash
# usage: ./install.sh +420XXXXXXXXX [/path/to/watch/folder] [/install/dir (default ~/.studying-agent)] [/path/to/guide.md]
# notifications (environment variables, all optional; default NOTIFY=imessage, which needs the phone argument):
#   NOTIFY=imessage,macos,ntfy   (comma separated; "none" = clipboard only)
#   NTFY_TOPIC (generated if unset) NTFY_SERVER NTFY_PRIORITY NTFY_TOKEN
#   MACOS_SOUND   NOTIFY_DELAY SEND_DELAY   CLIPBOARD=1|0
#   RUNNER_KIND=app|bash   what launchd starts: a small helper app that macOS can ask permissions for (default), or /bin/bash (needs Full Disk Access)
#   CHECK=full|quiet|no    check of all permissions by the background job; CHECK_SHOW=0: do not wait for it here (setup.sh and gui.sh show it)
# example: NOTIFY=ntfy,macos ./install.sh "" "/folder" "/dir" guide.md
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1091
. "$HERE/lib.sh"
umask 077 # config, logs and plist are owner-only
# no arguments in a terminal: start the interactive menu
if [ "$#" -eq 0 ] && [ -t 0 ]; then exec "$(cd "$(dirname "$0")" && pwd)/setup.sh"; fi
[ "$(uname)" = Darwin ] || { echo "macOS required"; exit 1; }
PHONE="${1:-}"; WATCH_DIR="${2:-}"; APP="${3:-$HOME/.studying-agent}"; GUIDE_SRC="${4:-}"
NOTIFY="${NOTIFY:-imessage}"; NOTIFY="${NOTIFY//[[:space:]]/}"
case ",$NOTIFY," in *,telegram,*|*,pushover,*) # removed in 0.5.0; an old configuration goes on with the remaining methods
  NOTIFY="$(printf '%s' ",$NOTIFY," | sed 's/,telegram,/,/; s/,pushover,/,/; s/,telegram,/,/; s/^,*//; s/,*$//')"; NOTIFY="${NOTIFY:-macos}"
  echo "Telegram and Pushover are no longer supported. Delivery is now: $NOTIFY";;
esac
has_backend() { case ",$NOTIFY," in *",$1,"*) return 0;; esac; return 1; }
_n=0
for _b in $(printf '%s' "$NOTIFY" | tr ',' ' '); do
  case "$_b" in imessage|macos|ntfy|none) _n=$((_n+1));; *) echo "unknown NOTIFY backend '$_b' (use imessage,macos,ntfy or none)"; exit 1;; esac
done
[ "$_n" -gt 0 ] || { echo "NOTIFY is empty"; exit 1; }
if has_backend imessage && [ -z "$PHONE" ]; then read -r -p "iMessage recipient (e.g. +420123456789): " PHONE; fi
[ -n "$WATCH_DIR" ] || read -r -p "Folder to watch (full path): " WATCH_DIR
PHONE="${PHONE//[[:space:]]/}"
if [ "$(printf '%s' "$WATCH_DIR$APP$PHONE" | LC_ALL=C tr -d '\000-\037\177')" != "$WATCH_DIR$APP$PHONE" ] || case "$WATCH_DIR$APP$PHONE" in *$'\n'*) true;; *) false;; esac; then echo "control characters (newline, escape, ...) are not allowed in the folder, install dir or phone number"; exit 1; fi
AUTO_UPDATE="${AUTO_UPDATE:-1}" # automatic updates are on unless switched off
if has_backend ntfy && [ -z "${NTFY_TOPIC:-}" ]; then
  NTFY_TOPIC="studying-$( (openssl rand -hex 16 2>/dev/null || od -An -N16 -tx1 /dev/urandom | tr -d ' \n') | tr -d '\n')"
  NTFY_TOPIC_GENERATED=1
fi
case "${NTFY_SERVER:-https://}" in https://*) ;; *) [ "${NTFY_ALLOW_HTTP:-}" = 1 ] || { echo "NTFY_SERVER must start with https:// (answers and tokens would travel unencrypted); set NTFY_ALLOW_HTTP=1 to override"; exit 1; };; esac
LABEL="com.studying-agent.$(printf '%s' "$APP" | shasum | cut -c1-8)"
CLAUDE_BIN="$(command -v claude || true)" # lib.sh adds the usual places to PATH
[ -x "$CLAUDE_BIN" ] || { echo "Claude Code is not installed. Run ./setup.sh: it installs it and signs in."; exit 1; }
claude_ready || { echo "Claude Code is not signed in. Run ./setup.sh, or: claude auth login"; exit 1; }
mkdir -p "$APP" "$WATCH_DIR"
chmod 700 "$APP"
# copy to a temporary name and rename: a running copy of a script (launchd job, autoupdate) keeps reading its old file
for _f in process.sh notify.sh send_imessage.applescript notify_macos.applescript uninstall.sh control.sh check.sh autoupdate.sh folders.sh split_pdf.js office_text.pl base_rules.md; do
  cp "$HERE/$_f" "$APP/.new.$_f" && mv -f "$APP/.new.$_f" "$APP/$_f" || { echo "could not copy $_f"; exit 1; }
done
chmod +x "$APP/process.sh" "$APP/notify.sh" "$APP/uninstall.sh" "$APP/control.sh" "$APP/autoupdate.sh"
if [ -n "$GUIDE_SRC" ]; then
  [ -f "$GUIDE_SRC" ] || { echo "guide file not found: $GUIDE_SRC (path is relative to the current folder)"; exit 1; }
  GUIDE_SRC="$(cd "$(dirname "$GUIDE_SRC")" && pwd)/$(basename "$GUIDE_SRC")"
  cp "$GUIDE_SRC" "$APP/guide.md"; chmod 600 "$APP/guide.md"
fi
VERSION="$(local_version)"
printf '%s' "$VERSION" > "$APP/VERSION"
# every value is written with %q: config.env is sourced by bash, so a folder named x$(cmd) must stay inert text
# settings that were added to config.env by hand survive a reinstall (their lines are copied as they are)
KEEP=""
if [ -f "$APP/config.env" ]; then
  [ -n "${CLIPBOARD:-}" ] || CLIPBOARD="$(LC_ALL=C sed -n 's/^CLIPBOARD=\([01]\)$/\1/p' "$APP/config.env" | tail -n 1)"
  [ -n "${RUNNER_KIND:-}" ] || RUNNER_KIND="$(LC_ALL=C sed -n 's/^RUNNER_KIND=\([a-z]*\)$/\1/p' "$APP/config.env" | tail -n 1)"
  for _v in NTFY_SERVER NTFY_PRIORITY NTFY_TOKEN MACOS_SOUND NOTIFY_DELAY SEND_DELAY AUTO_UPDATE_HOURS \
            MODEL DONE_DIR MAX_ANSWER_LINES MAX_ANSWER_BYTES MAX_FILE_BYTES MAX_FILES_PER_RUN CLAUDE_TIMEOUT \
            FOLDER_GUIDES FOLDER_WAIT GUIDE_MAX_PARTS GUIDE_MODEL GUIDE_TIMEOUT GUIDE_MAX_FILE_BYTES; do
    case "$_v" in NTFY_*|MACOS_SOUND|*_DELAY|AUTO_*) [ -z "${!_v+x}" ] || continue;; esac # given to this call: written below
    _l="$(LC_ALL=C grep -a "^$_v=" "$APP/config.env" | tail -n 1 || true)"
    [ -z "$_l" ] || KEEP="$KEEP$_l"$'\n'
  done
fi
[ "${RUNNER_KIND:-}" = bash ] || RUNNER_KIND=app

# ---------- what launchd starts ----------
# macOS gives file permissions to the program that launchd starts. For a script that is /bin/bash itself, which macOS never asks about:
# access fails silently unless all of bash gets Full Disk Access. So launchd starts a small helper app (an AppleScript applet, built here
# by Apple's osacompile) that runs process.sh; macOS shows its normal "would like to access" questions for the helper alone.
# It is built once and then left alone: a rebuilt app has a new signature and would lose the permissions.
HELPER="$APP/Study Agent Helper.app"; HELPER_ID="com.studying-agent.helper.${LABEL##*.}"; NEW_HELPER=0
helper_exe() { local f; for f in "$HELPER"/Contents/MacOS/*; do [ -x "$f" ] && { printf '%s' "$f"; return 0; }; done; return 1; }
build_helper() {
  local tmp="$APP/.helper.app" p k
  rm -rf "$tmp"
  # it finds process.sh next to itself, so no path is written into the code; errors never open a dialog
  osacompile -o "$tmp" -e 'on run' -e 'set here to POSIX path of (path to me)' -e 'try' -e 'with timeout of 86400 seconds' \
    -e 'do shell script "cd " & quoted form of (here & "/..") & " && /bin/bash ./process.sh >>launchd.out 2>>launchd.err; true"' \
    -e 'end timeout' -e 'end try' -e 'end run' || return 1
  p="$tmp/Contents/Info.plist"
  plutil -replace CFBundleIdentifier -string "$HELPER_ID" "$p" && plutil -replace CFBundleName -string "Study Agent Helper" "$p" \
    && plutil -replace LSBackgroundOnly -bool true "$p" || return 1 # no Dock icon, never takes the focus
  for k in NSDesktopFolderUsageDescription NSDocumentsFolderUsageDescription NSDownloadsFolderUsageDescription NSFileProviderDomainUsageDescription NSRemovableVolumesUsageDescription NSNetworkVolumesUsageDescription; do
    plutil -replace "$k" -string "The study agent reads new files in the folder you chose and moves finished files to Downloads." "$p" || return 1
  done
  plutil -replace NSAppleEventsUsageDescription -string "The study agent sends you the answers through Messages." "$p" || return 1
  chmod 444 "$tmp/Contents/Resources/Scripts/main.scpt" 2>/dev/null
  codesign --force --sign - "$tmp" 2>/dev/null && codesign --verify "$tmp" 2>/dev/null || return 1
  rm -rf "$HELPER"; mv "$tmp" "$HELPER"; printf '%s' "$HELPER_ID" > "$APP/helper.id"; NEW_HELPER=1
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$HELPER" >/dev/null 2>&1 || true # lets tccutil find it
}
if [ "$RUNNER_KIND" = app ]; then
  if [ "$(cat "$APP/helper.id" 2>/dev/null)" != "$HELPER_ID" ] || ! helper_exe >/dev/null; then
    build_helper || { rm -rf "$APP/.helper.app"; echo "The helper app could not be built; using /bin/bash, which needs Full Disk Access."; RUNNER_KIND=bash; }
  fi
fi
if [ "$RUNNER_KIND" = app ]; then PROGRAM="$(helper_exe)"; else PROGRAM=/bin/bash; fi

install -m 600 /dev/null "$APP/config.env"
{
  printf 'WATCH_DIR=%q\n' "$WATCH_DIR"
  printf 'PHONE=%q\n' "$PHONE"
  printf 'CLAUDE_BIN=%q\n' "$CLAUDE_BIN"
  printf 'SEND_SCRIPT=%q\n' "$APP/send_imessage.applescript"
  printf 'LABEL=%q\n' "$LABEL"
  printf 'NOTIFY=%q\n' "$NOTIFY"
  printf 'CLIPBOARD=%q\n' "${CLIPBOARD:-1}"
  printf 'RUNNER_KIND=%q\n' "$RUNNER_KIND"
  printf 'AGENT_PATH=%q\n' "$(dirname "$CLAUDE_BIN"):/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
  printf 'UPDATE_REPO=%q\n' "$REPO"
  if [ -n "$GUIDE_SRC" ]; then printf 'GUIDE_FILE=%q\n' "$APP/guide.md"; printf 'GUIDE_SRC=%q\n' "$GUIDE_SRC"; fi
} > "$APP/config.env"
# optional notification settings (written with %q so tokens are quoted safely); config.env is chmod 600
for _v in NTFY_SERVER NTFY_TOPIC NTFY_PRIORITY NTFY_TOKEN MACOS_SOUND NOTIFY_DELAY SEND_DELAY AUTO_UPDATE AUTO_UPDATE_HOURS; do
  if [ -n "${!_v:-}" ]; then printf '%s=%q\n' "$_v" "${!_v}" >> "$APP/config.env"; fi
done
printf '%s' "$KEEP" >> "$APP/config.env"
chmod 600 "$APP/config.env"

xe() { printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; } # XML-escape values placed in the plist
PROGRAM_XML="<string>$(xe "$PROGRAM")</string>"; [ "$RUNNER_KIND" = app ] || PROGRAM_XML="$PROGRAM_XML<string>$(xe "$APP")/process.sh</string>"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
cat > "$PLIST" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
 <key>Label</key><string>$LABEL</string>
 <key>ProgramArguments</key><array>$PROGRAM_XML</array>
 <key>WatchPaths</key><array><string>$(xe "$WATCH_DIR")</string></array>
$([ "$RUNNER_KIND" = app ] && printf ' <key>AssociatedBundleIdentifiers</key><array><string>%s</string></array>' "$HELPER_ID")
 <key>RunAtLoad</key><true/>
 <key>StartInterval</key><integer>60</integer>
 <key>ThrottleInterval</key><integer>10</integer>
 <key>EnvironmentVariables</key><dict><key>PATH</key><string>$(xe "$(dirname "$CLAUDE_BIN")"):/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string></dict>
 <key>StandardOutPath</key><string>$(xe "$APP")/launchd.out</string>
 <key>StandardErrorPath</key><string>$(xe "$APP")/launchd.err</string>
</dict></plist>
P
launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
for ((_i = 0; _i < 20; _i++)); do launchctl print "gui/$(id -u)/$LABEL" >/dev/null 2>&1 || break; sleep 0.5; done # the old job ends in the background
if [ "${KEEP_OFF:-}" = 1 ]; then echo "The agent was OFF and stays OFF."; else # KEEP_OFF=1: an update of an agent that is turned off
  launchctl enable "gui/$(id -u)/$LABEL" 2>/dev/null || true # a previous "off" disabled the label
  rm -f "$APP/check.result" "$APP/check.request"
  CHECK="${CHECK:-full}"; [ "$NEW_HELPER" = 0 ] || [ "$CHECK" = no ] || CHECK=full # a new helper has no permissions yet
  [ "$CHECK" = no ] || printf '%s' "$CHECK" > "$APP/check.request"
  launchctl bootstrap "gui/$(id -u)" "$PLIST" || { sleep 2; launchctl bootstrap "gui/$(id -u)" "$PLIST"; }
  start_job
fi

if has_backend ntfy && [ "${CHECK_SHOW:-1}" = 1 ]; then
  echo "ntfy: install the ntfy app on your phone, tap +, subscribe to topic: $NTFY_TOPIC${NTFY_SERVER:+ (server $NTFY_SERVER)}. The topic name is the only secret."
fi
echo "Installed version $VERSION in $APP (guide: $([ -n "$GUIDE_SRC" ] && basename "$GUIDE_SRC" || echo none))"
if [ "${KEEP_OFF:-}" != 1 ] && [ "${CHECK_SHOW:-1}" = 1 ] && [ "$CHECK" != no ]; then
  echo "Checking permissions: choose Allow in every window macOS shows..."
  for ((_i = 0; _i < ${CHECK_WAIT:-180}; _i++)); do
    [ "$(check_value done)" = 1 ] && break
    if [ $((_i % 5)) = 4 ] && check_waiting; then start_job; fi
    sleep 1
  done
  [ "$(check_value done)" = 1 ] || echo "WARNING: the check did not finish. Run ./setup.sh --check"
  sed '/^done=/d; s/^/  /' "$APP/check.result" 2>/dev/null
  if grep -Eq '=(denied|missing|fail)$' "$APP/check.result" 2>/dev/null; then echo "WARNING: something above does not work yet. Run ./setup.sh --check to fix it."; fi
fi
