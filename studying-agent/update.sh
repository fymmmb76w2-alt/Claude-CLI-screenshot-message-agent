#!/bin/bash
# usage: ./update.sh [install dir (default ~/.studying-agent)]
# Pulls the latest code and reinstalls with the settings stored in <install dir>/config.env.
set -eu
APP="${1:-$HOME/.studying-agent}"
HERE="$(cd "$(dirname "$0")" && pwd)"
[ -f "$APP/config.env" ] || { echo "no config at $APP/config.env - run install.sh first"; exit 1; }
# notification settings: values from the stored config.env, overridable by environment variables given to this call
NOTIFY_VARS="NOTIFY NTFY_SERVER NTFY_TOPIC NTFY_PRIORITY NTFY_TOKEN TELEGRAM_BOT_TOKEN TELEGRAM_CHAT_ID PUSHOVER_TOKEN PUSHOVER_USER MACOS_SOUND NOTIFY_DELAY SEND_DELAY"
_env=$(for _v in $NOTIFY_VARS; do if [ -n "${!_v+x}" ]; then printf '%s=%q\n' "$_v" "${!_v}"; fi; done)
# shellcheck disable=SC1090
source "$APP/config.env"
eval "$_env"
for _v in $NOTIFY_VARS; do if [ -n "${!_v+x}" ]; then export "$_v"; fi; done
echo "Installed before: $(cat "$APP/VERSION" 2>/dev/null || echo unknown)"
git -C "$HERE" pull --ff-only || { echo "git pull failed: fix the repository state (git status) and rerun"; exit 1; }
cd "$HERE"
if [ -n "${GUIDE_SRC:-}" ]; then
  ./install.sh "${PHONE:-}" "$WATCH_DIR" "$APP" "$GUIDE_SRC"
else
  ./install.sh "${PHONE:-}" "$WATCH_DIR" "$APP"
fi
