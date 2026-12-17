#!/bin/bash
# usage: ./install.sh +420XXXXXXXXX [/path/to/watch/folder] [/install/dir (default ~/.studying-agent)] [/path/to/guide.md]
set -eu
[ "$(uname)" = Darwin ] || { echo "macOS required"; exit 1; }
PHONE="${1:-}"; WATCH_DIR="${2:-}"; APP="${3:-$HOME/.studying-agent}"; GUIDE_SRC="${4:-}"
[ -n "$PHONE" ] || read -r -p "iMessage recipient (e.g. +420123456789): " PHONE
[ -n "$WATCH_DIR" ] || read -r -p "Folder to watch (full path): " WATCH_DIR
PHONE="${PHONE//[[:space:]]/}"
HERE="$(cd "$(dirname "$0")" && pwd)"
LABEL="com.studying-agent.$(printf '%s' "$APP" | shasum | cut -c1-8)"
CLAUDE_BIN="$(command -v claude || true)"
[ -x "$CLAUDE_BIN" ] || { echo "claude CLI not found in PATH (install Claude Code and log in)"; exit 1; }

echo "Checking Claude CLI..."
"$CLAUDE_BIN" -p "Reply with the single word: ok" >/dev/null 2>&1 || { echo "claude CLI is installed but not logged in. Run 'claude' once and log in."; exit 1; }
mkdir -p "$APP" "$WATCH_DIR"
cp "$HERE/process.sh" "$HERE/send_imessage.applescript" "$HERE/uninstall.sh" "$APP/"
chmod +x "$APP/process.sh" "$APP/uninstall.sh"
GUIDE_LINE=""
if [ -n "$GUIDE_SRC" ]; then
  [ -f "$GUIDE_SRC" ] || { echo "guide file not found: $GUIDE_SRC (path is relative to the current folder)"; exit 1; }
  GUIDE_SRC="$(cd "$(dirname "$GUIDE_SRC")" && pwd)/$(basename "$GUIDE_SRC")"
  cp "$GUIDE_SRC" "$APP/guide.md"
  GUIDE_LINE="GUIDE_FILE=\"$APP/guide.md\"
GUIDE_SRC=\"$GUIDE_SRC\""
fi
VERSION="$(git -C "$HERE" rev-parse --short HEAD 2>/dev/null || echo unknown)"
printf '%s' "$VERSION" > "$APP/VERSION"
cat > "$APP/config.env" <<CONF
WATCH_DIR="$WATCH_DIR"
PHONE="$PHONE"
CLAUDE_BIN="$CLAUDE_BIN"
SEND_SCRIPT="$APP/send_imessage.applescript"
LABEL="$LABEL"
$GUIDE_LINE
CONF
chmod 600 "$APP/config.env"

PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
cat > "$PLIST" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
 <key>Label</key><string>$LABEL</string>
 <key>ProgramArguments</key><array><string>/bin/bash</string><string>$APP/process.sh</string></array>
 <key>WatchPaths</key><array><string>$WATCH_DIR</string></array>
 <key>RunAtLoad</key><true/>
 <key>StartInterval</key><integer>60</integer>
 <key>ThrottleInterval</key><integer>10</integer>
 <key>EnvironmentVariables</key><dict><key>PATH</key><string>$(dirname "$CLAUDE_BIN"):/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string></dict>
 <key>StandardOutPath</key><string>$APP/launchd.out</string>
 <key>StandardErrorPath</key><string>$APP/launchd.err</string>
</dict></plist>
P
launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"

echo "Installed. Sending test message (approve the Automation prompt for Messages)..."
osascript "$APP/send_imessage.applescript" "Study agent installed. Watching $WATCH_DIR" "$PHONE"
echo "Installed version: $VERSION (guide: ${GUIDE_SRC:-none})"
echo "Log: $APP/agent.log"
