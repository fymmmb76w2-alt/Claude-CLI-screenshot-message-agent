#!/bin/bash
# Updates the installed agent scripts from the latest GitHub release (opt-in: AUTO_UPDATE=1 in config.env).
# process.sh calls it at the end of a run; it acts at most once per AUTO_UPDATE_HOURS (default 24).
# Manual: autoupdate.sh --check   (only report)   |   autoupdate.sh --force   (ignore the schedule and the setting)
# Safety: HTTPS from the release page only, SHA-256 of Study-Agent.zip must match the published .sha256, the zip must carry the
# announced version, no automatic jump to a new MAJOR version, scripts are replaced atomically, the previous ones are kept in previous/.
set -u
umask 077
APP_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1090
source "${STUDY_AGENT_CONF:-$APP_DIR/config.env}" 2>/dev/null || exit 0
LOG="$APP_DIR/agent.log"
REPO="${UPDATE_REPO:-fymmmb76w2-alt/Claude-CLI-screenshot-message-agent}"
case "$REPO" in */QUIZ.ME) REPO="fymmmb76w2-alt/Claude-CLI-screenshot-message-agent";; esac # the project moved; older installations have the former address in config.env
REPO="${AU_REPO:-$REPO}"
STAMP="$APP_DIR/autoupdate.stamp"
RUNTIME_FILES="process.sh notify.sh send_imessage.applescript notify_macos.applescript control.sh check.sh uninstall.sh autoupdate.sh folders.sh split_pdf.js office_text.pl base_rules.md"
FORCE=0; CHECK=0
for a in "$@"; do case "$a" in --force) FORCE=1;; --check) CHECK=1;; esac; done
log() { printf '%s autoupdate: %s\n' "$(date '+%F %T')" "$(printf '%s' "$*" | LC_ALL=C tr -d '\000-\037\177')" >> "$LOG"; [ -t 1 ] && printf '%s\n' "$*"; }

[ "$FORCE" = 1 ] || [ "$CHECK" = 1 ] || [ "${AUTO_UPDATE:-0}" = 1 ] || exit 0
if [ "$FORCE" = 0 ] && [ "$CHECK" = 0 ] && [ -f "$STAMP" ] && [ -z "$(find "$STAMP" -mmin +$(( ${AUTO_UPDATE_HOURS:-24} * 60 )) 2>/dev/null)" ]; then exit 0; fi
[ "$CHECK" = 1 ] || touch "$STAMP"

renamed_guide() { # renamed_guide <guides dir> <file name>: the current name of a guide (guides/RENAMES maps old names to new ones)
  local d="$1" b="$2" o n
  if [ -f "$d/$b" ]; then printf '%s' "$b"; return; fi
  while read -r o n; do case "$o" in ""|"#"*) continue;; esac; if [ "$o" = "$b" ] && [ -f "$d/$n" ]; then printf '%s' "$n"; return; fi; done < "$d/RENAMES" 2>/dev/null
  printf '%s' "$b"
}
sha256() { if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | awk '{print $1}'; else sha256sum "$1" | awk '{print $1}'; fi; }
ver_gt() { # ver_gt A B: A newer than B (dotted numbers)
  local IFS=. i; local -a a=($1) b=($2)
  for i in 0 1 2; do [ "${a[$i]:-0}" -gt "${b[$i]:-0}" ] && return 0; [ "${a[$i]:-0}" -lt "${b[$i]:-0}" ] && return 1; done
  return 1
}

if [ -n "${AU_LATEST_TAG:-}" ]; then TAG="$AU_LATEST_TAG"
else TAG="$(curl -fsSL --max-time 20 -o /dev/null -w '%{url_effective}' "https://github.com/$REPO/releases/latest" 2>/dev/null)"; TAG="${TAG##*/}"; fi
case "$TAG" in agent-v[0-9]*.[0-9]*.[0-9]*) ;; *) log "no release found (tag '$(printf %.40s "$TAG")')"; exit 0;; esac
case "${TAG#agent-v}" in *[!0-9.]*) log "bad tag"; exit 0;; esac
LATEST="${TAG#agent-v}"
BASE="$(sed -n 's/^\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\).*/\1/p' "$APP_DIR/VERSION" 2>/dev/null | head -n1)"; [ -n "$BASE" ] || BASE=0.0.0
MISSING=0; if [ "$LATEST" = "$BASE" ]; then for f in $RUNTIME_FILES; do [ -f "$APP_DIR/$f" ] || MISSING=1; done; fi # an update by an older version did not know the new files
[ "$MISSING" = 1 ] || ver_gt "$LATEST" "$BASE" || { log "up to date (installed $BASE, latest $LATEST)"; exit 0; }
if [ "$CHECK" = 1 ]; then log "update available: $BASE -> $LATEST"; exit 0; fi
if [ "${LATEST%%.*}" != "${BASE%%.*}" ] && [ "$BASE" != 0.0.0 ] && [ "$FORCE" = 0 ]; then
  log "new major version $LATEST is available; not applied automatically. Update with the Study Agent app."
  bash "$APP_DIR/notify.sh" "Study agent $LATEST is available (major version). Update it from the Study Agent app." >/dev/null 2>&1
  exit 0
fi

BASE_URL="${AU_BASE:-https://github.com/$REPO/releases/download/$TAG}"
TMP="$(mktemp -d "$APP_DIR/.au.XXXXXX")" || exit 1
trap 'rm -rf "$TMP"' EXIT
curl -fsSL --max-time 180 -o "$TMP/Study-Agent.zip" "$BASE_URL/Study-Agent.zip" && curl -fsSL --max-time 30 -o "$TMP/Study-Agent.zip.sha256" "$BASE_URL/Study-Agent.zip.sha256" || { log "download failed ($TAG)"; exit 1; }
EXPECT="$(awk '{print $1; exit}' "$TMP/Study-Agent.zip.sha256")"
case "$EXPECT" in *[!0-9a-f]*|"") log "bad checksum file"; exit 1;; esac
[ "${#EXPECT}" = 64 ] && [ "$(sha256 "$TMP/Study-Agent.zip")" = "$EXPECT" ] || { log "CHECKSUM MISMATCH for $TAG: not installing"; exit 1; }
unzip -q "$TMP/Study-Agent.zip" -d "$TMP/x" 2>/dev/null || { log "unzip failed"; exit 1; }
SRC="$TMP/x/Study Agent"
[ "$(cat "$SRC/RELEASE_VERSION" 2>/dev/null)" = "$LATEST" ] || { log "zip does not carry version $LATEST: not installing"; exit 1; }
for f in $RUNTIME_FILES; do
  [ -f "$SRC/$f" ] || { log "release is missing $f: not installing"; exit 1; }
  case "$f" in *.sh) bash -n "$SRC/$f" 2>/dev/null || { log "syntax check failed for $f: not installing"; exit 1; };; esac
done
mkdir -p "$APP_DIR/previous"
for f in $RUNTIME_FILES VERSION guide.md; do [ -f "$APP_DIR/$f" ] && cp -p "$APP_DIR/$f" "$APP_DIR/previous/$f"; done
for f in $RUNTIME_FILES; do
  cp "$SRC/$f" "$APP_DIR/.new.$f" && case "$f" in *.sh) chmod 755 "$APP_DIR/.new.$f";; esac && mv -f "$APP_DIR/.new.$f" "$APP_DIR/$f" || { log "could not replace $f"; exit 1; }
done
# the loaded guide: the same guide from the new release (a renamed file is found through guides/RENAMES)
case "${GUIDE_SRC:-}" in "$APP_DIR/my-guides/"*) GUIDE_SRC="";; esac # your own guide is never replaced
if [ -n "${GUIDE_SRC:-}" ] && [ -f "$APP_DIR/guide.md" ]; then
  gb="$(basename "$GUIDE_SRC")"; ng=""
  gn="$(renamed_guide "$SRC/guides" "$gb")"; [ -f "$SRC/guides/$gn" ] && ng="$SRC/guides/$gn"
  if [ -n "$ng" ]; then cp "$ng" "$APP_DIR/.new.guide.md" && mv -f "$APP_DIR/.new.guide.md" "$APP_DIR/guide.md"; else log "guide $gb not in the new release; kept the old one"; fi
fi
# the setup and the control panel (installed by the one-line command): replace that copy too
if [ -d "$APP_DIR/app" ]; then
  rm -rf "$APP_DIR/previous/app"; mv "$APP_DIR/app" "$APP_DIR/previous/app" && { mv "$SRC" "$APP_DIR/app" || mv "$APP_DIR/previous/app" "$APP_DIR/app"; }
fi
printf '%s' "$LATEST" > "$APP_DIR/VERSION"
log "updated $BASE -> $LATEST (previous scripts in $APP_DIR/previous)"
bash "$APP_DIR/notify.sh" "Study agent updated to $LATEST." >/dev/null 2>&1
exit 0
