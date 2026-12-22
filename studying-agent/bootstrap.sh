#!/bin/bash
# One command from nothing to the setup screen: downloads the study agent and opens its setup, which takes care of everything else
# (Claude Code, sign-in, permissions). Needs no git and no sudo. Run it again at any time: settings are kept.
# usage: curl -fsSL https://raw.githubusercontent.com/fymmmb76w2-alt/Claude-CLI-screenshot-message-agent/main/studying-agent/bootstrap.sh -o /tmp/study-agent.sh && bash /tmp/study-agent.sh
# Environment: STUDY_AGENT_HOME = install folder (default ~/.studying-agent). Works with bash 3.2.

REPO="fymmmb76w2-alt/Claude-CLI-screenshot-message-agent"
BRANCH="main"
FIRST_RELEASE=0.5.1   # the first release with a complete download (the zips up to 0.5.0 were empty); until it is published the branch is used
APP="${STUDY_AGENT_HOME:-$HOME/.studying-agent}"
WEB="${BOOTSTRAP_WEB:-https://github.com}"; CODE="${BOOTSTRAP_CODE:-https://codeload.github.com}" # test hooks

die() { printf '\nThe study agent could not be started: %s\n' "$*" >&2; exit 1; }
older() { # older A B: A < B (X.Y.Z)
  local IFS=. i; local -a a=($1) b=($2)
  for i in 0 1 2; do [ "${a[$i]:-0}" -lt "${b[$i]:-0}" ] && return 0; [ "${a[$i]:-0}" -gt "${b[$i]:-0}" ] && return 1; done
  return 1
}
get() { curl -fsSL --retry 2 --max-time 180 -o "$2" "$1" 2>/dev/null; }

main() { # everything runs from here, so a partly downloaded script does nothing
  local tag v src f
  [ "$(uname -s)" = Darwin ] || die "it works only on macOS."
  [ "$(id -u)" != 0 ] || die "run the command without sudo."
  printf 'Starting the study agent setup...\n'
  umask 077
  mkdir -p "$APP" || die "the folder $APP cannot be created."
  WORK="$(mktemp -d "$APP/.setup.XXXXXX")" || die "the folder $APP is not writable."
  trap 'rm -rf "$WORK"' EXIT

  tag="$(curl -fsSL --max-time 20 -o /dev/null -w '%{url_effective}' "$WEB/$REPO/releases/latest" 2>/dev/null)"; tag="${tag##*/}"; v="${tag#agent-v}"
  case "$v" in ""|*[!0-9.]*) v=0.0.0;; esac
  if older "$v" "$FIRST_RELEASE"; then
    get "$CODE/$REPO/tar.gz/refs/heads/$BRANCH" "$WORK/a.tgz" || die "the download failed. Check the internet connection and run the command again."
    mkdir "$WORK/x" && tar -xzf "$WORK/a.tgz" -C "$WORK/x" 2>/dev/null || die "the download is damaged. Run the command again."
    v="$v-dev"
  else
    get "$WEB/$REPO/releases/download/$tag/Study-Agent.zip" "$WORK/a.zip" && get "$WEB/$REPO/releases/download/$tag/Study-Agent.zip.sha256" "$WORK/a.sha" \
      || die "the download failed. Check the internet connection and run the command again."
    [ "$(awk '{print $1; exit}' "$WORK/a.sha")" = "$(shasum -a 256 "$WORK/a.zip" | awk '{print $1}')" ] || die "the download is damaged (wrong checksum). Run the command again."
    mkdir "$WORK/x" && unzip -q "$WORK/a.zip" -d "$WORK/x" 2>/dev/null || die "the download is damaged. Run the command again."
  fi
  src=""; for f in "$WORK"/x/*/setup.sh "$WORK"/x/*/studying-agent/setup.sh; do [ -f "$f" ] && src="$(dirname "$f")"; done
  [ -n "$src" ] && [ -f "$src/lib.sh" ] && [ -f "$src/install.sh" ] || die "the download is incomplete. Run the command again."
  for f in "$src"/*.sh; do bash -n "$f" 2>/dev/null || die "the download is damaged (${f##*/}). Run the command again."; done
  printf '%s' "$v" > "$src/RELEASE_VERSION"

  rm -rf "$APP/app.old"; [ ! -e "$APP/app" ] || mv "$APP/app" "$APP/app.old" || die "the folder $APP/app cannot be replaced."
  mv "$src" "$APP/app" || { mv "$APP/app.old" "$APP/app" 2>/dev/null; die "the folder $APP/app cannot be written."; }
  rm -rf "$APP/app.old" "$WORK"; trap - EXIT
  [ "${BOOTSTRAP_ONLY:-}" != 1 ] || { echo "Downloaded $v to $APP/app"; exit 0; } # for tests: do not open the setup
  if [ ! -t 0 ] && : </dev/tty 2>/dev/null; then exec </dev/tty; fi
  exec "$APP/app/setup.sh" "$APP"
}
main "$@"
