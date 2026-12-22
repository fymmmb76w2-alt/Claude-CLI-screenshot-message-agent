#!/bin/bash
# First install on a fresh Mac: installs what is missing (git, Claude Code), signs in to Claude, downloads the study agent, opens the setup.
# usage: curl -fsSL https://raw.githubusercontent.com/fymmmb76w2-alt/QUIZ.ME/claude/funny-pasteur-p7faj7/studying-agent/bootstrap.sh -o /tmp/study-agent.sh && bash /tmp/study-agent.sh
# Safe to run again: finished steps are skipped. Works with bash 3.2. No sudo.
# Environment: STUDY_AGENT_DIR = download folder (default ~/quiz.me).

REPO_URL="https://github.com/fymmmb76w2-alt/QUIZ.ME.git"
BRANCH="claude/funny-pasteur-p7faj7"
DIR="${STUDY_AGENT_DIR:-$HOME/quiz.me}"
POLL="${BOOTSTRAP_POLL:-5}" # seconds between checks (tests use 1)

say() { printf '\n==> %s\n' "$*"; }
die() { printf '\nStopped: %s\n' "$*" >&2; exit 1; }

# /usr/bin/git exists on every Mac, but it is only a stub until Apple's Command Line Tools are installed
have_git() {
  local g; g="$(command -v git)" || return 1
  if [ "$g" = /usr/bin/git ]; then xcode-select -p >/dev/null 2>&1 || return 1; fi
  git --version >/dev/null 2>&1
}
have_claude() { command -v claude >/dev/null 2>&1; }
signed_in() { have_claude && claude auth status </dev/null 2>/dev/null | grep -Eq '"loggedIn": *true'; }

pause() { # wait $POLL seconds; returns 0 if the user pressed Enter meanwhile
  if [ -t 0 ]; then read -r -t "$POLL" _; else sleep "$POLL"; return 1; fi
}

install_git() {
  have_git && { say "git: already installed"; return 0; }
  say "git is missing: opening Apple's installer (Command Line Tools)"
  echo "    Click Install in the window that opens. This can take several minutes; the script continues by itself."
  echo "    Closed the window by mistake? Press Enter here to open it again. Ctrl+C stops."
  xcode-select --install >/dev/null 2>&1
  until have_git; do pause && { have_git || xcode-select --install >/dev/null 2>&1; }; done
  say "git: installed"
}

# Claude Code is installed and signed in to in a second Terminal window; a .command file needs no Automation permission
open_claude_window() {
  cat > "$WORK/claude-setup.command" <<'EOS'
#!/bin/bash
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
clear
if ! command -v claude >/dev/null 2>&1; then
  echo "Installing Claude Code (official installer from claude.ai)..."
  T="$(mktemp -d)"
  if ! { curl -fsSL https://claude.ai/install.sh -o "$T/install.sh" && bash "$T/install.sh"; }; then
    echo; echo "The installation failed. Go back to the first window and press Enter to try again."; exit 1
  fi
fi
command -v claude >/dev/null 2>&1 || { echo; echo "The claude command was not found after the installation. Go back to the first window and press Enter to try again."; exit 1; }
if ! claude auth status </dev/null 2>/dev/null | grep -Eq '"loggedIn": *true'; then
  echo; echo "Signing in to Claude: finish it in the browser."
  claude auth login || { echo; echo "The sign-in did not finish. Go back to the first window and press Enter to try again."; exit 1; }
fi
echo; echo "Claude is ready. You can close this window; the setup continues in the first one."
EOS
  chmod +x "$WORK/claude-setup.command"
  open -a Terminal "$WORK/claude-setup.command" || die "could not open a Terminal window. Run this yourself, then start again: bash $WORK/claude-setup.command"
}

install_claude() {
  signed_in && { say "Claude Code: installed and signed in"; return 0; }
  say "Claude Code: opening a new Terminal window to install it and sign in"
  echo "    Finish the sign-in there; this window continues by itself."
  echo "    Closed it, or it failed? Press Enter here to open it again. Ctrl+C stops."
  open_claude_window
  until signed_in; do pause && { signed_in || open_claude_window; }; done
  say "Claude Code: installed and signed in"
}

get_agent() {
  if [ -d "$DIR/.git" ]; then
    case "$(git -C "$DIR" config --get remote.origin.url 2>/dev/null | tr 'A-Z' 'a-z')" in
      *github.com[:/]fymmmb76w2-alt/quiz.me|*github.com[:/]fymmmb76w2-alt/quiz.me.git) ;;
      *) die "$DIR is a different git repository. Choose another folder: STUDY_AGENT_DIR=\"\$HOME/study-agent\" bash $0";;
    esac
    say "Updating the copy in $DIR"
    { git -C "$DIR" fetch --quiet --tags origin && git -C "$DIR" checkout --quiet "$BRANCH" -- && git -C "$DIR" merge --ff-only --quiet "origin/$BRANCH"; } \
      || die "could not update $DIR. Check it with: git -C \"$DIR\" status"
  elif [ -e "$DIR" ] && [ -n "$(ls -A "$DIR" 2>/dev/null)" ]; then
    die "$DIR already exists and is not a copy of the study agent. Choose another folder: STUDY_AGENT_DIR=\"\$HOME/study-agent\" bash $0"
  else
    say "Downloading the study agent to $DIR"
    git clone --quiet --branch "$BRANCH" "$REPO_URL" "$DIR" || die "the download failed. Check the internet connection and run the command again."
  fi
}

main() { # everything runs from here, so a partly downloaded script does nothing
  [ "$(uname -s)" = Darwin ] || die "the study agent works only on macOS."
  [ "$(id -u)" != 0 ] || die "run it without sudo."
  export PATH="$HOME/.local/bin:$PATH:/opt/homebrew/bin:/usr/local/bin"
  WORK="$(mktemp -d)" || die "could not create a temporary folder."
  install_git
  install_claude
  get_agent
  say "Opening the setup"
  cd "$DIR/studying-agent" && exec ./setup.sh
}
main "$@"
