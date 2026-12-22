# Shared by setup.sh, gui.sh, install.sh and update.sh (sourced; needs HERE = the project folder). Works with bash 3.2.
REPO="${AU_REPO:-fymmmb76w2-alt/Claude-CLI-screenshot-message-agent}"   # where releases come from; install.sh stores it for the automatic updates
OSA="${OSASCRIPT:-osascript}"
OPEN_CMD="${OPEN_CMD:-open}"

safe() { printf '%s' "$1" | LC_ALL=C tr -d '\000-\037\177'; } # strip control characters before printing untrusted text

# ---------- versions ----------
is_clone() { # this folder belongs to a git clone of the project; a downloaded copy does not (and never calls git: on a fresh Mac that opens an installer)
  { [ -e "$HERE/.git" ] || [ -e "$HERE/../.git" ]; } && git -C "$HERE" ls-files --error-unmatch update.sh >/dev/null 2>&1
}
updates_by_git() { # a clone of the project's former repository gets no new code there: such a copy is updated with releases, like a downloaded one
  is_clone || return 1
  case "$(git -C "$HERE" config --get remote.origin.url 2>/dev/null | tr 'A-Z' 'a-z')" in */quiz.me|*/quiz.me.git) return 1;; esac
}
local_version() { # version of the code in this folder
  local v=""
  if is_clone; then v="$(git -C "$HERE" describe --tags --always --match 'agent-v*' 2>/dev/null | sed 's/^agent-v//')"; fi
  [ -n "$v" ] || [ ! -f "$HERE/RELEASE_VERSION" ] || v="$(LC_ALL=C tr -cd '0-9A-Za-z._-' < "$HERE/RELEASE_VERSION" 2>/dev/null)"
  printf '%s' "${v:-unknown}"
}
ver_gt() { # ver_gt A B: A newer than B (only the X.Y.Z part counts)
  local IFS=. i; local -a a=(${1%%-*}) b=(${2%%-*})
  case "${1%%-*}${2%%-*}" in *[!0-9.]*) return 1;; esac # "unknown" or a bare commit id: cannot tell
  for i in 0 1 2; do [ "${a[$i]:-0}" -gt "${b[$i]:-0}" ] && return 0; [ "${a[$i]:-0}" -lt "${b[$i]:-0}" ] && return 1; done
  return 1
}
renamed_guide() { # renamed_guide <guides dir> <file name>: the current name of a guide (guides/RENAMES maps old names to new ones)
  local d="$1" b="$2" o n
  if [ -f "$d/$b" ]; then printf '%s' "$b"; return; fi
  while read -r o n; do case "$o" in ""|"#"*) continue;; esac; if [ "$o" = "$b" ] && [ -f "$d/$n" ]; then printf '%s' "$n"; return; fi; done < "$d/RENAMES" 2>/dev/null
  printf '%s' "$b"
}

# ---------- Claude Code: installed and signed in ----------
export PATH="$HOME/.local/bin:$PATH:/opt/homebrew/bin:/usr/local/bin" # the official installer uses ~/.local/bin, which a fresh Mac does not have in PATH
claude_ready() { command -v claude >/dev/null 2>&1 && claude auth status </dev/null 2>/dev/null | grep -Eq '"loggedIn": *true'; }
open_claude_window() { # installs and signs in in a second Terminal window (a .command file needs no Automation permission); returns 1 if it could not be opened
  local d; d="$(mktemp -d)" || return 1
  cat > "$d/claude-setup.command" <<'EOS'
#!/bin/bash
export PATH="$HOME/.local/bin:$PATH:/opt/homebrew/bin:/usr/local/bin"
clear
again="Go back to the setup window and choose Open it again."
if ! command -v claude >/dev/null 2>&1; then
  echo "Installing Claude Code (official installer from claude.ai)..."
  T="$(mktemp -d)"
  if ! { curl -fsSL https://claude.ai/install.sh -o "$T/install.sh" && bash "$T/install.sh"; }; then
    echo; echo "The installation failed. $again"; exit 1
  fi
fi
command -v claude >/dev/null 2>&1 || { echo; echo "The claude command was not found after the installation. $again"; exit 1; }
if ! claude auth status </dev/null 2>/dev/null | grep -Eq '"loggedIn": *true'; then
  echo; echo "Signing in to Claude: finish it in the browser."
  claude auth login || { echo; echo "The sign-in did not finish. $again"; exit 1; }
fi
echo; echo "Claude is ready. You can close this window; the setup continues by itself."
EOS
  chmod +x "$d/claude-setup.command"; "$OPEN_CMD" -a Terminal "$d/claude-setup.command"
}

# ---------- native pickers (AppleScript text is fixed; values go in through argv). Each prints the choice, or nothing if cancelled ----------
pick_folder() { # pick_folder "start folder"
  local start="$1"
  [ -d "$start" ] || start="$HOME/Library/Mobile Documents/com~apple~CloudDocs"
  [ -d "$start" ] || start="$HOME"
  "$OSA" -e 'on run argv' -e 'try' -e 'POSIX path of (choose folder with prompt "Select the folder the agent should watch" default location (POSIX file (item 1 of argv)))' -e 'end try' -e 'end run' "$start" 2>/dev/null | sed 's#\(.\)/$#\1#'
}
pick_guide_file() {
  "$OSA" -e 'on run argv' -e 'try' -e 'POSIX path of (choose file with prompt "Select your guide (a Markdown or text file)" of type {"md", "markdown", "txt", "net.daringfireball.markdown", "public.plain-text"})' -e 'end try' -e 'end run' 2>/dev/null
}
add_own_guide() { # add_own_guide <file> <install dir>: copies it to <install dir>/my-guides; prints the copy's path, or an error with return 1
  local f="$1" d="$2/my-guides" n
  case "$f" in *.md|*.markdown|*.txt|*.MD|*.TXT) ;; *) echo "Choose a .md or .txt file."; return 1;; esac
  [ -f "$f" ] && [ -r "$f" ] || { echo "The file cannot be read."; return 1; }
  [ -s "$f" ] || { echo "The file is empty."; return 1; }
  [ "$(wc -c < "$f")" -le 2000000 ] || { echo "The file is larger than 2 MB, too large for a guide."; return 1; }
  iconv -f UTF-8 -t UTF-8 "$f" >/dev/null 2>&1 || { echo "The file is not plain UTF-8 text."; return 1; }
  n="$(safe "${f##*/}")"; n="${n%.*}.md"
  ( umask 077; mkdir -p "$d" && { [ "$f" = "$d/$n" ] || cp "$f" "$d/$n"; } ) || { echo "The file could not be copied."; return 1; }
  printf '%s' "$d/$n"
}
pick_contact() { # list of "name  number" from the Contacts app; prints the number. Return 1: no access to Contacts
  local r rc
  r="$("$OSA" -l JavaScript "$HERE/pick_contact.js" 2>/dev/null)"; rc=$?
  [ "$rc" = 0 ] || return 1
  clean_phone "$r"
}
clean_phone() { # digits and a leading + only (00420... becomes +420...); an e-mail address (also valid for iMessage) stays
  local p; p="$(safe "$1")"; p="${p//[[:space:]]/}"
  case "$p" in *@*) printf '%s' "$p"; return;; esac
  p="$(printf '%s' "$p" | LC_ALL=C tr -cd '+0-9')"; case "$p" in 00*) p="+${p#00}";; esac
  printf '%s' "$p"
}
weak_topic() { [ "${#1}" -lt 16 ] || case "$1" in *[0-9]*) false;; esac; } # the topic is the only secret of ntfy: true if it is easy to guess
valid_phone() { case "$1" in *@*.*) return 0;; +[0-9]*) [ "${#1}" -ge 8 ];; *) return 1;; esac; }

# ---------- the check that runs inside the background job (check.sh): progress and results ----------
check_value() { LC_ALL=C sed -n "s/^$1=//p" "$APP/check.result" 2>/dev/null | tail -n 1; } # ok | denied | missing | fail | empty = not finished yet
job_label() { LC_ALL=C sed -n 's/^LABEL=//p' "$APP/config.env" 2>/dev/null | LC_ALL=C tr -cd 'A-Za-z0-9._-'; }
# launchd sometimes loads a new job and leaves its first start pending for ever; this starts it, and does nothing if it runs already
start_job() { launchctl kickstart "gui/$(id -u)/$(job_label)" >/dev/null 2>&1 || true; }
check_waiting() { [ -f "$APP/check.request" ]; } # the background job has not started the check yet
helper_id() { local l; l="$(job_label)"; printf 'com.studying-agent.helper.%s' "${l##*.}"; }
uses_helper() { LC_ALL=C grep -q '^RUNNER_KIND=app' "$APP/config.env" 2>/dev/null; }
ask_again() { # forget earlier "Don't Allow" answers of the helper, so that macOS asks again
  local s
  uses_helper || return 0
  for s in SystemPolicyDesktopFolder SystemPolicyDocumentsFolder SystemPolicyDownloadsFolder FileProviderDomain AppleEvents; do tccutil reset "$s" "$(helper_id)" >/dev/null 2>&1; done
  return 0
}
open_privacy() { # open_privacy Privacy_AllFiles | Privacy_FilesAndFolders | Privacy_Automation | Privacy_Contacts | notifications
  if [ "$1" = notifications ]; then "$OPEN_CMD" "x-apple.systempreferences:com.apple.preference.notifications" 2>/dev/null
  else "$OPEN_CMD" "x-apple.systempreferences:com.apple.preference.security?$1" 2>/dev/null; fi
}
