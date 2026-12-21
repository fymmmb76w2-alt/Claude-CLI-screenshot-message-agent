#!/bin/bash
# Interactive setup wizard: coloured menus (keyboard AND mouse clicks), Finder folder picker, then runs install.sh.
# usage: ./setup.sh [install dir (default ~/.studying-agent)]
#        ./setup.sh --control [install dir]   skip the setup and open only the on/off panel
# Keys: up/down (or k/j) or mouse wheel move, Enter/space/click toggles an entry (multi-select), the Continue row or c confirms,
#       a click on an entry in a single-choice menu selects it, q quits.
# Environment: NO_MOUSE=1 keyboard only, SETUP_ASCII=1 plain symbols. Works with bash 3.2 (macOS default).
# Mouse clicks need a terminal with mouse reporting (iTerm2, Terminal.app with View > Allow Mouse Reporting, Ghostty, kitty, ...).

HERE="$(cd "$(dirname "$0")" && pwd)"
ONLY_CONTROL=0; if [ "${1:-}" = "--control" ]; then ONLY_CONTROL=1; shift; fi
APP="${1:-${APP:-$HOME/.studying-agent}}"
INSTALL_CMD="${INSTALL_CMD:-$HERE/install.sh}"
CONTROL_CMD="${CONTROL_CMD:-$HERE/control.sh}"
TTY_IN="${SETUP_TTY:-/dev/tty}"
if [ -r "$TTY_IN" ] && : <"$TTY_IN" 2>/dev/null; then INTERACTIVE=1; exec 3<"$TTY_IN"; else INTERACTIVE=0; exec 3<&0; fi
MOUSE=1; [ "${NO_MOUSE:-}" = 1 ] && MOUSE=0; [ "$INTERACTIVE" = 0 ] && MOUSE=0

safe() { printf '%s' "$1" | LC_ALL=C tr -d '\000-\037\177'; } # strip control characters before printing untrusted text

# ---------- look ----------
if [ "${SETUP_ASCII:-}" = 1 ]; then PTR=">"; ON="(x)"; OFF="( )"; DOT="*"; DOT0="-"; RULE="-"; else PTR="❯"; ON="◉"; OFF="○"; DOT="●"; DOT0="○"; RULE="━"; fi
RST=$'\033[0m'; BOLD=$'\033[1m'; DIM=$'\033[2m'
ACC=$'\033[38;5;75m'; OKC=$'\033[38;5;114m'; SELBG=$'\033[48;5;238m'; BTN=$'\033[48;5;75m\033[38;5;16m\033[1m'
cleanup() { printf '\033[?25h'; [ "$MOUSE" = 1 ] && printf '\033[?1000l\033[?1006l'; }
trap cleanup EXIT
trap 'printf "\n"; exit 130' INT

rule() { local i s=""; for ((i = 0; i < 60; i++)); do s="$s$RULE"; done; printf '%s%s%s\n' "$ACC" "$s" "$RST"; }
step() { # step N "title"
  local i d=""; for ((i = 1; i <= 4; i++)); do if [ "$i" -le "$1" ]; then d="$d$DOT "; else d="$d$DOT0 "; fi; done
  printf '\n  %s%s%s %sStep %s of 4%s  %s%s%s\n' "$ACC" "$d" "$RST" "$DIM" "$1" "$RST" "$BOLD" "$2" "$RST"
}

# ---------- current settings (defaults) ----------
CUR_NOTIFY="macos"; CUR_PHONE=""; CUR_WATCH=""; CUR_GUIDE_SRC=""
CUR_TOPIC=""; CUR_TG_TOKEN=""; CUR_TG_CHAT=""; CUR_PO_TOKEN=""; CUR_PO_USER=""; CUR_AU=0
if [ -f "$APP/config.env" ]; then
  # shellcheck disable=SC1090
  . "$APP/config.env"
  CUR_NOTIFY="${NOTIFY:-imessage}"; CUR_PHONE="${PHONE:-}"; CUR_WATCH="${WATCH_DIR:-}"; CUR_GUIDE_SRC="${GUIDE_SRC:-}"
  CUR_TOPIC="${NTFY_TOPIC:-}"; CUR_TG_TOKEN="${TELEGRAM_BOT_TOKEN:-}"; CUR_TG_CHAT="${TELEGRAM_CHAT_ID:-}"
  CUR_PO_TOKEN="${PUSHOVER_TOKEN:-}"; CUR_PO_USER="${PUSHOVER_USER:-}"; CUR_AU="${AUTO_UPDATE:-0}"
fi

# ---------- menu engine ----------
# set before calling: MODE (single|multi), ITEMS, DESCS (parallel arrays), CHECKED (0/1 per item, multi), CUR (start index)
pad() { printf '%-24s' "$1"; }
draw_menu() {
  local i n=${#ITEMS[@]} mark
  for ((i = 0; i < n; i++)); do
    if [ "$MODE" = multi ]; then if [ "${CHECKED[$i]}" = 1 ]; then mark="${OKC}${ON}${RST}"; else mark="${DIM}${OFF}${RST}"; fi; else mark=""; fi
    if [ "$i" = "$CUR" ]; then
      printf '\033[2K\r%s  %s%s%s%s %s %s%s%s%s%s\033[K%s\n' "$SELBG" "$ACC" "$PTR" "$RST" "$SELBG" "$mark$SELBG" "$BOLD" "$(pad "${ITEMS[$i]}")" "$RST$SELBG$DIM" "${DESCS[$i]}" "" "$RST"
    else
      printf '\033[2K\r    %s %s %s%s%s\n' "" "$mark" "$(pad "${ITEMS[$i]}")" "$DIM" "${DESCS[$i]}$RST"
    fi
  done
  if [ "$MODE" = multi ]; then # the Continue button is the last row of the list: down arrow reaches it, Enter on it continues
    if [ "$CUR" = "$n" ]; then printf '\033[2K\r\n\033[2K\r  %s%s%s  %s  Continue  %s\n' "$ACC" "$PTR" "$RST" "$BTN" "$RST"
    else printf '\033[2K\r\n\033[2K\r     %s  Continue  %s\n' "$SELBG" "$RST"; fi
  fi
}
menu_height() { local h=${#ITEMS[@]}; [ "$MODE" = multi ] && h=$((h + 2)); echo "$h"; }
cursor_row() { # prints the terminal row of the cursor (asked once per menu, right after the first draw)
  local c buf="" rx='\[([0-9]+);[0-9]+$'
  printf '\033[6n' > "$TTY_IN"
  while IFS= read -rsn1 -t 1 c <&3; do buf="$buf$c"; [ "$c" = R ] && break; done
  buf="${buf%R}"; [[ "$buf" =~ $rx ]] && echo "${BASH_REMATCH[1]}"
}
release() { # swallow the mouse-button release that follows a click, so it is not typed into the next prompt
  local c; while IFS= read -rsn1 -t 1 c <&3; do [ "$c" = m ] && break; done
}
run_menu() { # sets CUR (and CHECKED)
  local n=${#ITEMS[@]} key seq b y i h top row mx=$((${#ITEMS[@]} - 1))
  [ "$MODE" = multi ] && mx=$n
  h=$(menu_height)
  if [ "$INTERACTIVE" = 0 ]; then # no terminal: numbered prompt
    for ((i = 0; i < n; i++)); do printf '  %d) %s\n' $((i + 1)) "${ITEMS[$i]}"; done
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
    if [ "$MODE" = multi ]; then printf '  %sClick an entry to toggle it, or use up/down with Enter or space. Choose Continue (or press c) when done.%s\n' "$DIM" "$RST"
    else printf '  %sClick an entry, or use up/down and Enter.%s\n' "$DIM" "$RST"; fi
    printf '\033[?1000h\033[?1006h'
  else
    if [ "$MODE" = multi ]; then printf '  %sUp/down moves, Enter or space toggles, choose Continue (or press c) when done.%s\n' "$DIM" "$RST"
    else printf '  %sUp/down moves, Enter selects.%s\n' "$DIM" "$RST"; fi
  fi
  printf '\033[?25l'; draw_menu
  top=""; if [ "$MOUSE" = 1 ]; then row="$(cursor_row)"; [ -n "$row" ] && top=$((row - h)); fi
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
            "<") # SGR mouse: b;x;y then M (press) or m (release)
              seq=""; while IFS= read -rsn1 -t 1 key <&3; do case "$key" in M|m) break;; *) seq="$seq$key";; esac; done
              b="${seq%%;*}"; y="${seq##*;}"
              case "$b$y" in ""|*[!0-9]*) continue;; esac # terminal input reaches arithmetic below: digits only
              if [ "$key" = M ] && [ -n "$top" ]; then
                case "$b" in
                  64) [ "$CUR" -gt 0 ] && CUR=$((CUR - 1));;
                  65) [ "$CUR" -lt "$mx" ] && CUR=$((CUR + 1));;
                  0)
                    i=$((y - top))
                    if [ "$i" -ge 0 ] && [ "$i" -lt "$n" ]; then
                      CUR=$i
                      if [ "$MODE" = multi ]; then if [ "${CHECKED[$i]}" = 1 ]; then CHECKED[$i]=0; else CHECKED[$i]=1; fi; else release; break; fi
                    elif [ "$MODE" = multi ] && [ "$i" -eq $((n + 1)) ]; then release; break; fi;;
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
      q) printf '\033[?25h\nCancelled.\n'; exit 130;;
      '') # Enter: toggles an entry in a multi-select list, continues on the button; selects in a single-choice list
        if [ "$MODE" = multi ] && [ "$CUR" -lt "$n" ]; then
          if [ "${CHECKED[$CUR]}" = 1 ]; then CHECKED[$CUR]=0; else CHECKED[$CUR]=1; fi
        else break; fi;;
    esac
    printf '\033[%dA' "$h"; draw_menu
  done
  printf '\033[?25h'; [ "$MOUSE" = 1 ] && printf '\033[?1000l\033[?1006l'
  printf '\033[%dA' "$h"; draw_menu # final frame stays on screen
}
ask() { # ask "Prompt" "default" -> REPLY_VAL
  local p="$1" d="$2" v
  if [ -n "$d" ]; then printf '  %s %s[%s]%s: ' "$p" "$DIM" "$d" "$RST"; else printf '  %s: ' "$p"; fi
  IFS= read -r v <&3; REPLY_VAL="${v:-$d}"
}
ask_secret() { # ask_secret "Prompt" "default" -> REPLY_VAL (input hidden; Enter keeps default)
  local p="$1" d="$2" v
  if [ -n "$d" ]; then printf '  %s %s[Enter keeps the saved value]%s: ' "$p" "$DIM" "$RST"; else printf '  %s: ' "$p"; fi
  if [ "$INTERACTIVE" = 1 ]; then IFS= read -rs v <&3; printf '\n'; else IFS= read -r v <&3; fi
  REPLY_VAL="${v:-$d}"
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
  local st
  printf '\n'; rule
  printf '  %sAgent control%s  %s(leave this open and turn the agent off when you are done studying)%s\n' "$BOLD" "$RST" "$DIM" "$RST"
  rule
  while :; do
    if "$CONTROL_CMD" status "$APP" >/dev/null 2>&1; then
      printf '\n  Status: %s%s ON %s  watching for new files\n' "$BTN" "" "$RST"
      ITEMS=("Turn OFF" "Quit, leave it ON"); DESCS=("stop the agent now" "keep it running in the background")
    else
      printf '\n  Status: %s OFF %s  not watching\n' $'\033[48;5;240m\033[38;5;255m\033[1m' "$RST"
      ITEMS=("Turn ON" "Quit, leave it OFF"); DESCS=("start the agent again" "stays stopped, also after reboot")
    fi
    MODE=single; CUR=0; run_menu
    case "${ITEMS[$CUR]}" in
      "Turn OFF") "$CONTROL_CMD" off "$APP";;
      "Turn ON") "$CONTROL_CMD" on "$APP";;
      *) st="$("$CONTROL_CMD" status "$APP" 2>&1)"; printf '  %s\n' "$st"; return 0;;
    esac
  done
}
if [ "$ONLY_CONTROL" = 1 ]; then control_panel; exit 0; fi

printf '\n'; rule
printf '  %s%sStudy agent setup%s\n  %sinstall folder: %s%s\n' "$BOLD" "$ACC" "$RST" "$DIM" "$APP" "$RST"
rule

# ---------- 1. notification delivery ----------
NKEYS=(macos ntfy imessage telegram pushover)
step 1 "How should answers be delivered?"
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
  printf '  Select at least one delivery method.\n'; CUR=0
done

# ---------- 2. folder to watch ----------
step 2 "Which folder should the agent watch?"
MODE=single
ITEMS=("Choose in Finder" "Type the path"); DESCS=("opens a Finder window" "paste or type it")
if [ -n "$CUR_WATCH" ]; then ITEMS=("Keep current" "${ITEMS[@]}"); DESCS=("$(safe "$CUR_WATCH")" "${DESCS[@]}"); fi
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
done
printf '  %sWatching:%s %s\n' "$OKC" "$RST" "$(safe "$WATCH_DIR")"

# ---------- 3. guide ----------
step 3 "Which tutor guide should the agent load?"
MODE=single
ITEMS=(); DESCS=(); GUIDE_PATHS=(); CUR=0; i=0
for g in "$HERE"/guides/*_Agent_Guide.md; do
  [ -f "$g" ] || continue
  ITEMS[$i]="$(basename "$g" .md | sed 's/_Agent_Guide//')"; DESCS[$i]="$(basename "$g")"; GUIDE_PATHS[$i]="$g"
  cur_base="$(basename "$CUR_GUIDE_SRC")"; g_base="$(basename "$g")"
  # same file, or the renamed version of it (guide names start with the course code: <CODE>_<Subject>_Agent_Guide.md)
  if [ -n "$CUR_GUIDE_SRC" ] && { [ "$cur_base" = "$g_base" ] || { [ "${cur_base%%_*}" = "${g_base%%_*}" ] && [ "${cur_base%%_*}" != BusinessValuation ]; }; }; then CUR=$i; fi
  i=$((i + 1))
done
ITEMS[$i]="No guide"; DESCS[$i]="plain answers, no course context"; GUIDE_PATHS[$i]=""
[ -z "$CUR_GUIDE_SRC" ] && [ -f "$APP/config.env" ] && CUR=$i
run_menu
GUIDE="${GUIDE_PATHS[$CUR]}"; GUIDE_NAME="${ITEMS[$CUR]}"

# ---------- 4. details for the chosen methods ----------
step 4 "Delivery details"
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
[ "$NEED" = 0 ] && printf '  %sNothing more to enter for the selected methods.%s\n' "$DIM" "$RST"
printf '\n  %sAutomatic updates%s\n' "$BOLD" "$RST"
MODE=single; ITEMS=("Off" "On"); DESCS=("I update it myself" "install new releases from GitHub, checked once a day"); CUR=0; [ "$CUR_AU" = 1 ] && CUR=1
run_menu; AUTO_UPDATE_SEL=$CUR

# ---------- summary + confirm ----------
printf '\n'; rule
printf '  %sSummary%s\n' "$BOLD" "$RST"
printf '  %-16s %s\n' "Auto updates" "$([ "$AUTO_UPDATE_SEL" = 1 ] && echo on || echo off)" "Delivery" "$NOTIFY" "Folder" "$(safe "$WATCH_DIR")" "Guide" "$GUIDE_NAME" "Install folder" "$(safe "$APP")"
[ -n "$PHONE" ] && printf '  %-16s %s\n' "iMessage to" "$PHONE"
rule
MODE=single; ITEMS=("Install now" "Cancel"); DESCS=("apply these settings" "change nothing"); CUR=0
run_menu
[ "$CUR" = 0 ] || { printf '  Nothing changed.\n'; exit 0; }

AUTO_UPDATE="$AUTO_UPDATE_SEL" NOTIFY="$NOTIFY" NTFY_TOPIC="$TOPIC" TELEGRAM_BOT_TOKEN="$TG_TOKEN" TELEGRAM_CHAT_ID="$TG_CHAT" \
  PUSHOVER_TOKEN="$PO_TOKEN" PUSHOVER_USER="$PO_USER" \
  "$INSTALL_CMD" "$PHONE" "$WATCH_DIR" "$APP" "$GUIDE" || exit $?
[ "$INTERACTIVE" = 1 ] && control_panel
