#!/bin/bash
# Interactive setup wizard: full-screen pages with coloured menus (keyboard AND mouse clicks), Finder folder picker, then runs install.sh.
# usage: ./setup.sh [install dir (default ~/.studying-agent)]
#        ./setup.sh --check [install dir]     check all permissions and test the delivery
#        ./setup.sh --control [install dir]   skip the setup and open only the control panel (on/off, change settings, update)
# Keys: up/down (or k/j) or mouse wheel move, Enter/space/click toggles an entry (multi-select), the Continue row or c confirms,
#       a click on an entry in a single-choice menu selects it, q quits.
# Environment: NO_MOUSE=1 keyboard only, SETUP_ASCII=1 plain symbols, SETUP_THEME=light|dark|plain colours (detected otherwise). Works with bash 3.2 (macOS default).
# Every page is drawn at absolute screen positions after clearing the screen, so nothing can drift or pile up.
# Mouse clicks need a terminal with mouse reporting (iTerm2, Terminal.app with View > Allow Mouse Reporting, Ghostty, kitty, ...).

HERE="$(cd "$(dirname "$0")" && pwd)"
ONLY_CONTROL=0; FROM_PANEL=0; ONLY_CHECK=0
case "${1:-}" in --control) ONLY_CONTROL=1; shift;; --check) ONLY_CHECK=1; shift;; --settings) FROM_PANEL=1; shift;; esac   # --settings: the setup opened from the panel, Back returns there
APP="${1:-${APP:-$HOME/.studying-agent}}"
# shellcheck disable=SC1091
. "$HERE/lib.sh"
INSTALL_CMD="${INSTALL_CMD:-$HERE/install.sh}"
CONTROL_CMD="${CONTROL_CMD:-$HERE/control.sh}"
TTY_IN="${SETUP_TTY:-/dev/tty}"
if [ -r "$TTY_IN" ] && : <"$TTY_IN" 2>/dev/null; then INTERACTIVE=1; exec 3<"$TTY_IN"; else INTERACTIVE=0; exec 3<&0; fi
MOUSE=1; [ "${NO_MOUSE:-}" = 1 ] && MOUSE=0; [ "$INTERACTIVE" = 0 ] && MOUSE=0
# Apple Terminal's mouse reporting is unreliable (codes get printed as text): keyboard only there unless SETUP_MOUSE=1. The app (Study Agent.app) has real buttons.
[ "${TERM_PROGRAM:-}" = Apple_Terminal ] && [ "${SETUP_MOUSE:-}" != 1 ] && MOUSE=0
VERSION_TAG="$(local_version)"
# whatever an earlier run left behind (mouse reporting stuck on makes every scroll print codes): switch every mouse mode off first
[ "$INTERACTIVE" = 1 ] && printf '\033[?1000l\033[?1002l\033[?1003l\033[?1006l\033[?1015l' > "$TTY_IN"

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
RST=$'\033[0m'; BOLD=$'\033[1m'
theme() { # prints light, dark or plain (plain: only bold and reverse video, readable on every background)
  local c="" k n=0
  case "${SETUP_THEME:-}" in light|dark|plain) echo "$SETUP_THEME"; return;; esac
  [ "$FANCY" = 1 ] || { echo plain; return; }
  if [ "${TERM_PROGRAM:-}" = Apple_Terminal ]; then # Terminal answers for itself, no permission needed: "Basic,65535,65535,65535"
    c="$("$OSA" -e 'on run argv' -e 'tell application "Terminal"' -e 'set t to selected tab of front window' -e 'repeat with w in windows' -e 'repeat with x in tabs of w' -e 'if tty of x is (item 1 of argv) then set t to contents of x' -e 'end repeat' -e 'end repeat' \
      -e 'set {r, g, b} to background color of t' -e 'return (name of current settings of t) & "," & r & "," & g & "," & b' -e 'end tell' -e 'end run' "$(tty <"$TTY_IN" 2>/dev/null)" 2>/dev/null | tr -d ' ')"
    k="${c%%,*}"; c="${c#*,}"
    case "$c" in *[!0-9,]*|"") ;; *,*,*) set -- ${c//,/ }; if [ $(( ($1 * 299 + $2 * 587 + $3 * 114) / 1000 )) -gt 32767 ]; then c=light; else c=dark; fi
      # the profile Basic follows the system's appearance, but reports its stored white background also when it is shown dark
      if [ "$c" = light ] && [ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" = Dark ]; then if [ "$k" = Basic ]; then c=dark; else c=plain; fi; fi
      echo "$c"; return;; esac
    c=""
  fi
  # other terminals: ask for the background colour, then for the terminal type, which every terminal answers, so nothing has to time out
  tty_raw; printf '\033]11;?\007\033[c' > "$TTY_IN"; c=""
  while [ "$n" -lt 80 ] && IFS= read -rsn1 -t 1 k <&3; do c="$c$k"; n=$((n + 1)); case "$c" in *$'\033[?'*c) break;; esac; done
  tty_cooked
  case "$c" in *rgb:*) c="${c#*rgb:}"; k="${c%%/*}"; c="${c#*/}"; n="${c%%/*}"; c="${c#*/}"; set -- "${k:0:2}" "${n:0:2}" "${c:0:2}"
    case "$1$2$3" in *[!0-9a-fA-F]*|"") ;; ??????) if [ $(( (16#$1 * 299 + 16#$2 * 587 + 16#$3 * 114) / 1000 )) -gt 127 ]; then echo light; else echo dark; fi; return;; esac;;
  esac
  echo plain
}
# every background colour comes with its own text colour, so no combination depends on the terminal's profile
case "${SETUP_THEME_FOUND:=$(theme)}" in
  light) DIM=$'\033[38;5;240m'; ACC=$'\033[38;5;25m'; OKC=$'\033[38;5;28m'; BADC=$'\033[38;5;124m'; SELBG=$'\033[48;5;153m\033[38;5;16m'; BTN=$'\033[48;5;25m\033[38;5;231m\033[1m'; OFFB=$'\033[48;5;240m\033[38;5;231m\033[1m';;
  dark)  DIM=$'\033[38;5;250m'; ACC=$'\033[38;5;75m'; OKC=$'\033[38;5;114m'; BADC=$'\033[38;5;210m'; SELBG=$'\033[48;5;238m\033[38;5;231m'; BTN=$'\033[48;5;75m\033[38;5;16m\033[1m'; OFFB=$'\033[48;5;240m\033[38;5;231m\033[1m';;
  *)     DIM=""; ACC=$'\033[1m'; OKC=$'\033[1m'; BADC=$'\033[1m'; SELBG=$'\033[7m'; BTN=$'\033[7m\033[1m'; OFFB=$'\033[7m';;
esac
export SETUP_THEME_FOUND # the panel and the setup restart each other: ask only once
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
  local i d=""; for ((i = 1; i <= 5; i++)); do if [ "$i" -le "$1" ]; then d="$d$DOT "; else d="$d$DOT0 "; fi; done
  pl ""; pl "  ${ACC}${d}${RST} ${DIM}Step $1 of 5${RST}  ${BOLD}$2${RST}"
}
ctx() { pl "  ${DIM}$(clip "$1" $((COLS - 6)))${RST}"; }   # a line of already chosen settings

# ---------- current settings (defaults) ----------
CUR_NOTIFY="macos"; CUR_PHONE=""; CUR_WATCH=""; CUR_GUIDE_SRC=""
CUR_TOPIC=""; CUR_CLIP=1; CUR_AU=1
if [ -f "$APP/config.env" ]; then
  # shellcheck disable=SC1090
  . "$APP/config.env"
  CUR_NOTIFY="${NOTIFY:-imessage}"; CUR_PHONE="${PHONE:-}"; CUR_WATCH="${WATCH_DIR:-}"; CUR_GUIDE_SRC="${GUIDE_SRC:-}"
  CUR_TOPIC="${NTFY_TOPIC:-}"; CUR_CLIP="${CLIPBOARD:-1}"; CUR_AU="${AUTO_UPDATE:-1}"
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
# ---------- agent control panel (stays open until you quit) ----------
installed_version() { cat "$APP/VERSION" 2>/dev/null || echo unknown; }
open_panel() { PANEL_NOTICE="${1:-}" PANEL_TOPIC="${2:-}" exec "${3:-$HERE}/setup.sh" --control "$APP"; } # a fresh process: new code, current settings

update_now() { # sets NOTICE, or restarts the panel with the new code
  local before keep=0 out rc last src="$HERE" tag tmp
  before="$(installed_version)"
  "$CONTROL_CMD" status "$APP" >/dev/null 2>&1 || keep=1
  printf '  Looking for a new version...\n'
  if ! updates_by_git; then # downloaded copy: get the latest release
    tag="${AU_LATEST_TAG:-$(curl -fsSL --max-time 20 -o /dev/null -w '%{url_effective}' "https://github.com/$REPO/releases/latest" 2>/dev/null)}"; tag="${tag##*/}"
    case "${tag#agent-v}" in ""|*[!0-9.]*) NOTICE="Update failed: could not reach the releases on GitHub."; return;; esac
    if ! ver_gt "${tag#agent-v}" "$VERSION_TAG" && ! ver_gt "${tag#agent-v}" "$before"; then NOTICE="Already up to date ($before)."; return; fi
    tmp="$(mktemp -d)" || return
    local base="${AU_BASE:-https://github.com/$REPO/releases/download/$tag}"
    if ! { curl -fsSL --max-time 180 -o "$tmp/a.zip" "$base/Study-Agent.zip" && curl -fsSL --max-time 30 -o "$tmp/a.sha" "$base/Study-Agent.zip.sha256"; }; then rm -rf "$tmp"; NOTICE="Update failed: the download did not finish."; return; fi
    if [ "$(awk '{print $1; exit}' "$tmp/a.sha")" != "$({ shasum -a 256 "$tmp/a.zip" 2>/dev/null || sha256sum "$tmp/a.zip"; } | awk '{print $1}')" ] || ! unzip -q "$tmp/a.zip" -d "$tmp/x" 2>/dev/null || [ ! -f "$tmp/x/Study Agent/update.sh" ]; then
      rm -rf "$tmp"; NOTICE="Update failed: the downloaded file is damaged. Nothing was changed."; return
    fi
    # the code lives in <install dir>/app; the old copy comes back if the update fails
    rm -rf "$APP/app.old"; [ ! -d "$APP/app" ] || mv "$APP/app" "$APP/app.old"
    mv "$tmp/x/Study Agent" "$APP/app" || { rm -rf "$tmp"; [ ! -d "$APP/app.old" ] || mv "$APP/app.old" "$APP/app"; NOTICE="Update failed: could not write to $APP."; return; }
    rm -rf "$tmp"; src="$APP/app"
  fi
  out="$(mktemp)"
  KEEP_OFF=$keep UPDATE_SKIP_SAME=1 "$src/update.sh" "$APP" <&3 2>&1 | tee "$out"; rc=${PIPESTATUS[0]}
  last="$(safe_lines < "$out" | grep -v '^[[:space:]]*$' | tail -n 1)"
  if [ "$rc" != 0 ] && [ -d "$APP/app.old" ]; then rm -rf "$APP/app"; mv "$APP/app.old" "$APP/app"; fi
  rm -rf "$APP/app.old"
  if [ "$rc" != 0 ]; then NOTICE="Update failed: $last"
  elif grep -q 'Aborted\.$' "$out"; then NOTICE="Update cancelled. Nothing was changed."
  elif [ "$(installed_version)" = "$before" ]; then NOTICE="Already up to date ($before)."
  else NOTICE="Updated: $before -> $(installed_version)"; rm -f "$out"; open_panel "$NOTICE" "" "$src"; fi
  rm -f "$out"
}
safe_lines() { LC_ALL=C tr -d '\000-\010\013-\037\177'; }

control_panel() {
  local st rc p NOTICE="${PANEL_NOTICE:-}" topic="${PANEL_TOPIC:-}"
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
      pl "  Status: ${OFFB} OFF ${RST}  not watching   ${DIM}version $(clip "$(installed_version)" 24)${RST}"
      ITEMS=("Turn ON" "Change settings" "Update now"); DESCS=("start the agent again" "back to the setup, your current choices are filled in" "look for a new version and install it")
    fi
    [ "$rc" != 0 ] || { ITEMS+=("Check permissions"); DESCS+=("test folder access, Claude and the delivery"); }
    ITEMS+=("Quit"); if [ "$rc" = 0 ]; then DESCS+=("the agent keeps running in the background"); else DESCS+=("the agent stays off, also after reboot"); fi
    for p in "$APP"/problem.*; do [ -f "$p" ] && pl "  ${BADC}Problem:${RST} $(clip "$(cat "$p")" $((COLS - 14)))"; done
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
      "Check permissions") exec "$HERE/setup.sh" --check "$APP";;
      *) st="$("$CONTROL_CMD" status "$APP" 2>&1)"; printf '  %s\n' "$st"; return 0;;
    esac
  done
}
if [ "$ONLY_CONTROL" = 1 ]; then control_panel; exit 0; fi

# ---------- permissions and tests: everything the agent needs is asked for here, by the background job itself ----------
row() { # row "<label>" "<result>" "<hint while waiting>"
  case "$2" in
    ok) pl "  ${OKC}${ON}${RST} $(printf '%-22s' "$1") ${OKC}works${RST}";;
    "") if [ "$WAITING" = 1 ]; then pl "  ${DIM}${OFF} $(printf '%-22s' "$1")${RST}"; else WAITING=1; pl "  ${ACC}${PTR}${RST} $(printf '%-22s' "$1") $(clip "$3" $((COLS - 30)))"; fi;;
    denied) pl "  ${BADC}x $(printf '%-22s' "$1") macOS does not allow it${RST}"; BAD="$BAD $4";;
    missing) pl "  ${BADC}x $(printf '%-22s' "$1") the folder does not exist${RST}"; BAD="$BAD $4";;
    *) pl "  ${BADC}x $(printf '%-22s' "$1") does not work${RST}"; BAD="$BAD $4";;
  esac
}
check_rows() { # draws the list; sets BAD (names of what failed)
  WAITING=0; BAD=""
  row "Watched folder" "$(check_value folder)" "$(if check_waiting; then echo "starting the background job..."; else echo "choose Allow in the window macOS shows"; fi)" folder
  row "Downloads folder" "$(check_value downloads)" "choose Allow in the window macOS shows" downloads
  row "Claude" "$(check_value claude)" "asking Claude for a short reply..." claude
  [ "$CUR_CLIP" != 1 ] || row "Clipboard" "$(check_value clipboard)" "..." clipboard
  case ",$CUR_NOTIFY," in *,macos,*) row "macOS banner" "$(check_value macos)" "sending a test message..." macos;; esac
  case ",$CUR_NOTIFY," in *,ntfy,*) row "ntfy phone push" "$(check_value ntfy)" "sending a test message..." ntfy;; esac
  case ",$CUR_NOTIFY," in *,imessage,*) row "iMessage" "$(check_value imessage)" "choose Allow for Messages in the window macOS shows" imessage;; esac
}
wait_check() { # shows the progress until the check is done, the user presses a key, or nothing moves for CHECK_WAIT seconds
  local state prev="-" quiet=0 k
  CHECK_DONE=0
  while :; do
    state="$(cat "$APP/check.result" 2>/dev/null)"; ! check_waiting || state="waiting"
    if [ "$state" != "$prev" ]; then
      prev="$state"; quiet=0
      page; step 5 "Permissions and test"; pl ""
      check_rows
      [ -z "$PANEL_TOPIC" ] || [ -z "$CUR_TOPIC" ] || { pl ""; pl "  ${BOLD}ntfy:${RST} install the ntfy app on your phone, tap + and subscribe to:"; pl "  ${BOLD}$(safe "$CUR_TOPIC")${RST}"; }
      pl ""
    fi
    case "$state" in *done=1*) CHECK_DONE=1; return;; esac
    [ "$quiet" -gt 0 ] || pl "  ${DIM}macOS may show several questions: choose Allow in each. Press s to stop waiting.${RST}"
    tty_raw; if IFS= read -rsn1 -t 1 k <&3; then case "$k" in s|S) tty_cooked; return;; esac; else [ "$FANCY" = 1 ] || sleep 1; fi; tty_cooked
    quiet=$((quiet + 1))
    if [ "$state" = waiting ]; then [ "$quiet" -lt 30 ] || return; [ $((quiet % 5)) != 0 ] || start_job; fi # not a question to answer: help it start
    [ "$quiet" -lt "${CHECK_WAIT:-150}" ] || return
  done
}
explain() { # what to do about the first thing that failed; sets PANE (the System Settings page)
  local who="Study Agent Helper"; uses_helper || who="bash"
  PANE=""
  case " $BAD " in
    *" folder "*|*" downloads "*)
      if [ "$(check_value folder)" = missing ]; then pl "  The watched folder is gone. Choose Change settings and pick another one."; return; fi
      if uses_helper; then PANE=Privacy_FilesAndFolders; pl "  Turn on the folders of $who in System Settings, or let macOS ask again."
      else PANE=Privacy_AllFiles; pl "  Turn on bash in Full Disk Access: press +, then Cmd+Shift+G, type /bin/bash, Open."; fi;;
    *" imessage "*)
      if [ "$(check_value imessage)" = denied ]; then PANE=Privacy_Automation; pl "  Turn on Messages under $who in Automation, or let macOS ask again."
      else pl "  Open Messages, sign in to iMessage, and check the number: $(safe "$CUR_PHONE")"; fi;;
    *" claude "*) pl "  Claude did not answer in the background. Details: $APP/agent.log"; pl "  Often this is a usage limit or a lost sign-in; the check can be repeated.";;
    *" ntfy "*) pl "  The ntfy server could not be reached. Check the internet connection.";;
    *" macos "*) PANE=notifications; pl "  Allow notifications for Script Editor in System Settings.";;
  esac
}
start_check() { "$CONTROL_CMD" check "$APP" 2>&1; }
check_page() { # ends in the control panel
  local msg="" choice
  while :; do
    wait_check
    ITEMS=(); DESCS=(); PANE=""
    if [ "$CHECK_DONE" = 0 ]; then
      if check_waiting; then pl "  ${BOLD}macOS did not start the background job.${RST} Choose Check again."
      else pl "  ${BOLD}Not finished.${RST} Is a macOS question still open, maybe behind another window?"; fi
      ITEMS=("Keep waiting" "Check again"); DESCS=("" "start the check from the beginning")
      if uses_helper; then ITEMS+=("Use Full Disk Access"); DESCS+=("only if macOS never shows a question"); fi
    elif [ -n "$BAD" ]; then
      explain
      case " $BAD " in *" folder "*|*" downloads "*|*" imessage "*) if uses_helper; then ITEMS+=("Let macOS ask again"); DESCS+=("forgets the earlier answer and repeats the check"); fi;; esac
      [ -z "$PANE" ] || { ITEMS+=("Open System Settings"); DESCS+=("on the right page; then choose Check again"); }
      ITEMS+=("Check again"); DESCS+=("after you changed something")
      case " $BAD " in *" folder "*|*" downloads "*) if uses_helper; then ITEMS+=("Use Full Disk Access"); DESCS+=("if macOS keeps blocking the folder"); fi;; esac
    elif [ "$CUR_NOTIFY" != none ] && [ "$CUR_NOTIFY" != "" ]; then
      pl "  ${BOLD}Everything works. Did the test message arrive?${RST}"
      ITEMS=("Yes" "No"); DESCS=("open the control panel" "show what to check")
    else open_panel "Installed. Everything works."; fi
    if [ "$CHECK_DONE" = 0 ] || [ -n "$BAD" ]; then ITEMS+=("Change settings" "Continue anyway"); DESCS+=("back to the setup" "open the control panel; it does not work yet"); fi
    pl ""; MODE=single; CUR=0; CAN_BACK=0; run_menu
    choice="${ITEMS[$CUR]}"
    case "$choice" in
      Yes) open_panel "Installed. Everything works.";;
      No) BAD=""
        page; step 5 "The test message did not arrive"; pl ""
        case ",$CUR_NOTIFY," in *,macos,*) pl "  Banner: allow notifications for Script Editor in System Settings, and turn off Focus.";; esac
        case ",$CUR_NOTIFY," in *,ntfy,*) pl "  ntfy: subscribe in the phone app to exactly: $(safe "$CUR_TOPIC")";; esac
        case ",$CUR_NOTIFY," in *,imessage,*) pl "  iMessage: is $(safe "$CUR_PHONE") right? A message to yourself arrives without a sound.";; esac
        pl ""
        ITEMS=("Send it again" "Open notification settings" "Change settings" "Continue"); DESCS=("repeat the check" "System Settings" "back to the setup" "open the control panel"); CUR=0; run_menu
        case "${ITEMS[$CUR]}" in
          "Send it again") start_check >/dev/null;;
          "Open notification settings") open_privacy notifications; start_check >/dev/null;;
          "Change settings") exec "$HERE/setup.sh" --settings "$APP";;
          *) open_panel "The test message did not arrive. Choose Check permissions to test again.";;
        esac;;
      "Keep waiting") ;;
      "Check again") start_check >/dev/null;;
      "Let macOS ask again") ask_again; start_check >/dev/null;;
      "Open System Settings") open_privacy "$PANE"; pl ""; ITEMS=("Check again"); DESCS=("when you have changed it"); CUR=0; run_menu; start_check >/dev/null;;
      "Use Full Disk Access") full_disk_access;;
      "Change settings") exec "$HERE/setup.sh" --settings "$APP";;
      *) open_panel "Not everything works yet. Choose Check permissions to finish.";;
    esac
  done
}
full_disk_access() { # last resort: the helper gets Full Disk Access; if macOS did not even start the helper, launchd starts bash directly
  local h="$APP/Study Agent Helper.app"
  page; step 5 "Full Disk Access"; pl ""
  pl "  Two windows open: System Settings (Full Disk Access) and Finder with Study Agent Helper."
  pl "  Drag Study Agent Helper from Finder into the list and turn it on."; pl ""
  open_privacy Privacy_AllFiles; "$OPEN_CMD" -R "$h" 2>/dev/null
  ITEMS=("Done, check again" "It still does not work"); DESCS=("" "start /bin/bash directly instead of the helper"); CUR=0; MODE=single; run_menu
  if [ "$CUR" = 1 ]; then
    page; step 5 "Full Disk Access for bash"; pl ""
    pl "  In System Settings press +, then Cmd+Shift+G, type /bin/bash, choose Open and turn it on."
    pl "  This gives every bash script on this Mac access to all files; the helper is the safer way."; pl ""
    open_privacy Privacy_AllFiles
    ITEMS=("Done, check again" "Cancel"); DESCS=("" "keep the helper"); CUR=0; run_menu
    [ "$CUR" = 0 ] || return 0
    run_install RUNNER_KIND=bash; return 0
  fi
  start_check >/dev/null
}
# installs with the given settings; extra VAR=value arguments go to install.sh. The output is kept in install.log
run_install() {
  local out rc; out="$(mktemp)"
  printf '  Installing...\n'
  env AUTO_UPDATE="$AUTO_UPDATE_SEL" NOTIFY="$NOTIFY" NTFY_TOPIC="$TOPIC" CLIPBOARD="$CLIP" CHECK=full CHECK_SHOW="$([ "$INTERACTIVE" = 1 ] && echo 0 || echo 1)" "$@" \
    "$INSTALL_CMD" "$PHONE" "$WATCH_DIR" "$APP" "$GUIDE" > "$out" 2>&1; rc=$?
  if [ "$rc" != 0 ] || [ "$INTERACTIVE" = 0 ]; then safe_lines < "$out"; fi
  mv -f "$out" "$APP/install.log" 2>/dev/null || rm -f "$out"
  return "$rc"
}
PANEL_TOPIC="${PANEL_TOPIC:-}"
NOTIFY="$CUR_NOTIFY"; WATCH_DIR="$CUR_WATCH"; GUIDE="$CUR_GUIDE_SRC"; TOPIC="$CUR_TOPIC"; PHONE="$CUR_PHONE"; AUTO_UPDATE_SEL="$CUR_AU"; CLIP="$CUR_CLIP"
if [ "$ONLY_CHECK" = 1 ]; then
  [ "$INTERACTIVE" = 1 ] || { echo "run this in a terminal"; exit 1; }
  [ "${CHECK_STARTED:-}" = 1 ] || { m="$(start_check)" || open_panel "$(printf '%s' "$m" | tail -n 1)"; }
  unset CHECK_STARTED; check_page; exit 0
fi

# ---------- before the first question: macOS, Claude Code installed and signed in ----------
if [ "$INTERACTIVE" = 1 ] && ! claude_ready; then
  while ! claude_ready; do
    page; pl ""; pl "  ${BOLD}First: Claude${RST}"; pl ""
    pl "  The agent answers with Claude Code, which is not installed or not signed in on this Mac."
    pl "  A second Terminal window installs it and opens the sign-in in your browser."
    pl "  This page continues by itself as soon as you are signed in."; pl ""
    open_claude_window || pl "  ${BADC}The window could not be opened.${RST}"
    pl "  ${DIM}Waiting... Press o to open the window again, q to quit.${RST}"
    while ! claude_ready; do
      tty_raw; k=""; IFS= read -rsn1 -t 2 k <&3; tty_cooked
      case "$k" in o|O) break;; q|Q) printf '\n'; exit 130;; esac
    done
  done
fi

# ---------- the steps: Back (Backspace, left arrow, b, or "<" in a text prompt) returns to the previous page ----------
NKEYS=(macos ntfy imessage clip)
WATCH_DIR=""; GUIDE=""; GUIDE_NAME=""
STEP=1; FIDX=0; FLAST=0
[ "$CLIP" = 1 ] && SEL="$NOTIFY,clip" || SEL="$NOTIFY"   # the clipboard is a toggle in the same list, but not a message
phone_menu() { # sets PHONE; NAV=back to go back
  local v
  while :; do
    CAN_BACK=1; header 4 "Who gets the answers by iMessage?" "Delivery: $(delivery_text)" "Folder: $WATCH_DIR" "Guide: $GUIDE_NAME"
    MODE=single; ITEMS=("Choose from Contacts" "Type the number"); DESCS=("opens a list of your contacts" "with the country code"); CUR=0
    if [ -n "$PHONE" ]; then ITEMS=("Keep $PHONE" "${ITEMS[@]}"); DESCS=("" "${DESCS[@]}"); fi
    run_menu; [ "$NAV" = back ] && return
    case "${ITEMS[$CUR]}" in
      "Keep "*) return;;
      "Choose from Contacts")
        printf '  A list of your contacts is opening. macOS may ask first: choose Allow.\n'
        if ! v="$(pick_contact)"; then
          printf '  Terminal has no access to Contacts. Allow it under Automation and Contacts in System Settings, or type the number.\n'; open_privacy Privacy_Automation; sleep 3; continue
        fi
        [ -n "$v" ] || continue
        if valid_phone "$v"; then PHONE="$v"; return; fi
        printf '  The number %s has no country code. Add it:\n' "$v"; ask "Phone number" "$v" || continue;;
      *) ask "Phone number, for example +420123456789" "$PHONE" || continue;;
    esac
    v="$(clean_phone "$REPLY_VAL")"
    if valid_phone "$v"; then PHONE="$v"; return; fi
    printf '  Enter the number with + and the country code, for example +420123456789.\n'; sleep 2
  done
}
delivery_text() { local t="$NOTIFY"; [ "$t" = none ] && t=""; [ "$CLIP" = 1 ] && t="${t:+$t,}clipboard"; printf '%s' "${t//,/, }"; }
header() { page; step "$1" "$2"; shift 2; local c; for c in "$@"; do ctx "$c"; done; pl ""; }
while :; do
  case "$STEP" in
    1) # delivery
      CAN_BACK=$FROM_PANEL; header 1 "How should answers be delivered?"
      MODE=multi
      ITEMS=("macOS banner" "ntfy phone push" "iMessage" "Copy to clipboard")
      DESCS=("on this computer only" "free app, no account" "to a phone number" "the last answer is ready to paste")
      CHECKED=(0 0 0 0)
      for ((i = 0; i < 4; i++)); do case ",$SEL," in *",${NKEYS[$i]},"*) CHECKED[$i]=1;; esac; done
      CUR=0; run_menu
      [ "$NAV" = back ] && open_panel "Settings not changed."
      SEL=""; NOTIFY=""; CLIP="${CHECKED[3]}"
      for ((i = 0; i < 4; i++)); do [ "${CHECKED[$i]}" = 1 ] || continue; SEL="${SEL:+$SEL,}${NKEYS[$i]}"; [ "$i" = 3 ] || NOTIFY="${NOTIFY:+$NOTIFY,}${NKEYS[$i]}"; done
      if [ -z "$SEL" ]; then printf '  Select at least one.\n'; sleep 1; continue; fi
      NOTIFY="${NOTIFY:-none}"
      STEP=2;;
    2) # folder to watch
      CAN_BACK=1; header 2 "Which folder should the agent watch?" "Delivery: $(delivery_text)"
      MODE=single
      ITEMS=("Choose in Finder" "New folder in my home" "Type the path"); DESCS=("opens a Finder window; can be in iCloud Drive" "$HOME/Study Agent" "paste or type it")
      if [ -n "$CUR_WATCH" ]; then ITEMS=("Keep current" "${ITEMS[@]}"); DESCS=("$CUR_WATCH" "${DESCS[@]}"); fi
      CUR=0; run_menu
      if [ "$NAV" = back ]; then STEP=1; continue; fi
      PICK=""
      case "${ITEMS[$CUR]}" in
        "Keep current") PICK="$CUR_WATCH";;
        "Choose in Finder")
          printf '  A Finder window is opening...\n'
          PICK="$(pick_folder "$CUR_WATCH")"
          [ -n "$PICK" ] || { printf '  No folder chosen.\n'; sleep 1; continue; };;
        "New folder in my home")
          PICK="$HOME/Study Agent"; mkdir -p "$PICK" || { printf '  The folder could not be created.\n'; sleep 1; continue; };;
        *)
          ask "Full folder path" "$CUR_WATCH" || continue
          PICK="${REPLY_VAL%/}"; case "$PICK" in "~"*) PICK="$HOME${PICK#\~}";; esac
          case "$PICK" in /*) ;; *) printf '  Enter the full path, starting with /\n'; sleep 1; continue;; esac
          [ -d "$PICK" ] || { printf '  Not an existing folder: %s\n' "$(clip "$PICK" 60)"; sleep 1; continue; };;
      esac
      WATCH_DIR="$PICK"; STEP=3;;
    3) # guide
      CAN_BACK=1; header 3 "Which tutor guide should the agent load?" "Delivery: $(delivery_text)" "Folder: $WATCH_DIR"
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
      for g in "$APP"/my-guides/*.md; do # files chosen earlier
        [ -f "$g" ] || continue
        ITEMS[$i]="$(basename "$g" .md)"; DESCS[$i]="your own file"; GUIDE_PATHS[$i]="$g"; [ "$CUR_GUIDE_SRC" = "$g" ] && CUR=$i
        i=$((i + 1))
      done
      ITEMS[$i]="Choose my own file"; DESCS[$i]="opens a Finder window; Markdown or text, stays on this Mac"; GUIDE_PATHS[$i]=own; i=$((i + 1))
      ITEMS[$i]="No guide"; DESCS[$i]="plain answers, no course context"; GUIDE_PATHS[$i]=""
      [ -z "$CUR_GUIDE_SRC" ] && [ -f "$APP/config.env" ] && CUR=$i
      run_menu
      if [ "$NAV" = back ]; then STEP=2; continue; fi
      if [ "${GUIDE_PATHS[$CUR]}" = own ]; then
        printf '  A Finder window is opening...\n'; PICK="$(pick_guide_file)"
        [ -n "$PICK" ] || { printf '  No file chosen.\n'; sleep 1; continue; }
        if ! PICK="$(add_own_guide "$PICK" "$APP")"; then printf '  %s\n' "$PICK"; sleep 2; continue; fi
        GUIDE="$PICK"; GUIDE_NAME="$(basename "$PICK" .md)"; CUR_GUIDE_SRC="$PICK"; FIDX=0; STEP=4; continue
      fi
      GUIDE="${GUIDE_PATHS[$CUR]}"; CUR_GUIDE_SRC="$GUIDE"; GUIDE_NAME="${ITEMS[$CUR]}"; FIDX=0; STEP=4;;
    4) # delivery details (one question per page), then automatic updates
      FIELDS=()
      case ",$NOTIFY," in *",imessage,"*) FIELDS+=(phone);; esac
      case ",$NOTIFY," in *",ntfy,"*) FIELDS+=(topic);; esac
      FIELDS+=(auto); FLAST=$((${#FIELDS[@]} - 1))
      if [ "$FIDX" -gt "$FLAST" ]; then FIDX=$FLAST; fi
      if [ "${FIELDS[$FIDX]}" = phone ]; then
        phone_menu; if [ "$NAV" = back ]; then NAV=""; STEP=3; else FIDX=$((FIDX + 1)); fi; continue
      fi
      CAN_BACK=1; header 4 "Delivery details and updates" "Delivery: $(delivery_text)" "Folder: $WATCH_DIR" "Guide: $GUIDE_NAME"
      case "${FIELDS[$FIDX]}" in
        topic) if [ -n "$CUR_TOPIC" ]; then ask_secret "ntfy topic (hidden; Enter keeps the saved topic)" "$TOPIC" || NAV=back; else ask "ntfy topic (Enter = generate a random private one)" "$TOPIC" || NAV=back; fi; [ "$NAV" = back ] || TOPIC="$REPLY_VAL";;
        auto)
          pl "  ${BOLD}Install new releases automatically?${RST}"
          MODE=single; ITEMS=("On" "Off"); DESCS=("checked once a day, from this repository's GitHub releases" "I update it myself"); CUR=0; [ "$AUTO_UPDATE_SEL" = 0 ] && CUR=1
          run_menu; if [ "$NAV" != back ]; then AUTO_UPDATE_SEL=1; [ "$CUR" = 1 ] && AUTO_UPDATE_SEL=0; fi;;
      esac
      if [ "$NAV" = back ]; then NAV=""; if [ "$FIDX" -gt 0 ]; then FIDX=$((FIDX - 1)); else STEP=3; fi; continue; fi
      if [ "$FIDX" -ge "$FLAST" ]; then STEP=5; else FIDX=$((FIDX + 1)); fi;;
    5) # summary + confirm
      CAN_BACK=1; page; pl "  ${BOLD}Summary${RST}"; pl ""
      pl "  $(printf '%-16s %s' "Delivery" "$(delivery_text)")"
      case ",$NOTIFY," in *,ntfy,*) if [ -n "$TOPIC" ] && weak_topic "$TOPIC"; then pl "  ${BADC}The ntfy topic is easy to guess, and whoever knows it can read your answers.${RST}"; pl "  ${BADC}Go back and use a long one with letters and numbers.${RST}"; fi;; esac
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
run_install || exit $?
# the check page follows by itself, then the control panel; what the installer printed is in install.log
if [ "$INTERACTIVE" = 1 ]; then
  T=""; case ",$NOTIFY," in *",ntfy,"*) T=1;; esac
  PANEL_TOPIC="$T" CHECK_STARTED=1 exec "$HERE/setup.sh" --check "$APP"
fi
