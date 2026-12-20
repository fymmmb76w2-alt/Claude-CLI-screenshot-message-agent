#!/bin/bash
# Interactive setup wizard: menus in the terminal, Finder folder picker, then runs install.sh.
# usage: ./setup.sh [install dir (default ~/.studying-agent)]
# Keys: up/down (or k/j) move, space toggles (multi-select), Enter confirms, q quits.
# Works with bash 3.2 (macOS default). Re-run it any time to change settings; existing values are the defaults.

HERE="$(cd "$(dirname "$0")" && pwd)"
APP="${1:-${APP:-$HOME/.studying-agent}}"
INSTALL_CMD="${INSTALL_CMD:-$HERE/install.sh}"
TTY_IN="${SETUP_TTY:-/dev/tty}"
if [ -r "$TTY_IN" ] && : <"$TTY_IN" 2>/dev/null; then INTERACTIVE=1; exec 3<"$TTY_IN"; else INTERACTIVE=0; exec 3<&0; fi

B=$'\033[1m'; D=$'\033[2m'; R=$'\033[0m'
cleanup() { printf '\033[?25h'; }
trap cleanup EXIT
trap 'printf "\n"; exit 130' INT

# ---------- current settings (defaults) ----------
CUR_NOTIFY="macos"; CUR_PHONE=""; CUR_WATCH=""; CUR_GUIDE_SRC=""
CUR_TOPIC=""; CUR_TG_TOKEN=""; CUR_TG_CHAT=""; CUR_PO_TOKEN=""; CUR_PO_USER=""
if [ -f "$APP/config.env" ]; then
  # shellcheck disable=SC1090
  . "$APP/config.env"
  CUR_NOTIFY="${NOTIFY:-imessage}"; CUR_PHONE="${PHONE:-}"; CUR_WATCH="${WATCH_DIR:-}"; CUR_GUIDE_SRC="${GUIDE_SRC:-}"
  CUR_TOPIC="${NTFY_TOPIC:-}"; CUR_TG_TOKEN="${TELEGRAM_BOT_TOKEN:-}"; CUR_TG_CHAT="${TELEGRAM_CHAT_ID:-}"
  CUR_PO_TOKEN="${PUSHOVER_TOKEN:-}"; CUR_PO_USER="${PUSHOVER_USER:-}"
fi

# ---------- menu engine ----------
# set before calling: MODE (single|multi), TITLE, ITEMS (array), CHECKED (array of 0/1, multi), CUR (start index)
draw_menu() {
  local i mark
  for ((i = 0; i < ${#ITEMS[@]}; i++)); do
    mark=""
    if [ "$MODE" = multi ]; then if [ "${CHECKED[$i]}" = 1 ]; then mark="[x] "; else mark="[ ] "; fi; fi
    if [ "$i" = "$CUR" ]; then printf '\033[2K\r \033[7m> %s%s\033[0m\n' "$mark" "${ITEMS[$i]}"
    else printf '\033[2K\r   %s%s\n' "$mark" "${ITEMS[$i]}"; fi
  done
}
run_menu() {
  local n=${#ITEMS[@]} key seq i
  printf '\n%s%s%s\n' "$B" "$TITLE" "$R"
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
  if [ "$MODE" = multi ]; then printf '%s up/down move, space toggles, Enter confirms%s\n' "$D" "$R"
  else printf '%s up/down move, Enter selects%s\n' "$D" "$R"; fi
  printf '\033[?25l'; draw_menu
  while :; do
    IFS= read -rsn1 key <&3 || { printf '\033[?25h'; exit 1; }
    case "$key" in
      $'\033') read -rsn2 -t 1 seq <&3
        case "$seq" in '[A') [ "$CUR" -gt 0 ] && CUR=$((CUR - 1));; '[B') [ "$CUR" -lt $((n - 1)) ] && CUR=$((CUR + 1));; esac;;
      k) [ "$CUR" -gt 0 ] && CUR=$((CUR - 1));;
      j) [ "$CUR" -lt $((n - 1)) ] && CUR=$((CUR + 1));;
      ' ') if [ "$MODE" = multi ]; then if [ "${CHECKED[$CUR]}" = 1 ]; then CHECKED[$CUR]=0; else CHECKED[$CUR]=1; fi; fi;;
      q) printf '\033[?25h\nCancelled.\n'; exit 130;;
      '') break;;
    esac
    printf '\033[%dA' "$n"; draw_menu
  done
  printf '\033[?25h'
}
ask() { # ask "Prompt" "default" -> REPLY_VAL
  local p="$1" d="$2" v
  if [ -n "$d" ]; then printf '%s [%s]: ' "$p" "$d"; else printf '%s: ' "$p"; fi
  IFS= read -r v <&3; REPLY_VAL="${v:-$d}"
}
ask_secret() { # ask_secret "Prompt" "default" -> REPLY_VAL (input hidden; Enter keeps default)
  local p="$1" d="$2" v
  if [ -n "$d" ]; then printf '%s [Enter keeps the saved value]: ' "$p"; else printf '%s: ' "$p"; fi
  if [ "$INTERACTIVE" = 1 ]; then IFS= read -rs v <&3; printf '\n'; else IFS= read -r v <&3; fi
  REPLY_VAL="${v:-$d}"
}
finder_pick() { # prints the chosen folder (no trailing slash) or nothing if cancelled
  [ "$(uname)" = Darwin ] || return 0
  local start="$1" loc=""
  [ -d "$start" ] || start="$HOME/Library/Mobile Documents/com~apple~CloudDocs"
  [ -d "$start" ] || start="$HOME"
  loc=" default location (POSIX file \"$start\")"
  osascript -e 'try' -e "POSIX path of (choose folder with prompt \"Select the folder the agent should watch\"$loc)" -e 'end try' 2>/dev/null | sed 's#/$##'
}

printf '%sStudy agent setup%s   (install folder: %s)\n' "$B" "$R" "$APP"

# ---------- 1. notification delivery ----------
NKEYS=(macos ntfy imessage telegram pushover)
MODE=multi; TITLE="1/4  How should answers be delivered?"
ITEMS=("macOS banner on this computer" "Phone push via ntfy (free app, no account)" "iMessage" "Telegram bot" "Pushover")
CHECKED=(0 0 0 0 0)
for ((i = 0; i < 5; i++)); do case ",$CUR_NOTIFY," in *",${NKEYS[$i]},"*) CHECKED[$i]=1;; esac; done
CUR=0
while :; do
  run_menu
  NOTIFY=""
  for ((i = 0; i < 5; i++)); do [ "${CHECKED[$i]}" = 1 ] && NOTIFY="${NOTIFY:+$NOTIFY,}${NKEYS[$i]}"; done
  [ -n "$NOTIFY" ] && break
  printf 'Select at least one delivery method.\n'; CUR=0
done
printf 'Selected: %s\n' "$NOTIFY"

# ---------- 2. folder to watch ----------
MODE=single; TITLE="2/4  Which folder should the agent watch?"
ITEMS=("Choose in Finder" "Type the path")
[ -n "$CUR_WATCH" ] && ITEMS=("Keep current: $CUR_WATCH" "${ITEMS[@]}")
CUR=0; run_menu
WATCH_DIR=""
case "${ITEMS[$CUR]}" in
  Keep\ current:*) WATCH_DIR="$CUR_WATCH";;
  "Choose in Finder")
    printf 'A Finder window is opening...\n'
    WATCH_DIR="$(finder_pick "$CUR_WATCH")"
    [ -n "$WATCH_DIR" ] || printf 'No folder chosen.\n';;
esac
while [ -z "$WATCH_DIR" ]; do
  ask "Full folder path" "$CUR_WATCH"; WATCH_DIR="${REPLY_VAL%/}"
  case "$WATCH_DIR" in "~"*) WATCH_DIR="$HOME${WATCH_DIR#\~}";; esac
done
printf 'Watching: %s\n' "$WATCH_DIR"

# ---------- 3. guide ----------
MODE=single; TITLE="3/4  Which tutor guide should the agent load?"
ITEMS=(); GUIDE_PATHS=(); CUR=0; i=0
for g in "$HERE"/guides/*.md; do
  [ -f "$g" ] || continue
  ITEMS[$i]="$(basename "$g")"; GUIDE_PATHS[$i]="$g"
  [ "$(basename "$CUR_GUIDE_SRC")" = "$(basename "$g")" ] && CUR=$i
  i=$((i + 1))
done
ITEMS[$i]="No guide"; GUIDE_PATHS[$i]=""
[ -z "$CUR_GUIDE_SRC" ] && [ -f "$APP/config.env" ] && CUR=$i
run_menu
GUIDE="${GUIDE_PATHS[$CUR]}"
printf 'Guide: %s\n' "${ITEMS[$CUR]}"

# ---------- 4. credentials for the chosen methods ----------
printf '\n%s4/4  Delivery details%s\n' "$B" "$R"
PHONE=""; TOPIC="$CUR_TOPIC"; TG_TOKEN="$CUR_TG_TOKEN"; TG_CHAT="$CUR_TG_CHAT"; PO_TOKEN="$CUR_PO_TOKEN"; PO_USER="$CUR_PO_USER"
case ",$NOTIFY," in *",imessage,"*) ask "iMessage recipient (phone number with country code)" "$CUR_PHONE"; PHONE="${REPLY_VAL//[[:space:]]/}";; esac
case ",$NOTIFY," in *",ntfy,"*) ask "ntfy topic (Enter = generate a random private one)" "$CUR_TOPIC"; TOPIC="$REPLY_VAL";; esac
case ",$NOTIFY," in *",telegram,"*)
  ask_secret "Telegram bot token" "$CUR_TG_TOKEN"; TG_TOKEN="$REPLY_VAL"
  ask "Telegram chat id" "$CUR_TG_CHAT"; TG_CHAT="$REPLY_VAL";; esac
case ",$NOTIFY," in *",pushover,"*)
  ask_secret "Pushover application token" "$CUR_PO_TOKEN"; PO_TOKEN="$REPLY_VAL"
  ask_secret "Pushover user key" "$CUR_PO_USER"; PO_USER="$REPLY_VAL";; esac

# ---------- summary ----------
printf '\n%sSummary%s\n  Delivery:  %s\n  Folder:    %s\n  Guide:     %s\n  Install folder: %s\n' "$B" "$R" "$NOTIFY" "$WATCH_DIR" "${ITEMS[$CUR]}" "$APP"
[ -n "$PHONE" ] && printf '  iMessage:  %s\n' "$PHONE"
ask "Install now? (y/n)" "y"
case "$REPLY_VAL" in y|Y|yes|YES) ;; *) printf 'Nothing changed.\n'; exit 0;; esac

NOTIFY="$NOTIFY" NTFY_TOPIC="$TOPIC" TELEGRAM_BOT_TOKEN="$TG_TOKEN" TELEGRAM_CHAT_ID="$TG_CHAT" \
  PUSHOVER_TOKEN="$PO_TOKEN" PUSHOVER_USER="$PO_USER" \
  "$INSTALL_CMD" "$PHONE" "$WATCH_DIR" "$APP" "$GUIDE"
