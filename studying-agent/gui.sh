#!/bin/bash
# Study Agent GUI: native macOS dialogs, no terminal needed. Started by "Study Agent.app" (or run ./gui.sh).
# Main menu: status, turn on/off, change settings (wizard with Back), update, open folder, uninstall.
# Test hooks: OSASCRIPT (dialog program), INSTALL_CMD, CONTROL_CMD, OPEN_CMD, APP (install folder).
HERE="$(cd "$(dirname "$0")" && pwd)"
APP="${APP:-$HOME/.studying-agent}"
OSA="${OSASCRIPT:-osascript}"
INSTALL_CMD="${INSTALL_CMD:-$HERE/install.sh}"
CONTROL_CMD="${CONTROL_CMD:-$HERE/control.sh}"
OPEN_CMD="${OPEN_CMD:-open}"
REPO="fymmmb76w2-alt/QUIZ.ME"
BACK="__BACK__"
umask 077

safe() { printf '%s' "$1" | LC_ALL=C tr -d '\000-\010\013-\037\177'; }   # keep newlines and tabs, drop other control characters

# ---------- dialog primitives (AppleScript text is fixed; every value goes in through argv) ----------
osa() { # osa "<script>" args...
  local script="$1" line; shift
  local -a eargs=()
  while IFS= read -r line; do eargs+=(-e "$line"); done <<< "$script"
  "$OSA" "${eargs[@]}" "$@" 2>/dev/null
}
ui_msg() { # ui_msg "text" -> shows a message with an OK button
  osa 'on run argv
try
display dialog (item 1 of argv) with title "Study Agent" buttons {"OK"} default button 1
end try
return "ok"
end run' "$1" >/dev/null
}
ui_buttons() { # ui_buttons "text" b1 b2 b3 -> prints the pressed button, or __BACK__ on Esc
  osa 'on run argv
try
set r to display dialog (item 1 of argv) with title "Study Agent" buttons {item 2 of argv, item 3 of argv, item 4 of argv} default button (item 4 of argv)
return button returned of r
on error
return "__BACK__"
end try
end run' "$@"
}
ui_text() { # ui_text "text" "default" hidden(0|1) backlabel nextlabel -> prints the text, or __BACK__
  osa 'on run argv
try
if (item 3 of argv) is "1" then
set r to display dialog (item 1 of argv) with title "Study Agent" default answer (item 2 of argv) with hidden answer buttons {item 4 of argv, item 5 of argv} default button (item 5 of argv)
else
set r to display dialog (item 1 of argv) with title "Study Agent" default answer (item 2 of argv) buttons {item 4 of argv, item 5 of argv} default button (item 5 of argv)
end if
if (button returned of r) is (item 4 of argv) then return "__BACK__"
return text returned of r
on error
return "__BACK__"
end try
end run' "$@"
}
ui_list() { # ui_list "prompt" multi(0|1) cancel-label ok-label "defaults (newline separated)" items... -> selected items, or __BACK__
  osa 'on run argv
set thePrompt to item 1 of argv
set multi to (item 2 of argv) is "1"
set cancelName to item 3 of argv
set okName to item 4 of argv
set theDefaults to paragraphs of (item 5 of argv)
set theItems to items 6 thru -1 of argv
try
set r to choose from list theItems with title "Study Agent" with prompt thePrompt default items theDefaults OK button name okName cancel button name cancelName multiple selections allowed multi empty selection allowed false
on error
return "__BACK__"
end try
if r is false then return "__BACK__"
set AppleScript'"'"'s text item delimiters to linefeed
return r as text
end run' "$@"
}
ui_folder() { # ui_folder "start" -> prints the chosen folder, empty if cancelled
  osa 'on run argv
try
return POSIX path of (choose folder with prompt "Select the folder the agent should watch" default location (POSIX file (item 1 of argv)))
on error
return ""
end try
end run' "$1" | sed 's#/$##'
}

renamed_guide() { # renamed_guide <guides dir> <file name>: the current name of a guide (guides/RENAMES maps old names to new ones)
  local d="$1" b="$2" o n
  if [ -f "$d/$b" ]; then printf '%s' "$b"; return; fi
  while read -r o n; do case "$o" in ""|"#"*) continue;; esac; if [ "$o" = "$b" ] && [ -f "$d/$n" ]; then printf '%s' "$n"; return; fi; done < "$d/RENAMES" 2>/dev/null
  printf '%s' "$b"
}

# ---------- settings ----------
load_settings() {
  CUR_NOTIFY="macos"; CUR_PHONE=""; CUR_WATCH=""; CUR_GUIDE_SRC=""; CUR_TOPIC=""; CUR_TG_TOKEN=""; CUR_TG_CHAT=""; CUR_PO_TOKEN=""; CUR_PO_USER=""; CUR_AU=1
  if [ -f "$APP/config.env" ]; then
    # shellcheck disable=SC1090
    ( . "$APP/config.env"; printf '%s\n' "${NOTIFY:-macos}" "${PHONE:-}" "${WATCH_DIR:-}" "${GUIDE_SRC:-}" "${NTFY_TOPIC:-}" "${TELEGRAM_BOT_TOKEN:-}" "${TELEGRAM_CHAT_ID:-}" "${PUSHOVER_TOKEN:-}" "${PUSHOVER_USER:-}" "${AUTO_UPDATE:-1}" ) > "${TMPDIR:-/tmp}/sa_cfg.$$"
    { IFS= read -r CUR_NOTIFY; IFS= read -r CUR_PHONE; IFS= read -r CUR_WATCH; IFS= read -r CUR_GUIDE_SRC; IFS= read -r CUR_TOPIC
      IFS= read -r CUR_TG_TOKEN; IFS= read -r CUR_TG_CHAT; IFS= read -r CUR_PO_TOKEN; IFS= read -r CUR_PO_USER; IFS= read -r CUR_AU; } < "${TMPDIR:-/tmp}/sa_cfg.$$"
    rm -f "${TMPDIR:-/tmp}/sa_cfg.$$"
  fi
}

# ---------- the setup wizard: Back works on every page ----------
KEYS=(macos ntfy imessage telegram pushover)
LABELS=("macOS banner (this computer)" "ntfy (phone push)" "iMessage" "Telegram bot" "Pushover")

wizard() { # returns 0 after an install attempt, 1 if left through Back/Cancel
  load_settings
  local step=1 i sel fidx=0 r cur var BACKFLAG=0
  NOTIFY="$CUR_NOTIFY"; WATCH_DIR="$CUR_WATCH"; AUTO="$CUR_AU"; GUIDE=""; PHONE="$CUR_PHONE"; TOPIC="$CUR_TOPIC"
  TG_TOKEN="$CUR_TG_TOKEN"; TG_CHAT="$CUR_TG_CHAT"; PO_TOKEN="$CUR_PO_TOKEN"; PO_USER="$CUR_PO_USER"
  local defaults items choice
  while :; do
    case "$step" in
      1) # delivery
        defaults=""; for ((i = 0; i < 5; i++)); do case ",$NOTIFY," in *",${KEYS[$i]},"*) defaults="${defaults:+$defaults$'\n'}${LABELS[$i]}";; esac; done
        sel="$(ui_list "Step 1 of 5: How should answers be delivered?
(select one or more)" 1 "Back" "Next" "$defaults" "${LABELS[@]}")"
        [ "$sel" = "$BACK" ] && return 1
        NOTIFY=""; for ((i = 0; i < 5; i++)); do case "$sel" in *"${LABELS[$i]}"*) NOTIFY="${NOTIFY:+$NOTIFY,}${KEYS[$i]}";; esac; done
        [ -n "$NOTIFY" ] && step=2;;
      2) # folder
        items=(); [ -n "$WATCH_DIR" ] && items+=("Keep current: $(safe "$WATCH_DIR")")
        items+=("Choose in Finder..." "Type the path...")
        choice="$(ui_list "Step 2 of 5: Which folder should the agent watch?" 0 "Back" "Next" "${items[0]}" "${items[@]}")"
        if [ "$choice" = "$BACK" ]; then step=1; continue; fi
        case "$choice" in
          "Keep current:"*) ;;
          "Choose in Finder...") r="$(ui_folder "${WATCH_DIR:-$HOME}")"; [ -n "$r" ] && WATCH_DIR="$r" || continue;;
          *) r="$(ui_text "Full path of the folder to watch:" "$WATCH_DIR" 0 "Back" "Next")"
             [ "$r" = "$BACK" ] && continue
             r="${r%/}"; case "$r" in "~"*) r="$HOME${r#\~}";; esac
             [ -n "$r" ] || continue; WATCH_DIR="$r";;
        esac
        step=3;;
      3) # guide
        items=(); local gp=() g; i=0
        for g in "$HERE"/guides/*_Agent_Guide.md; do
          [ -f "$g" ] || continue
          case "$(basename "$g")" in README.md) continue;; esac
          items+=("$(basename "$g" .md | sed 's/_Agent_Guide//; s/_/ /g')"); gp+=("$g")
        done
        items+=("No guide"); gp+=("")
        defaults="${items[$((${#items[@]} - 1))]}"
        for ((i = 0; i < ${#gp[@]}; i++)); do [ -n "$CUR_GUIDE_SRC" ] && [ "$(basename "${gp[$i]:-x}")" = "$(renamed_guide "$HERE/guides" "$(basename "$CUR_GUIDE_SRC")")" ] && defaults="${items[$i]}"; done
        choice="$(ui_list "Step 3 of 5: Which tutor guide should the agent load?" 0 "Back" "Next" "$defaults" "${items[@]}")"
        if [ "$choice" = "$BACK" ]; then step=2; continue; fi
        GUIDE=""; for ((i = 0; i < ${#items[@]}; i++)); do [ "${items[$i]}" = "$choice" ] && GUIDE="${gp[$i]}"; done
        GUIDE_NAME="$choice"; fidx=0; step=4;;
      4) # details for the chosen methods
        local -a FV=() FL=() FH=() FR=()   # variable, label, hidden, required
        case ",$NOTIFY," in *",imessage,"*) FV+=(PHONE); FL+=("iMessage recipient (phone number with country code):"); FH+=(0); FR+=(1);; esac
        case ",$NOTIFY," in *",ntfy,"*) FV+=(TOPIC); FL+=("ntfy topic (empty = generate a random private one):"); FH+=(1); FR+=(0);; esac
        case ",$NOTIFY," in *",telegram,"*) FV+=(TG_TOKEN TG_CHAT); FL+=("Telegram bot token:" "Telegram chat id:"); FH+=(1 0); FR+=(1 1);; esac
        case ",$NOTIFY," in *",pushover,"*) FV+=(PO_TOKEN PO_USER); FL+=("Pushover application token:" "Pushover user key:"); FH+=(1 1); FR+=(1 1);; esac
        FV+=(AUTO); FL+=("Install new releases automatically? (checked once a day, from this repository's GitHub releases)"); FH+=(b); FR+=(0)
        if [ "$fidx" -ge "${#FV[@]}" ]; then
          if [ "$BACKFLAG" = 1 ]; then BACKFLAG=0; fidx=$((${#FV[@]} - 1)); else fidx=0; step=5; continue; fi
        fi
        var="${FV[$fidx]}"; cur="${!var}"
        if [ "${FH[$fidx]}" = b ]; then
          r="$(ui_buttons "Step 4 of 5: ${FL[$fidx]}" "Back" "No" "Yes")"
          case "$r" in Yes) AUTO=1; r="";; No) AUTO=0; r="";; *) r="$BACK";; esac
          if [ "$r" != "$BACK" ]; then fidx=$((fidx + 1)); continue; fi
        else
          r="$(ui_text "Step 4 of 5: ${FL[$fidx]}" "$cur" "${FH[$fidx]}" "Back" "Next")"
        fi
        if [ "$r" = "$BACK" ]; then if [ "$fidx" -gt 0 ]; then fidx=$((fidx - 1)); else step=3; fi; continue; fi
        r="$(printf '%s' "$r" | tr -d '\r\n')"; [ "$var" = PHONE ] && r="${r//[[:space:]]/}"
        if [ "${FR[$fidx]}" = 1 ] && [ -z "$r" ]; then ui_msg "This value is required."; continue; fi
        printf -v "$var" '%s' "$r"; fidx=$((fidx + 1));;
      5) # summary
        r="$(ui_buttons "Step 5 of 5: Summary

Delivery: $NOTIFY
Automatic updates: $([ "$AUTO" = 1 ] && echo on || echo off)
Folder: $(safe "$WATCH_DIR")
Guide: ${GUIDE_NAME:-No guide}
${PHONE:+iMessage to: $PHONE
}Install folder: $APP" "Back" "Cancel" "Install")"
        case "$r" in
          Install) do_install; return 0;;
          Cancel) return 1;;
          *) BACKFLAG=1; fidx=9999; step=4;;
        esac;;
    esac
  done
}

do_install() {
  local out rc
  out="$(AUTO_UPDATE="$AUTO" NOTIFY="$NOTIFY" NTFY_TOPIC="$TOPIC" TELEGRAM_BOT_TOKEN="$TG_TOKEN" TELEGRAM_CHAT_ID="$TG_CHAT" PUSHOVER_TOKEN="$PO_TOKEN" PUSHOVER_USER="$PO_USER" \
    "$INSTALL_CMD" "$PHONE" "$WATCH_DIR" "$APP" "$GUIDE" </dev/null 2>&1)"; rc=$?
  out="$(safe "$out" | tail -n 14 | cut -c1-200)"
  if [ "$rc" = 0 ]; then ui_msg "Installed and running.

$out"; else ui_msg "Install failed (exit $rc):

$out"; fi
}

# ---------- update, uninstall ----------
is_clone() { # this folder belongs to a git clone of the project (.git is one level up); a downloaded release does not
  { [ -e "$HERE/.git" ] || [ -e "$HERE/../.git" ]; } && git -C "$HERE" ls-files --error-unmatch update.sh >/dev/null 2>&1
}
update_agent() {
  if is_clone; then
    git -C "$HERE" fetch --quiet 2>/dev/null || { ui_msg "Could not reach GitHub (git fetch failed)."; return; }
    local ch; ch="$(git -C "$HERE" diff --stat 'HEAD...@{u}' 2>/dev/null | tail -n 12)"
    if [ -z "$ch" ]; then ui_msg "Already up to date."; return; fi
    [ "$(ui_buttons "These changes would be applied:

$(safe "$ch")" "Cancel" "Cancel" "Update")" = Update ] || return
    local out; out="$(UPDATE_YES=1 "$HERE/update.sh" "$APP" </dev/null 2>&1)"; out="$(safe "$out" | tail -n 8 | cut -c1-200)"
    ui_msg "Update finished. Close and reopen this app to use the new version.

$out"; UPDATED=1
  else
    [ "$(ui_buttons "Download the latest release from GitHub into your Downloads folder and reinstall with your current settings?" "Cancel" "Cancel" "Update")" = Update ] || return
    local tmp dst n=1 out; tmp="$(mktemp -d)"
    if ! curl -fsSL --max-time 120 -o "$tmp/a.zip" "https://github.com/$REPO/releases/latest/download/Study-Agent.zip" || ! unzip -q "$tmp/a.zip" -d "$tmp/x" 2>/dev/null; then
      rm -rf "$tmp"; ui_msg "Download failed. Check the internet connection or download Study-Agent.zip from the repository's Releases page."; return
    fi
    dst="$HOME/Downloads/Study Agent (new)"; while [ -e "$dst" ]; do n=$((n + 1)); dst="$HOME/Downloads/Study Agent (new $n)"; done
    mv "$tmp/x/Study Agent" "$dst" && rm -rf "$tmp"
    xattr -dr com.apple.quarantine "$dst" 2>/dev/null
    out="$("$dst/update.sh" "$APP" </dev/null 2>&1)"; out="$(safe "$out" | tail -n 8 | cut -c1-200)"
    ui_msg "Updated. The new version is in:
$dst

Open Study Agent.app from that folder from now on; you can delete the old folder.

$out"; "$OPEN_CMD" "$dst" 2>/dev/null; UPDATED=1
  fi
}
uninstall_agent() {
  [ "$(ui_buttons "Remove the agent, its launch entry and its settings? Logs stay in $APP." "Cancel" "Cancel" "Uninstall")" = Uninstall ] || return
  local u="$APP/uninstall.sh" out; [ -f "$u" ] || u="$HERE/uninstall.sh"
  out="$(bash "$u" </dev/null 2>&1)"; ui_msg "$(safe "$out" | tail -n 6)"
}

# ---------- main menu (stays open; this is where you come back to change anything) ----------
main() {
  local choice st on items label
  while :; do
    if [ -f "$APP/config.env" ]; then
      st="$("$CONTROL_CMD" status "$APP" 2>&1)" && on=1 || on=0
      load_settings; AUL=OFF; [ "$CUR_AU" = 1 ] && AUL=ON
      if [ "$on" = 1 ]; then items=("Turn OFF" "Change settings..." "Update..." "Automatic updates: $AUL" "Show agent folder (logs)" "Uninstall..." "Quit"); label="Status: ON (watching for new files)"
      else items=("Turn ON" "Change settings..." "Update..." "Automatic updates: $AUL" "Show agent folder (logs)" "Uninstall..." "Quit"); label="Status: OFF (not watching)"; fi
      choice="$(ui_list "$label
Folder: $(safe "$CUR_WATCH")
Delivery: $CUR_NOTIFY" 0 "Quit" "Select" "${items[0]}" "${items[@]}")"
    else
      choice="$(ui_list "Study Agent is not set up yet." 0 "Quit" "Select" "Set up the agent..." "Set up the agent..." "Quit")"
    fi
    case "$choice" in
      "Turn OFF") ui_msg "$("$CONTROL_CMD" off "$APP" 2>&1 | tail -n 3)";;
      "Turn ON") ui_msg "$("$CONTROL_CMD" on "$APP" 2>&1 | tail -n 3)";;
      "Change settings..."|"Set up the agent...") wizard;;
      "Update...") UPDATED=0; update_agent; [ "$UPDATED" = 1 ] && return 0;;
      "Automatic updates:"*) if [ "$CUR_AU" = 1 ]; then ui_msg "$("$CONTROL_CMD" autoupdate "$APP" off 2>&1 | tail -n 2)"; else ui_msg "$("$CONTROL_CMD" autoupdate "$APP" on 2>&1 | tail -n 2)"; fi;;
      "Show agent folder (logs)") "$OPEN_CMD" "$APP" 2>/dev/null;;
      "Uninstall...") uninstall_agent;;
      *) return 0;;
    esac
  done
}
main "$@"; exit $?
