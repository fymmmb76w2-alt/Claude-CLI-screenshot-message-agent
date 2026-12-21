#!/bin/bash
# usage: ./update.sh [install dir (default ~/.studying-agent)]
# Pulls the latest code and reinstalls with the settings stored in <install dir>/config.env.
set -eu
APP="${1:-$HOME/.studying-agent}"
HERE="$(cd "$(dirname "$0")" && pwd)"
[ -f "$APP/config.env" ] || { echo "no config at $APP/config.env - run install.sh first"; exit 1; }
# notification settings: values from the stored config.env, overridable by environment variables given to this call
NOTIFY_VARS="NOTIFY NTFY_SERVER NTFY_TOPIC NTFY_PRIORITY NTFY_TOKEN TELEGRAM_BOT_TOKEN TELEGRAM_CHAT_ID PUSHOVER_TOKEN PUSHOVER_USER MACOS_SOUND NOTIFY_DELAY SEND_DELAY AUTO_UPDATE AUTO_UPDATE_HOURS"
_env=$(for _v in $NOTIFY_VARS; do if [ -n "${!_v+x}" ]; then printf '%s=%q\n' "$_v" "${!_v}"; fi; done)
# shellcheck disable=SC1090
source "$APP/config.env"
eval "$_env"
for _v in $NOTIFY_VARS; do if [ -n "${!_v+x}" ]; then export "$_v"; fi; done
echo "Installed before: $(cat "$APP/VERSION" 2>/dev/null || echo unknown)"
if [ ! -d "$HERE/.git" ]; then
  echo "This folder is not a git clone (downloaded release): reinstalling the code in it with the stored settings."
else
# show exactly what would change and ask before anything is pulled or executed (install.sh from the new code runs as you)
git -C "$HERE" fetch --quiet || { echo "git fetch failed"; exit 1; }
if git -C "$HERE" rev-parse --verify --quiet '@{u}' >/dev/null; then
  CHANGES="$(git -C "$HERE" diff --stat 'HEAD..@{u}')"
  if [ -z "$CHANGES" ]; then echo "Already up to date (no changed files)."; else
    echo "Changes that would be applied:"; echo "$CHANGES"
    if [ "${UPDATE_YES:-}" != 1 ]; then
      [ -t 0 ] || { echo "Not a terminal: review the changes, then run with UPDATE_YES=1"; exit 1; }
      printf 'Apply and reinstall? [y/N] '; read -r _a; case "$_a" in y|Y|yes) ;; *) echo "Aborted."; exit 0;; esac
    fi
    git -C "$HERE" merge --ff-only --quiet '@{u}' || { echo "fast-forward failed: fix the repository state (git status) and rerun"; exit 1; }
  fi
else
  echo "No upstream branch configured; reinstalling the code that is checked out."
fi
fi
# a guide that was renamed in the repository: look it up by its course code (<CODE>_<Subject>_Agent_Guide.md)
if [ -n "${GUIDE_SRC:-}" ] && [ ! -f "$GUIDE_SRC" ]; then
  _code="$(basename "$GUIDE_SRC")"; _code="${_code%%_*}"
  for _g in "$HERE"/guides/"$_code"_*_Agent_Guide.md; do [ -f "$_g" ] && { echo "Guide renamed: using $_g"; GUIDE_SRC="$_g"; break; }; done
fi
cd "$HERE"
if [ -n "${GUIDE_SRC:-}" ]; then
  ./install.sh "${PHONE:-}" "$WATCH_DIR" "$APP" "$GUIDE_SRC"
else
  ./install.sh "${PHONE:-}" "$WATCH_DIR" "$APP"
fi
