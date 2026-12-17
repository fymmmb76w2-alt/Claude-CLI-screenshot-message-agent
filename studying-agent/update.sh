#!/bin/bash
# usage: ./update.sh [install dir (default ~/.studying-agent)]
# Pulls the latest code and reinstalls with the settings stored in <install dir>/config.env.
set -eu
APP="${1:-$HOME/.studying-agent}"
HERE="$(cd "$(dirname "$0")" && pwd)"
[ -f "$APP/config.env" ] || { echo "no config at $APP/config.env - run install.sh first"; exit 1; }
# shellcheck disable=SC1090
source "$APP/config.env"
echo "Installed before: $(cat "$APP/VERSION" 2>/dev/null || echo unknown)"
git -C "$HERE" pull --ff-only || { echo "git pull failed: fix the repository state (git status) and rerun"; exit 1; }
cd "$HERE"
if [ -n "${GUIDE_SRC:-}" ]; then
  ./install.sh "$PHONE" "$WATCH_DIR" "$APP" "$GUIDE_SRC"
else
  ./install.sh "$PHONE" "$WATCH_DIR" "$APP"
fi
