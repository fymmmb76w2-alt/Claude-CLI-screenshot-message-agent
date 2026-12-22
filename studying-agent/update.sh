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
is_clone() { # this folder belongs to a git clone of the project (.git is one level up); a downloaded release does not
  { [ -e "$HERE/.git" ] || [ -e "$HERE/../.git" ]; } && git -C "$HERE" ls-files --error-unmatch update.sh >/dev/null 2>&1
}
echo "Installed before: $(cat "$APP/VERSION" 2>/dev/null || echo unknown)"
if ! is_clone; then
  echo "This folder is not a git clone (downloaded release): reinstalling the code in it with the stored settings."
else
# show exactly what would change and ask before anything is pulled or executed (install.sh from the new code runs as you)
git -C "$HERE" fetch --quiet || { echo "git fetch failed"; exit 1; }
if git -C "$HERE" rev-parse --verify --quiet '@{u}' >/dev/null; then
  CHANGES="$(git -C "$HERE" diff --stat 'HEAD...@{u}')"
  if [ -z "$CHANGES" ]; then
    echo "Already up to date (no changed files)."
    # the panel's Update button: nothing to pull and this very version is installed, so there is nothing to reinstall
    if [ "${UPDATE_SKIP_SAME:-}" = 1 ] && [ "$(git -C "$HERE" describe --tags --always --match 'agent-v*' 2>/dev/null | sed 's/^agent-v//')" = "$(cat "$APP/VERSION" 2>/dev/null)" ]; then exit 0; fi
  else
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
renamed_guide() { # renamed_guide <guides dir> <file name>: the current name of a guide (guides/RENAMES maps old names to new ones)
  local d="$1" b="$2" o n
  if [ -f "$d/$b" ]; then printf '%s' "$b"; return; fi
  while read -r o n; do case "$o" in ""|"#"*) continue;; esac; if [ "$o" = "$b" ] && [ -f "$d/$n" ]; then printf '%s' "$n"; return; fi; done < "$d/RENAMES" 2>/dev/null
  printf '%s' "$b"
}
# a guide that was renamed in the repository (see guides/RENAMES)
if [ -n "${GUIDE_SRC:-}" ] && [ ! -f "$GUIDE_SRC" ]; then
  _n="$(renamed_guide "$HERE/guides" "$(basename "$GUIDE_SRC")")"
  if [ -f "$HERE/guides/$_n" ]; then echo "Guide renamed: using $HERE/guides/$_n"; GUIDE_SRC="$HERE/guides/$_n"; fi
fi
# the guide came from another copy of the project (an older download): use the one that belongs to this version
if [ -n "${GUIDE_SRC:-}" ] && [ "$(dirname "$GUIDE_SRC")" != "$HERE/guides" ] && [ -f "$(dirname "$GUIDE_SRC")/../install.sh" ]; then
  _n="$(renamed_guide "$HERE/guides" "$(basename "$GUIDE_SRC")")"
  if [ -f "$HERE/guides/$_n" ]; then GUIDE_SRC="$HERE/guides/$_n"; fi
fi
cd "$HERE"
if [ -n "${GUIDE_SRC:-}" ]; then
  ./install.sh "${PHONE:-}" "$WATCH_DIR" "$APP" "$GUIDE_SRC"
else
  ./install.sh "${PHONE:-}" "$WATCH_DIR" "$APP"
fi
