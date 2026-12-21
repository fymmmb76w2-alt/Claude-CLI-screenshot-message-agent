#!/bin/bash
# Interactive setup wizard: full-screen pages with coloured menus (keyboard AND mouse clicks), Finder folder picker, then runs install.sh.
# usage: ./setup.sh [install dir (default ~/.studying-agent)]
#        ./setup.sh --control [install dir]   skip the setup and open only the on/off panel
# Keys: up/down (or k/j) or mouse wheel move, Enter/space/click toggles an entry (multi-select), the Continue row or c confirms,
#       a click on an entry in a single-choice menu selects it, q quits.
# Environment: NO_MOUSE=1 keyboard only, SETUP_ASCII=1 plain symbols. Works with bash 3.2 (macOS default).
# Every page is drawn at absolute screen positions after clearing the screen, so nothing can drift or pile up.
# Mouse clicks need a terminal with mouse reporting (iTerm2, Terminal.app with View > Allow Mouse Reporting, Ghostty, kitty, ...).

HERE="$(cd "$(dirname "$0")" && pwd)"
ONLY_CONTROL=0; if [ "${1:-}" = "--control" ]; then ONLY_CONTROL=1; shift; fi
APP="${1:-${APP:-$HOME/.studying-agent}}"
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
pad() { printf '%-24s' "$(clip "$1" 22)"; }
draw_row() { # draw_row index
  local i="$1" n=${#ITEMS[@]} mark d row=$((TOP + $1)) w=$((COLS - 36))
  [ "$w" -lt 8 ] && w=8
  printf '\033[%d;1H\033[2K' "$row"
  if [ "$i" -lt "$n" ]; then
    d="$(clip "${DESCS[$i]}" "$w")"; mark=""
    if [ "$MODE" = multi ]; then if [ "${CHECKED[$i]}" = 1 ]; then mark="${OKC}${ON}${RST} "; else mark="${DIM}${OFF}${RST} "; fi; fi
    if [ "$i" = "$CUR" ]; then printf '%s  %s%s%s%s %s%s%s%s%s%s\033[K%s' "$SELBG" "$ACC" "$PTR" "$RST" "$SELBG" "$mark$SELBG" "$BOLD" "$(pad "${ITEMS[$i]}")" "$RST$SELBG$DIM" "$d" "" "$RST"
    else printf '    %s%s%s%s%s' "$mark" "$(pad "${ITEMS[$i]}")" "$DIM" "$d" "$RST"; fi
  elif [ "$i" -eq $((n + 1)) ]; then # multi-select: the Continue button is the last row of the list
    if [ "$CUR" = "$n" ]; then printf '  %s%s%s  %s  Continue  %s' "$ACC" "$PTR" "$RST" "$BTN" "$RST"; else printf '     %s  Continue  %s' "$SELBG" "$RST"; fi
  fi
}
draw_menu() { local i h; h=$(menu_height); for ((i = 0; i < h; i++)); do draw_row "$i"; done; }
menu_height() { local h=${#ITEMS[@]}; [ "$MODE" = multi ] && h=$((h + 2)); echo "$h"; }
run_menu() { # sets CUR (and CHECKED)
  local n=${#ITEMS[@]} key seq b y i h mx=$((${#ITEMS[@]} - 1)) state prev_state=""
  [ "$MODE" = multi ] && mx=$n
  h=$(menu_height)
  if [ "$FANCY" = 0 ]; then # no usable terminal: numbered prompt
    for ((i = 0; i < n; i++)); do printf '  %d) %s\n' $((i + 1)) "$(clip "${ITEMS[$i]}" 40)"; done
    if [ "$MODE" = multi ]; then
      printf 'Numbers separated by spaces: '; read -r seq <&3
      for ((i = 0; i < n; i++)); do CHECKED[$i]=0; done
      for key in $seq; do [ "$key" -ge 1 ] 2>/dev/null && [ "$key" -le "$n" ] && CHECKED[$((key - 1))]=1; done
    else
      printf 'Number: '; read -r seq <&3; [ "$seq" -ge 1 ] 2>/dev/null && [ "$seq" -le "$n" ] && CUR=$((seq - 1))
    fi
    return 0
  fi
  if [ "$MOUSE" = 1 ]; then
    if [ "$MODE" = multi ]; then pl "  ${DIM}Click an entry or press Enter/space to toggle it; choose Continue (or press c) when done.${RST}"
    else pl "  ${DIM}Click an entry, or use up/down and Enter.${RST}"; fi
  else
    if [ "$MODE" = multi ]; then pl "  ${DIM}Up/down moves, Enter or space toggles, choose Continue (or press c) when done.${RST}"
    else pl "  ${DIM}Up/down moves, Enter selects.${RST}"; fi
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
                    elif [ "$MODE" = multi ] && [ "$i" -eq $((n + 1)) ]; then CUR=$n; release; break; fi;;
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
      q) printf '\033[?25h\033[%d;1H\nCancelled.\n' $((TOP + h)); exit 130;;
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
  draw_menu; printf '\033[%d;1H' $((TOP + h)); ROW=$((TOP + h))   # final frame stays; the cursor goes below it
}
release() { # swallow the mouse-button release that follows a click, so it is not typed into the next prompt
  local c; while IFS= read -rsn1 -t 1 c <&3; do [ "$c" = m ] && break; done
}
ask() { # ask "Prompt" "default" -> REPLY_VAL   (readline editing; a line containing an escape sequence is refused)
  local p="$1" d="$2" v
  while :; do
    tty_cooked
    if [ -n "$d" ]; then printf '  %s %s[%s]%s: ' "$p" "$DIM" "$(clip "$d" $((COLS - 30)))" "$RST"; else printf '  %s: ' "$p"; fi
    if [ "$INTERACTIVE" = 1 ]; then IFS= read -e -r v <&3; else IFS= read -r v <&3; fi
    case "$v" in *$'\033'*) printf '  Arrow keys do not work here: type or paste the value.\n'; continue;; esac
    v="$(safe "$v")"; REPLY_VAL="${v:-$d}"; return 0
  done
}
ask_secret() { # ask_secret "Prompt" "default" -> REPLY_VAL (input hidden; Enter keeps default)
  local p="$1" d="$2" v
  tty_cooked
  if [ -n "$d" ]; then printf '  %s %s[Enter keeps the saved value]%s: ' "$p" "$DIM" "$RST"; else printf '  %s: ' "$p"; fi
  if [ "$INTERACTIVE" = 1 ]; then IFS= read -rs v <&3; printf '\n'; else IFS= read -r v <&3; fi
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

# ---------- agent on/off panel (stays open until you quit) ----------
control_panel() {
  local st rc
  while :; do
    page
    pl "  ${BOLD}Agent control${RST}  ${DIM}(leave this open and turn the agent off when you are done studying)${RST}"
    "$CONTROL_CMD" status "$APP" >/dev/null 2>&1; rc=$?
    if [ "$rc" = 2 ]; then # no installation, or a damaged config.env: say so instead of showing OFF
      pl ""; pl "  $("$CONTROL_CMD" status "$APP" 2>&1 | tail -n 1 | cut -c1-$((COLS - 6)))"
      pl "  Run ./setup.sh again and choose Install now."; return 0
    fi
    if [ "$rc" = 0 ]; then
      pl ""; pl "  Status: ${BTN} ON ${RST}  watching for new files"
      ITEMS=("Turn OFF" "Quit, leave it ON"); DESCS=("stop the agent now" "keep it running in the background")
    else
      pl ""; pl "  Status: "$'\033[48;5;240m\033[38;5;255m\033[1m'" OFF ${RST}  not watching"
      ITEMS=("Turn ON" "Quit, leave it OFF"); DESCS=("start the agent again" "stays stopped, also after reboot")
    fi
    pl ""
    MODE=single; CUR=0; run_menu
    case "${ITEMS[$CUR]}" in
      "Turn OFF") "$CONTROL_CMD" off "$APP";;
      "Turn ON") "$CONTROL_CMD" on "$APP";;
      *) st="$("$CONTROL_CMD" status "$APP" 2>&1)"; printf '  %s\n' "$st"; return 0;;
    esac
    sleep 1
  done
}
if [ "$ONLY_CONTROL" = 1 ]; then control_panel; exit 0; fi

# ---------- 1. notification delivery ----------
NKEYS=(macos ntfy imessage telegram pushover)
page; step 1 "How should answers be delivered?"; pl ""
MODE=multi
ITEMS=("macOS banner" "ntfy phone push" "iMessage" "Telegram bot" "Pushover")
DESCS=("on this computer only" "free app, no account" "to a phone number" "your own bot" "paid app, one-time")
CHECKED=(0 0 0 0 0)
for ((i = 0; i < 5; i++)); do case ",$CUR_NOTIFY," in *",${NKEYS[$i]},"*) CHECKED[$i]=1;; esac; done
CUR=0
while :; do
  run_menu
  NOTIFY=""
  for ((i = 0; i < 5; i++)); do [ "${CHECKED[$i]}" = 1 ] && NOTIFY="${NOTIFY:+$NOTIFY,}${NKEYS[$i]}"; done
  [ -n "$NOTIFY" ] && break
  pl "  Select at least one delivery method."; CUR=0
  page; step 1 "How should answers be delivered?"; pl ""
done

# ---------- 2. folder to watch ----------
page; step 2 "Which folder should the agent watch?"; ctx "Delivery: $NOTIFY"; pl ""
MODE=single
ITEMS=("Choose in Finder" "Type the path"); DESCS=("opens a Finder window" "paste or type it")
if [ -n "$CUR_WATCH" ]; then ITEMS=("Keep current" "${ITEMS[@]}"); DESCS=("$CUR_WATCH" "${DESCS[@]}"); fi
CUR=0; run_menu
WATCH_DIR=""
case "${ITEMS[$CUR]}" in
  "Keep current") WATCH_DIR="$CUR_WATCH";;
  "Choose in Finder")
    printf '  A Finder window is opening...\n'
    WATCH_DIR="$(finder_pick "$CUR_WATCH")"
    [ -n "$WATCH_DIR" ] || printf '  No folder chosen.\n';;
esac
while [ -z "$WATCH_DIR" ]; do
  ask "Full folder path" "$CUR_WATCH"; WATCH_DIR="${REPLY_VAL%/}"
  case "$WATCH_DIR" in "~"*) WATCH_DIR="$HOME${WATCH_DIR#\~}";; esac
  case "$WATCH_DIR" in /*) ;; *) [ -n "$WATCH_DIR" ] && printf '  Enter the full path, starting with /\n'; WATCH_DIR=""; continue;; esac
  [ -d "$WATCH_DIR" ] || { printf '  Not an existing folder: %s\n' "$(clip "$WATCH_DIR" 60)"; WATCH_DIR=""; }
done

# ---------- 3. guide ----------
page; step 3 "Which tutor guide should the agent load?"; ctx "Delivery: $NOTIFY"; ctx "Folder: $WATCH_DIR"; pl ""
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
GUIDE="${GUIDE_PATHS[$CUR]}"; GUIDE_NAME="${ITEMS[$CUR]}"

# ---------- 4. details for the chosen methods, automatic updates ----------
page; step 4 "Delivery details and updates"; ctx "Delivery: $NOTIFY"; ctx "Folder: $WATCH_DIR"; ctx "Guide: $GUIDE_NAME"; pl ""
PHONE=""; TOPIC="$CUR_TOPIC"; TG_TOKEN="$CUR_TG_TOKEN"; TG_CHAT="$CUR_TG_CHAT"; PO_TOKEN="$CUR_PO_TOKEN"; PO_USER="$CUR_PO_USER"
NEED=0
case ",$NOTIFY," in *",imessage,"*) NEED=1; ask "iMessage recipient (phone number with country code)" "$CUR_PHONE"; PHONE="${REPLY_VAL//[[:space:]]/}";; esac
case ",$NOTIFY," in *",ntfy,"*) NEED=1; if [ -n "$CUR_TOPIC" ]; then ask_secret "ntfy topic (hidden; Enter keeps the saved topic)" "$CUR_TOPIC"; else ask "ntfy topic (Enter = generate a random private one)" ""; fi; TOPIC="$REPLY_VAL";; esac
case ",$NOTIFY," in *",telegram,"*) NEED=1
  ask_secret "Telegram bot token" "$CUR_TG_TOKEN"; TG_TOKEN="$REPLY_VAL"
  ask "Telegram chat id" "$CUR_TG_CHAT"; TG_CHAT="$REPLY_VAL";; esac
case ",$NOTIFY," in *",pushover,"*) NEED=1
  ask_secret "Pushover application token" "$CUR_PO_TOKEN"; PO_TOKEN="$REPLY_VAL"
  ask_secret "Pushover user key" "$CUR_PO_USER"; PO_USER="$REPLY_VAL";; esac
[ "$NEED" = 0 ] && pl "  ${DIM}Nothing more to enter for the selected methods.${RST}"
[ "$NEED" = 1 ] && { page; step 4 "Delivery details and updates"; ctx "Delivery: $NOTIFY"; ctx "Folder: $WATCH_DIR"; ctx "Guide: $GUIDE_NAME"; pl ""; }
pl "  ${BOLD}Install new releases automatically?${RST}"
MODE=single; ITEMS=("On" "Off"); DESCS=("checked once a day, from this repository's GitHub releases" "I update it myself"); CUR=0; [ "$CUR_AU" = 0 ] && CUR=1
run_menu; AUTO_UPDATE_SEL=1; [ "$CUR" = 1 ] && AUTO_UPDATE_SEL=0

# ---------- summary + confirm ----------
page; pl "  ${BOLD}Summary${RST}"; pl ""
pl "  $(printf '%-16s %s' "Delivery" "$NOTIFY")"
pl "  $(printf '%-16s %s' "Folder" "$(clip "$WATCH_DIR" $((COLS - 24)))")"
pl "  $(printf '%-16s %s' "Guide" "$GUIDE_NAME")"
[ -n "$PHONE" ] && pl "  $(printf '%-16s %s' "iMessage to" "$PHONE")"
pl "  $(printf '%-16s %s' "Auto updates" "$([ "$AUTO_UPDATE_SEL" = 1 ] && echo on || echo off)")"
pl "  $(printf '%-16s %s' "Install folder" "$(clip "$APP" $((COLS - 24)))")"
pl ""
MODE=single; ITEMS=("Install now" "Cancel"); DESCS=("apply these settings" "change nothing"); CUR=0
run_menu
[ "$CUR" = 0 ] || { printf '  Nothing changed.\n'; exit 0; }

AUTO_UPDATE="$AUTO_UPDATE_SEL" NOTIFY="$NOTIFY" NTFY_TOPIC="$TOPIC" TELEGRAM_BOT_TOKEN="$TG_TOKEN" TELEGRAM_CHAT_ID="$TG_CHAT" \
  PUSHOVER_TOKEN="$PO_TOKEN" PUSHOVER_USER="$PO_USER" \
  "$INSTALL_CMD" "$PHONE" "$WATCH_DIR" "$APP" "$GUIDE" || exit $?
[ "$INTERACTIVE" = 1 ] && { printf '\n  Press Enter to open the on/off panel...'; read -r _ <&3; control_panel; }
