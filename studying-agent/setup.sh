#!/bin/bash
# Interactive setup wizard: full-screen pages with coloured menus (keyboard AND mouse clicks), Finder folder picker, then runs install.sh.
# usage: ./setup.sh [install dir (default ~/.studying-agent)]
#        ./setup.sh --control [install dir]   skip the setup and open only the control panel (on/off, change settings, update)
# Keys: up/down (or k/j) or mouse wheel move, Enter/space/click toggles an entry (multi-select), the Continue row or c confirms,
#       a click on an entry in a single-choice menu selects it, q quits.
# Environment: NO_MOUSE=1 keyboard only, SETUP_ASCII=1 plain symbols. Works with bash 3.2 (macOS default).
# Every page is drawn at absolute screen positions after clearing the screen, so nothing can drift or pile up.
# Mouse clicks need a terminal with mouse reporting (iTerm2, Terminal.app with View > Allow Mouse Reporting, Ghostty, kitty, ...).

HERE="$(cd "$(dirname "$0")" && pwd)"
ONLY_CONTROL=0; FROM_PANEL=0
case "${1:-}" in --control) ONLY_CONTROL=1; shift;; --settings) FROM_PANEL=1; shift;; esac   # --settings: the setup opened from the panel, Back returns there
APP="${1:-${APP:-$HOME/.studying-agent}}"
REPO="${AU_REPO:-fymmmb76w2-alt/QUIZ.ME}"
INSTALL_CMD="${INSTALL_CMD:-$HERE/install.sh}"
CONTROL_CMD="${CONTROL_CMD:-$HERE/control.sh}"
TTY_IN="${SETUP_TTY:-/dev/tty}"
if [ -r "$TTY_IN" ] && : <"$TTY_IN" 2>/dev/null; then INTERACTIVE=1; exec 3<"$TTY_IN"; else INTERACTIVE=0; exec 3<&0; fi
MOUSE=1; [ "${NO_MOUSE:-}" = 1 ] && MOUSE=0; [ "$INTERACTIVE" = 0 ] && MOUSE=0
# Apple Terminal's mouse reporting is unreliable (codes get printed as text): keyboard only there unless SETUP_MOUSE=1. The app (Study Agent.app) has real buttons.
[ "${TERM_PROGRAM:-}" = Apple_Terminal ] && [ "${SETUP_MOUSE:-}" != 1 ] && MOUSE=0
VERSION_TAG="$(git -C "$HERE" describe --tags --always --match 'agent-v*' 2>/dev/null | sed 's/^agent-v//')"; [ -n "$VERSION_TAG" ] || VERSION_TAG="$(cat "$HERE/RELEASE_VERSION" 2>/dev/null)"; [ -n "$VERSION_TAG" ] || VERSION_TAG=unknown
# whatever an earlier run left behind (mouse reporting stuck on makes every scroll print codes): switch every mouse mode off first
[ "$INTERACTIVE" = 1 ] && printf '\033[?1000l\033[?1002l\033[?1003l\033[?1006l\033[?1015l' > "$TTY_IN"

safe() { printf '%s' "$1" | LC_ALL=C tr -d '\000-\037\177'; } # strip control characters before printing untrusted text

# ---------- terminal ----------
ROWS=24; COLS=80
if [ "$INTERACTIVE" = 1 ]; then
  _sz="$(stty size <"$TTY_IN" 2>/dev/null)"; _r="${_sz%% *}"; _c="${_sz##* }"
  [ "$_r" -gt 0 ] 2>/dev/null && ROWS="$_r"; [ "$_c" -gt 0 ] 2>/dev/null && COLS="$_c"
  SAVED_STTY="$(stty -g <"$TTY_IN" 2>/dev/null)"
fi
FANCY=$INTERACTIVE; [ "$ROWS" -lt 22 ] && FANCY=0; [ "$COLS" -lt 50 ] && FANCY=0   # tiny window: plain numbered questions
[ "$FANCY" = 0 ] && MOUSE=0
tty_raw() { [ "$INTERACTIVE" = 1 ] && stty -echo -icanon <"$TTY_IN" 2>/dev/null; }      # no echo of keys or mouse reports while a menu is open
tty_cooked() { [ "$INTERACTIVE" = 1 ] && [ -n "${SAVED_STTY:-}" ] && stty "$SAVED_STTY" <"$TTY_IN" 2>/dev/null; }
clip() { local s; s="$(safe "$1")"; local w="$2"; if [ "${#s}" -gt "$w" ]; then printf '%s...' "${s:0:$((w - 3))}"; else printf '%s' "$s"; fi; }

# ---------- look ----------
if [ "${SETUP_ASCII:-}" = 1 ]; then PTR=">"; ON="(x)"; OFF="( )"; DOT="*"; DOT0="-"; RULE="-"; else PTR="❯"; ON="◉"; OFF="○"; DOT="●"; DOT0="○"; RULE="━"; fi
RST=$'\033[0m'; BOLD=$'\033[1m'; DIM=$'\033[2m'
ACC=$'\033[38;5;75m'; OKC=$'\033[38;5;114m'; SELBG=$'\033[48;5;238m'; BTN=$'\033[48;5;75m\033[38;5;16m\033[1m'
cleanup() { printf '\033[?25h\033[?1000l\033[?1002l\033[?1003l\033[?1006l'; tty_cooked; }
trap cleanup EXIT
trap 'printf "\n"; exit 130' INT
trap 'exit 143' TERM HUP

NAV=""; CAN_BACK=0   # NAV=back after a menu or prompt means "go to the previous step"; CAN_BACK=1 shows and enables the Back control
ROW=1
pl() { printf '%s\n' "$*"; ROW=$((ROW + 1)); }   # print one line and count it: the menu below needs to know its row
rule() { local i s="" w=$((COLS - 4)); [ "$w" -gt 60 ] && w=60; for ((i = 0; i < w; i++)); do s="$s$RULE"; done; pl "${ACC}${s}${RST}"; }
page() { # page: clear the screen, print the banner
  if [ "$FANCY" = 1 ]; then printf '\033[2J\033[H'; fi
  ROW=1; pl ""; rule
  pl "  ${BOLD}${ACC}Study agent setup${RST}  ${DIM}v$VERSION_TAG  install folder: $(clip "$APP" $((COLS - 50)))${RST}"
  rule
}
step() { # step N "title"
  local i d=""; for ((i = 1; i <= 4; i++)); do if [ "$i" -le "$1" ]; then d="$d$DOT "; else d="$d$DOT0 "; fi; done
  pl ""; pl "  ${ACC}${d}${RST} ${DIM}Step $1 of 4${RST}  ${BOLD}$2${RST}"
}
ctx() { pl "  ${DIM}$(clip "$1" $((COLS - 6)))${RST}"; }   # a line of already chosen settings

renamed_guide() { # renamed_guide <guides dir> <file name>: the current name of a guide (guides/RENAMES maps old names to new ones)
  local d="$1" b="$2" o n
  if [ -f "$d/$b" ]; then printf '%s' "$b"; return; fi
  while read -r o n; do case "$o" in ""|"#"*) continue;; esac; if [ "$o" = "$b" ] && [ -f "$d/$n" ]; then printf '%s' "$n"; return; fi; done < "$d/RENAMES" 2>/dev/null
  printf '%s' "$b"
}

# ---------- current settings (defaults) ----------
CUR_NOTIFY="macos"; CUR_PHONE=""; CUR_WATCH=""; CUR_GUIDE_SRC=""
CUR_TOPIC=""; CUR_TG_TOKEN=""; CUR_TG_CHAT=""; CUR_PO_TOKEN=""; CUR_PO_USER=""; CUR_AU=1
if [ -f "$APP/config.env" ]; then
  # shellcheck disable=SC1090
  . "$APP/config.env"
  CUR_NOTIFY="${NOTIFY:-imessage}"; CUR_PHONE="${PHONE:-}"; CUR_WATCH="${WATCH_DIR:-}"; CUR_GUIDE_SRC="${GUIDE_SRC:-}"
  CUR_TOPIC="${NTFY_TOPIC:-}"; CUR_TG_TOKEN="${TELEGRAM_BOT_TOKEN:-}"; CUR_TG_CHAT="${TELEGRAM_CHAT_ID:-}"
  CUR_PO_TOKEN="${PUSHOVER_TOKEN:-}"; CUR_PO_USER="${PUSHOVER_USER:-}"; CUR_AU="${AUTO_UPDATE:-1}"
  # a saved folder that is damaged (control characters) or no longer exists is not offered as "keep current"
  if [ -n "$CUR_WATCH" ] && { [ "$(safe "$CUR_WATCH")" != "$CUR_WATCH" ] || [ ! -d "$CUR_WATCH" ]; }; then CUR_WATCH=""; fi
fi

# ---------- menu engine ----------
# set before calling: MODE (single|multi), ITEMS, DESCS (parallel arrays), CHECKED (0/1 per item, multi), CUR (start index)
# draws at absolute rows starting at $TOP; one row per entry, text clipped to the window width, so a long value can never wrap
pad() { printf '%-28s' "$(clip "$1" 26)"; }
draw_row() { # draw_row index
  local i="$1" n=${#ITEMS[@]} mark d row=$((TOP + $1)) w=$((COLS - 40))
  [ "$w" -lt 8 ] && w=8
  printf '\033[%d;1H\033[2K' "$row"
  if [ "$i" -lt "$n" ]; then
    d="$(clip "${DESCS[$i]}" "$w")"; mark=""
    if [ "$MODE" = multi ]; then if [ "${CHECKED[$i]}" = 1 ]; then mark="${OKC}${ON}${RST} "; else mark="${DIM}${OFF}${RST} "; fi; fi
    if [ "$i" = "$CUR" ]; then printf '%s  %s%s%s%s %s%s%s%s%s%s\033[K%s' "$SELBG" "$ACC" "$PTR" "$RST" "$SELBG" "$mark$SELBG" "$BOLD" "$(pad "${ITEMS[$i]}")" "$RST$SELBG$DIM" "$d" "" "$RST"
    else printf '    %s%s%s%s%s' "$mark" "$(pad "${ITEMS[$i]}")" "$DIM" "$d" "$RST"; fi
  elif [ "$i" -eq $(( $(menu_height) + 1 )) ]; then # footer: Back control and quit key
    if [ "$CAN_BACK" = 1 ]; then printf '  %s%s Back%s   %s(Backspace, left arrow or b)  q quits%s' "$ACC" "<" "$RST" "$DIM" "$RST"; else printf '  %sq quits%s' "$DIM" "$RST"; fi
  elif [ "$MODE" = multi ] && [ "$i" -eq $((n + 1)) ]; then # multi-select: the Continue button is the last row of the list
    if [ "$CUR" = "$n" ]; then printf '  %s%s%s  %s  Continue  %s' "$ACC" "$PTR" "$RST" "$BTN" "$RST"; else printf '     %s  Continue  %s' "$SELBG" "$RST"; fi
  fi
}
draw_menu() { local i h; h=$(menu_height); for ((i = 0; i < h + 2; i++)); do draw_row "$i"; done; }
menu_height() { local h=${#ITEMS[@]}; [ "$MODE" = multi ] && h=$((h + 2)); echo "$h"; }
run_menu() { # sets CUR (and CHECKED)
  local n=${#ITEMS[@]} key seq b y i h mx=$((${#ITEMS[@]} - 1)) state prev_state=""
  [ "$MODE" = multi ] && mx=$n
  h=$(menu_height); NAV=""
  if [ "$FANCY" = 0 ]; then # no usable terminal: numbered prompt
    for ((i = 0; i < n; i++)); do printf '  %d) %s\n' $((i + 1)) "$(clip "${ITEMS[$i]}" 40)"; done
    if [ "$MODE" = multi ]; then
      printf 'Numbers separated by spaces%s: ' "$([ "$CAN_BACK" = 1 ] && echo ", b = back")"; read -r seq <&3
      [ "$CAN_BACK" = 1 ] && [ "$seq" = b ] && { NAV=back; return 0; }
      for ((i = 0; i < n; i++)); do CHECKED[$i]=0; done
      for key in $seq; do [ "$key" -ge 1 ] 2>/dev/null && [ "$key" -le "$n" ] && CHECKED[$((key - 1))]=1; done
    else
      printf 'Number%s: ' "$([ "$CAN_BACK" = 1 ] && echo " (b = back)")"; read -r seq <&3
      [ "$CAN_BACK" = 1 ] && [ "$seq" = b ] && { NAV=back; return 0; }
      [ "$seq" -ge 1 ] 2>/dev/null && [ "$seq" -le "$n" ] && CUR=$((seq - 1))
    fi
    return 0
  fi
  if [ "$MOUSE" = 1 ]; then
    if [ "$MODE" = multi ]; then pl "  ${DIM}Click an entry or press Enter/space to toggle it; choose Continue (or press c) when done.${RST}"
    else pl "  ${DIM}Click an entry, or use up/down and Enter.${RST}"; fi
  else
    if [ "$MODE" = multi ]; then pl "  ${DIM}Up/down moves, Enter or space toggles, choose Continue (or press c) when done.${RST}"
    else pl "  ${DIM}Up/down moves, Enter or right arrow selects.${RST}"; fi
  fi
  TOP=$ROW
  [ -n "${SETUP_TOP_FILE:-}" ] && echo "$TOP $n $MODE" > "$SETUP_TOP_FILE"   # test hook
  [ "$MOUSE" = 1 ] && printf '\033[?1000h\033[?1006h'
  printf '\033[?25l'; tty_raw; draw_menu; prev_state="$CUR${CHECKED[*]:-}"
  while :; do
    IFS= read -rsn1 key <&3 || { printf '\033[?25h'; exit 1; }
    case "$key" in
      $'\033')
        read -rsn1 -t 1 seq <&3
        if [ "$seq" = "[" ]; then
          read -rsn1 -t 1 seq <&3
          case "$seq" in
            A) [ "$CUR" -gt 0 ] && CUR=$((CUR - 1));;
            B) [ "$CUR" -lt "$mx" ] && CUR=$((CUR + 1));;
            D) if [ "$CAN_BACK" = 1 ]; then NAV=back; break; fi;;          # left arrow: back
            C) if [ "$MODE" = single ]; then break; fi;;                     # right arrow: select (single-choice lists)
            M) read -rsn3 -t 1 seq <&3;;   # legacy (non-SGR) mouse report: three bytes, ignored
            "<") # SGR mouse: b;x;y then M (press) or m (release)
              seq=""; while IFS= read -rsn1 -t 1 key <&3; do case "$key" in M|m) break;; *) seq="$seq$key";; esac; done
              b="${seq%%;*}"; y="${seq##*;}"
              case "$b$y" in ""|*[!0-9]*) continue;; esac # terminal input reaches arithmetic below: digits only
              if [ "$key" = M ]; then
                case "$b" in
                  64) [ "$CUR" -gt 0 ] && CUR=$((CUR - 1));;
                  65) [ "$CUR" -lt "$mx" ] && CUR=$((CUR + 1));;
                  0)
                    i=$((y - TOP))
                    if [ "$i" -ge 0 ] && [ "$i" -lt "$n" ]; then
                      CUR=$i
                      if [ "$MODE" = multi ]; then if [ "${CHECKED[$i]}" = 1 ]; then CHECKED[$i]=0; else CHECKED[$i]=1; fi; else release; break; fi
                    elif [ "$MODE" = multi ] && [ "$i" -eq $((n + 1)) ]; then CUR=$n; release; break
                    elif [ "$i" -eq $((h + 1)) ] && [ "$CAN_BACK" = 1 ]; then NAV=back; release; break; fi;;
                esac
              fi;;
          esac
        fi;;
      k) [ "$CUR" -gt 0 ] && CUR=$((CUR - 1));;
      j) [ "$CUR" -lt "$mx" ] && CUR=$((CUR + 1));;
      c|C) [ "$MODE" = multi ] && break;;
      ' ') if [ "$MODE" = multi ]; then
             if [ "$CUR" = "$n" ]; then break; fi
             if [ "${CHECKED[$CUR]}" = 1 ]; then CHECKED[$CUR]=0; else CHECKED[$CUR]=1; fi
           fi;;
      $'\177'|$'\b'|b|B) if [ "$CAN_BACK" = 1 ]; then NAV=back; break; fi;;
      q|Q) printf '\033[?25h\033[%d;1H\nCancelled.\n' $((TOP + h + 2)); exit 130;;
      '') # Enter: toggles an entry in a multi-select list, continues on the button; selects in a single-choice list
        if [ "$MODE" = multi ] && [ "$CUR" -lt "$n" ]; then
          if [ "${CHECKED[$CUR]}" = 1 ]; then CHECKED[$CUR]=0; else CHECKED[$CUR]=1; fi
        else break; fi;;
    esac
    # redraw only when something changed: a flood of wheel events at the end of the list costs nothing
    state="$CUR${CHECKED[*]:-}"; [ "$state" = "$prev_state" ] || { draw_menu; prev_state="$state"; }
  done
  [ "$MOUSE" = 1 ] && printf '\033[?1000l\033[?1006l'
  tty_cooked; printf '\033[?25h'
  draw_menu; printf '\033[%d;1H' $((TOP + h + 2)); ROW=$((TOP + h + 2))   # final frame stays; the cursor goes below it
}
release() { # swallow the mouse-button release that follows a click, so it is not typed into the next prompt
  local c; while IFS= read -rsn1 -t 1 c <&3; do [ "$c" = m ] && break; done
}
ask() { # ask "Prompt" "default" -> REPLY_VAL   (readline editing; a line containing an escape sequence is refused)
  local p="$1" d="$2" v
  while :; do
    tty_cooked
    [ "$CAN_BACK" = 1 ] && printf '  %sType < and Enter to go back.%s\n' "$DIM" "$RST"
    if [ -n "$d" ]; then printf '  %s %s[%s]%s: ' "$p" "$DIM" "$(clip "$d" $((COLS - 30)))" "$RST"; else printf '  %s: ' "$p"; fi
    if [ "$INTERACTIVE" = 1 ]; then IFS= read -e -r v <&3; else IFS= read -r v <&3; fi
    case "$v" in *$'\033'*) printf '  Arrow keys do not work here: type or paste the value.\n'; continue;; esac
    if [ "$CAN_BACK" = 1 ] && [ "$v" = "<" ]; then return 1; fi
    v="$(safe "$v")"; REPLY_VAL="${v:-$d}"; return 0
  done
}
ask_secret() { # ask_secret "Prompt" "default" -> REPLY_VAL (input hidden; Enter keeps default)
  local p="$1" d="$2" v
  tty_cooked
  [ "$CAN_BACK" = 1 ] && printf '  %sType < and Enter to go back.%s\n' "$DIM" "$RST"
  if [ -n "$d" ]; then printf '  %s %s[Enter keeps the saved value]%s: ' "$p" "$DIM" "$RST"; else printf '  %s: ' "$p"; fi
  if [ "$INTERACTIVE" = 1 ]; then IFS= read -rs v <&3; printf '\n'; else IFS= read -r v <&3; fi
  if [ "$CAN_BACK" = 1 ] && [ "$v" = "<" ]; then return 1; fi
  v="$(safe "$v")"; REPLY_VAL="${v:-$d}"
}
finder_pick() { # prints the chosen folder (no trailing slash) or nothing if cancelled
  [ "$(uname)" = Darwin ] || return 0
  local start="$1"
  [ -d "$start" ] || start="$HOME/Library/Mobile Documents/com~apple~CloudDocs"
  [ -d "$start" ] || start="$HOME"
  # the start folder goes in through argv, never into the AppleScript source
  osascript -e 'on run argv' -e 'try' -e 'POSIX path of (choose folder with prompt "Select the folder the agent should watch" default location (POSIX file (item 1 of argv)))' -e 'end try' -e 'end run' -- "$start" 2>/dev/null | sed 's#/$##'
}

# ---------- agent control panel (stays open until you quit) ----------
is_clone() { # this folder belongs to a git clone of the project (.git is one level up); a downloaded release does not
  { [ -e "$HERE/.git" ] || [ -e "$HERE/../.git" ]; } && git -C "$HERE" ls-files --error-unmatch update.sh >/dev/null 2>&1
}
ver_gt() { # ver_gt A B: A newer than B (only the X.Y.Z part counts)
  local IFS=. i; local -a a=(${1%%-*}) b=(${2%%-*})
  case "${1%%-*}${2%%-*}" in *[!0-9.]*) return 1;; esac # "unknown" or a bare commit id: cannot tell
  for i in 0 1 2; do [ "${a[$i]:-0}" -gt "${b[$i]:-0}" ] && return 0; [ "${a[$i]:-0}" -lt "${b[$i]:-0}" ] && return 1; done
  return 1
}
installed_version() { cat "$APP/VERSION" 2>/dev/null || echo unknown; }
open_panel() { PANEL_NOTICE="${1:-}" PANEL_TOPIC="${2:-}" exec "${3:-$HERE}/setup.sh" --control "$APP"; } # a fresh process: new code, current settings

update_now() { # sets NOTICE, or restarts the panel with the new code
  local before keep=0 out rc last src="$HERE" tag tmp dst n=1
  before="$(installed_version)"
  "$CONTROL_CMD" status "$APP" >/dev/null 2>&1 || keep=1
  printf '  Looking for a new version...\n'
  if ! is_clone; then # downloaded folder: get the latest release next to it, like the app does
    tag="${AU_LATEST_TAG:-$(curl -fsSL --max-time 20 -o /dev/null -w '%{url_effective}' "https://github.com/$REPO/releases/latest" 2>/dev/null)}"; tag="${tag##*/}"
    case "${tag#agent-v}" in ""|*[!0-9.]*) NOTICE="Update failed: could not reach the releases on GitHub."; return;; esac
    if ! ver_gt "${tag#agent-v}" "$VERSION_TAG" && ! ver_gt "${tag#agent-v}" "$before"; then NOTICE="Already up to date ($before)."; return; fi
    tmp="$(mktemp -d)" || return
    local base="${AU_BASE:-https://github.com/$REPO/releases/download/$tag}"
    if ! { curl -fsSL --max-time 180 -o "$tmp/a.zip" "$base/Study-Agent.zip" && curl -fsSL --max-time 30 -o "$tmp/a.sha" "$base/Study-Agent.zip.sha256"; }; then rm -rf "$tmp"; NOTICE="Update failed: the download did not finish."; return; fi
    if [ "$(awk '{print $1; exit}' "$tmp/a.sha")" != "$({ shasum -a 256 "$tmp/a.zip" 2>/dev/null || sha256sum "$tmp/a.zip"; } | awk '{print $1}')" ] || ! unzip -q "$tmp/a.zip" -d "$tmp/x" 2>/dev/null || [ ! -f "$tmp/x/Study Agent/update.sh" ]; then
      rm -rf "$tmp"; NOTICE="Update failed: the downloaded file is damaged. Nothing was changed."; return
    fi
    dst="$HOME/Downloads/Study Agent ${tag#agent-v}"; src="$dst"; while [ -e "$src" ]; do n=$((n + 1)); src="$dst ($n)"; done
    mkdir -p "$HOME/Downloads" && mv "$tmp/x/Study Agent" "$src" || { rm -rf "$tmp"; NOTICE="Update failed: could not write to Downloads."; return; }
    rm -rf "$tmp"
  fi
  out="$(mktemp)"
  KEEP_OFF=$keep UPDATE_SKIP_SAME=1 "$src/update.sh" "$APP" <&3 2>&1 | tee "$out"; rc=${PIPESTATUS[0]}
  last="$(safe_lines < "$out" | grep -v '^[[:space:]]*$' | tail -n 1)"
  if [ "$rc" != 0 ]; then NOTICE="Update failed: $last"
  elif grep -q 'Aborted\.$' "$out"; then NOTICE="Update cancelled. Nothing was changed."
  elif [ "$(installed_version)" = "$before" ]; then NOTICE="Already up to date ($before)."
  else NOTICE="Updated: $before -> $(installed_version)"; rm -f "$out"; [ "$src" = "$HERE" ] || NOTICE="$NOTICE. New folder: $src"; open_panel "$NOTICE" "" "$src"; fi
  rm -f "$out"
}
safe_lines() { LC_ALL=C tr -d '\000-\010\013-\037\177'; }

control_panel() {
  local st rc NOTICE="${PANEL_NOTICE:-}" topic="${PANEL_TOPIC:-}"
  unset PANEL_NOTICE PANEL_TOPIC
  while :; do
    page
    pl "  ${BOLD}Agent control${RST}  ${DIM}(leave this open and turn the agent off when you are done studying)${RST}"
    "$CONTROL_CMD" status "$APP" >/dev/null 2>&1; rc=$?
    pl ""
    if [ "$rc" = 2 ]; then # no installation, or a damaged config.env: say so instead of showing OFF
      pl "  $(clip "$("$CONTROL_CMD" status "$APP" 2>&1 | tail -n 1)" $((COLS - 6)))"
      ITEMS=("Set up"); DESCS=("choose the settings and install")
    elif [ "$rc" = 0 ]; then
      pl "  Status: ${BTN} ON ${RST}  watching for new files   ${DIM}version $(clip "$(installed_version)" 24)${RST}"
      ITEMS=("Turn OFF" "Change settings" "Update now"); DESCS=("stop the agent now" "back to the setup, your current choices are filled in" "look for a new version and install it")
    else
      pl "  Status: "$'\033[48;5;240m\033[38;5;255m\033[1m'" OFF ${RST}  not watching   ${DIM}version $(clip "$(installed_version)" 24)${RST}"
      ITEMS=("Turn ON" "Change settings" "Update now"); DESCS=("start the agent again" "back to the setup, your current choices are filled in" "look for a new version and install it")
    fi
    ITEMS+=("Quit"); if [ "$rc" = 0 ]; then DESCS+=("the agent keeps running in the background"); else DESCS+=("the agent stays off, also after reboot"); fi
    [ -z "$NOTICE" ] || pl "  $(clip "$NOTICE" $((COLS - 6)))"
    [ "$topic" != 1 ] || [ -z "$CUR_TOPIC" ] || pl "  $(clip "ntfy topic to subscribe to on your phone: $CUR_TOPIC" $((COLS - 6)))"
    pl ""
    NOTICE=""
    MODE=single; CUR=0; CAN_BACK=0; run_menu
    case "${ITEMS[$CUR]}" in
      "Turn OFF") NOTICE="$("$CONTROL_CMD" off "$APP" 2>&1 | tail -n 1)"; case "$NOTICE" in OFF*) NOTICE="";; esac;;
      "Turn ON") NOTICE="$("$CONTROL_CMD" on "$APP" 2>&1 | tail -n 1)"; case "$NOTICE" in ON*) NOTICE="";; esac;;
      "Change settings"|"Set up")
        # reinstalling from an older folder (the agent updated itself meanwhile) would silently go back to the old version
        if ver_gt "$(installed_version)" "$VERSION_TAG"; then NOTICE="This folder has the older version $VERSION_TAG. Choose Update now first, then Change settings."; continue; fi
        exec "$HERE/setup.sh" --settings "$APP";;
      "Update now") update_now;;
      *) st="$("$CONTROL_CMD" status "$APP" 2>&1)"; printf '  %s\n' "$st"; return 0;;
    esac
  done
}
if [ "$ONLY_CONTROL" = 1 ]; then control_panel; exit 0; fi

# ---------- the steps: Back (Backspace, left arrow, b, or "<" in a text prompt) returns to the previous page ----------
NKEYS=(macos ntfy imessage telegram pushover)
PHONE=""; TOPIC="$CUR_TOPIC"; TG_TOKEN="$CUR_TG_TOKEN"; TG_CHAT="$CUR_TG_CHAT"; PO_TOKEN="$CUR_PO_TOKEN"; PO_USER="$CUR_PO_USER"
NOTIFY="$CUR_NOTIFY"; WATCH_DIR=""; GUIDE=""; GUIDE_NAME=""; AUTO_UPDATE_SEL="$CUR_AU"; PHONE="$CUR_PHONE"
STEP=1; FIDX=0; FLAST=0
header() { page; step "$1" "$2"; shift 2; local c; for c in "$@"; do ctx "$c"; done; pl ""; }
while :; do
  case "$STEP" in
    1) # delivery
      CAN_BACK=$FROM_PANEL; header 1 "How should answers be delivered?"
      MODE=multi
      ITEMS=("macOS banner" "ntfy phone push" "iMessage" "Telegram bot" "Pushover")
      DESCS=("on this computer only" "free app, no account" "to a phone number" "your own bot" "paid app, one-time")
      CHECKED=(0 0 0 0 0)
      for ((i = 0; i < 5; i++)); do case ",$NOTIFY," in *",${NKEYS[$i]},"*) CHECKED[$i]=1;; esac; done
      CUR=0; run_menu
      [ "$NAV" = back ] && open_panel "Settings not changed."
      NOTIFY=""
      for ((i = 0; i < 5; i++)); do [ "${CHECKED[$i]}" = 1 ] && NOTIFY="${NOTIFY:+$NOTIFY,}${NKEYS[$i]}"; done
      if [ -z "$NOTIFY" ]; then NOTIFY="$CUR_NOTIFY"; printf '  Select at least one delivery method.\n'; sleep 1; continue; fi
      STEP=2;;
    2) # folder to watch
      CAN_BACK=1; header 2 "Which folder should the agent watch?" "Delivery: $NOTIFY"
      MODE=single
      ITEMS=("Choose in Finder" "Type the path"); DESCS=("opens a Finder window" "paste or type it")
      if [ -n "$CUR_WATCH" ]; then ITEMS=("Keep current" "${ITEMS[@]}"); DESCS=("$CUR_WATCH" "${DESCS[@]}"); fi
      CUR=0; run_menu
      if [ "$NAV" = back ]; then STEP=1; continue; fi
      PICK=""
      case "${ITEMS[$CUR]}" in
        "Keep current") PICK="$CUR_WATCH";;
        "Choose in Finder")
          printf '  A Finder window is opening...\n'
          PICK="$(finder_pick "$CUR_WATCH")"
          [ -n "$PICK" ] || { printf '  No folder chosen.\n'; sleep 1; continue; };;
        *)
          ask "Full folder path" "$CUR_WATCH" || continue
          PICK="${REPLY_VAL%/}"; case "$PICK" in "~"*) PICK="$HOME${PICK#\~}";; esac
          case "$PICK" in /*) ;; *) printf '  Enter the full path, starting with /\n'; sleep 1; continue;; esac
          [ -d "$PICK" ] || { printf '  Not an existing folder: %s\n' "$(clip "$PICK" 60)"; sleep 1; continue; };;
      esac
      WATCH_DIR="$PICK"; STEP=3;;
    3) # guide
      CAN_BACK=1; header 3 "Which tutor guide should the agent load?" "Delivery: $NOTIFY" "Folder: $WATCH_DIR"
      MODE=single
      ITEMS=(); DESCS=(); GUIDE_PATHS=(); CUR=0; i=0
      for g in "$HERE"/guides/*_Agent_Guide.md; do
        [ -f "$g" ] || continue
        ITEMS[$i]="$(basename "$g" .md | sed 's/_Agent_Guide//')"; DESCS[$i]="$(basename "$g")"; GUIDE_PATHS[$i]="$g"
        cur_base="$(basename "$CUR_GUIDE_SRC")"; g_base="$(basename "$g")"
        # same file, or the file it was renamed to (guides/RENAMES)
        if [ -n "$CUR_GUIDE_SRC" ] && [ "$(renamed_guide "$HERE/guides" "$cur_base")" = "$g_base" ]; then CUR=$i; fi
        i=$((i + 1))
      done
      ITEMS[$i]="No guide"; DESCS[$i]="plain answers, no course context"; GUIDE_PATHS[$i]=""
      [ -z "$CUR_GUIDE_SRC" ] && [ -f "$APP/config.env" ] && CUR=$i
      run_menu
      if [ "$NAV" = back ]; then STEP=2; continue; fi
      GUIDE="${GUIDE_PATHS[$CUR]}"; GUIDE_NAME="${ITEMS[$CUR]}"; FIDX=0; STEP=4;;
    4) # delivery details (one question per page), then automatic updates
      FIELDS=()
      case ",$NOTIFY," in *",imessage,"*) FIELDS+=(phone);; esac
      case ",$NOTIFY," in *",ntfy,"*) FIELDS+=(topic);; esac
      case ",$NOTIFY," in *",telegram,"*) FIELDS+=(tgtoken tgchat);; esac
      case ",$NOTIFY," in *",pushover,"*) FIELDS+=(potoken pouser);; esac
      FIELDS+=(auto); FLAST=$((${#FIELDS[@]} - 1))
      if [ "$FIDX" -gt "$FLAST" ]; then FIDX=$FLAST; fi
      CAN_BACK=1; header 4 "Delivery details and updates" "Delivery: $NOTIFY" "Folder: $WATCH_DIR" "Guide: $GUIDE_NAME"
      case "${FIELDS[$FIDX]}" in
        phone) ask "iMessage recipient (phone number with country code)" "$PHONE" || { NAV=back; }; [ "$NAV" = back ] || { PHONE="${REPLY_VAL//[[:space:]]/}"; [ -n "$PHONE" ] || { printf '  A phone number is required.\n'; sleep 1; continue; }; };;
        topic) if [ -n "$CUR_TOPIC" ]; then ask_secret "ntfy topic (hidden; Enter keeps the saved topic)" "$TOPIC" || NAV=back; else ask "ntfy topic (Enter = generate a random private one)" "$TOPIC" || NAV=back; fi; [ "$NAV" = back ] || TOPIC="$REPLY_VAL";;
        tgtoken) ask_secret "Telegram bot token" "$TG_TOKEN" || NAV=back; [ "$NAV" = back ] || TG_TOKEN="$REPLY_VAL";;
        tgchat) ask "Telegram chat id" "$TG_CHAT" || NAV=back; [ "$NAV" = back ] || TG_CHAT="$REPLY_VAL";;
        potoken) ask_secret "Pushover application token" "$PO_TOKEN" || NAV=back; [ "$NAV" = back ] || PO_TOKEN="$REPLY_VAL";;
        pouser) ask_secret "Pushover user key" "$PO_USER" || NAV=back; [ "$NAV" = back ] || PO_USER="$REPLY_VAL";;
        auto)
          pl "  ${BOLD}Install new releases automatically?${RST}"
          MODE=single; ITEMS=("On" "Off"); DESCS=("checked once a day, from this repository's GitHub releases" "I update it myself"); CUR=0; [ "$AUTO_UPDATE_SEL" = 0 ] && CUR=1
          run_menu; if [ "$NAV" != back ]; then AUTO_UPDATE_SEL=1; [ "$CUR" = 1 ] && AUTO_UPDATE_SEL=0; fi;;
      esac
      if [ "$NAV" = back ]; then NAV=""; if [ "$FIDX" -gt 0 ]; then FIDX=$((FIDX - 1)); else STEP=3; fi; continue; fi
      if [ "$FIDX" -ge "$FLAST" ]; then STEP=5; else FIDX=$((FIDX + 1)); fi;;
    5) # summary + confirm
      CAN_BACK=1; page; pl "  ${BOLD}Summary${RST}"; pl ""
      pl "  $(printf '%-16s %s' "Delivery" "$NOTIFY")"
      pl "  $(printf '%-16s %s' "Folder" "$(clip "$WATCH_DIR" $((COLS - 24)))")"
      pl "  $(printf '%-16s %s' "Guide" "$GUIDE_NAME")"
      case ",$NOTIFY," in *",imessage,"*) pl "  $(printf '%-16s %s' "iMessage to" "$PHONE")";; esac
      pl "  $(printf '%-16s %s' "Auto updates" "$([ "$AUTO_UPDATE_SEL" = 1 ] && echo on || echo off)")"
      pl "  $(printf '%-16s %s' "Install folder" "$(clip "$APP" $((COLS - 24)))")"
      pl ""
      MODE=single; ITEMS=("Install now" "Cancel"); DESCS=("apply these settings" "change nothing"); CUR=0
      run_menu
      if [ "$NAV" = back ]; then STEP=4; FIDX=$FLAST; continue; fi
      [ "$CUR" = 0 ] || { [ "$FROM_PANEL" = 1 ] && open_panel "Settings not changed."; printf '  Nothing changed.\n'; exit 0; }
      break;;
  esac
done
case ",$NOTIFY," in *",imessage,"*) ;; *) PHONE="";; esac

OUT="$(mktemp)"
AUTO_UPDATE="$AUTO_UPDATE_SEL" NOTIFY="$NOTIFY" NTFY_TOPIC="$TOPIC" TELEGRAM_BOT_TOKEN="$TG_TOKEN" TELEGRAM_CHAT_ID="$TG_CHAT" \
  PUSHOVER_TOKEN="$PO_TOKEN" PUSHOVER_USER="$PO_USER" \
  "$INSTALL_CMD" "$PHONE" "$WATCH_DIR" "$APP" "$GUIDE" 2>&1 | tee "$OUT"
rc=${PIPESTATUS[0]}; [ "$rc" = 0 ] || { rm -f "$OUT"; exit "$rc"; }
# the panel opens by itself; what the installer printed stays readable in install.log
if [ "$INTERACTIVE" = 1 ]; then
  if grep -q '^WARNING' "$OUT"; then MSG="Installed, but the test notification failed. Details: install.log in the install folder"; else MSG="Installed. A test notification was sent. Details: install.log in the install folder"; fi
  mv -f "$OUT" "$APP/install.log" 2>/dev/null || rm -f "$OUT"
  T=0; case ",$NOTIFY," in *",ntfy,"*) T=1;; esac
  open_panel "$MSG" "$T"
fi
rm -f "$OUT"
