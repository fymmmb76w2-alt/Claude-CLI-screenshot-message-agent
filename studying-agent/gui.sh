#!/bin/bash
# Study Agent GUI: native macOS dialogs, no terminal needed. Started by "Study Agent.app" (or run ./gui.sh).
# Main menu: status, turn on/off, change settings (wizard with Back), update, open folder, uninstall.
# Test hooks: OSASCRIPT (dialog program), INSTALL_CMD, CONTROL_CMD, OPEN_CMD, APP (install folder).
HERE="$(cd "$(dirname "$0")" && pwd)"
APP="${APP:-$HOME/.studying-agent}"
# shellcheck disable=SC1091
. "$HERE/lib.sh"
INSTALL_CMD="${INSTALL_CMD:-$HERE/install.sh}"
CONTROL_CMD="${CONTROL_CMD:-$HERE/control.sh}"
BACK="__BACK__"
umask 077

safe_text() { printf '%s' "$1" | LC_ALL=C tr -d '\000-\010\013-\037\177'; }   # keep newlines and tabs, drop other control characters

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
# ---------- settings ----------
load_settings() {
  CUR_NOTIFY="macos"; CUR_PHONE=""; CUR_WATCH=""; CUR_GUIDE_SRC=""; CUR_TOPIC=""; CUR_CLIP=1; CUR_AU=1
  if [ -f "$APP/config.env" ]; then
    # shellcheck disable=SC1090
    ( . "$APP/config.env"; printf '%s\n' "${NOTIFY:-macos}" "${PHONE:-}" "${WATCH_DIR:-}" "${GUIDE_SRC:-}" "${NTFY_TOPIC:-}" "${CLIPBOARD:-1}" "${AUTO_UPDATE:-1}" ) > "${TMPDIR:-/tmp}/sa_cfg.$$"
    { IFS= read -r CUR_NOTIFY; IFS= read -r CUR_PHONE; IFS= read -r CUR_WATCH; IFS= read -r CUR_GUIDE_SRC; IFS= read -r CUR_TOPIC
      IFS= read -r CUR_CLIP; IFS= read -r CUR_AU; } < "${TMPDIR:-/tmp}/sa_cfg.$$"
    rm -f "${TMPDIR:-/tmp}/sa_cfg.$$"
  fi
}

# ---------- the setup wizard: Back works on every page ----------
KEYS=(macos ntfy imessage clip)
LABELS=("macOS banner (this computer)" "ntfy (phone push)" "iMessage" "Copy to clipboard")

wizard() { # returns 0 after an install attempt, 1 if left through Back/Cancel
  need_claude || return 1
  load_settings
  local step=1 i sel fidx=0 r cur var BACKFLAG=0
  NOTIFY="$CUR_NOTIFY"; WATCH_DIR="$CUR_WATCH"; AUTO="$CUR_AU"; GUIDE=""; PHONE="$CUR_PHONE"; TOPIC="$CUR_TOPIC"
  CLIP="$CUR_CLIP"; SEL="$NOTIFY"; [ "$CLIP" = 1 ] && SEL="$SEL,clip"
  local defaults items choice
  while :; do
    case "$step" in
      1) # delivery
        defaults=""; for ((i = 0; i < 4; i++)); do case ",$SEL," in *",${KEYS[$i]},"*) defaults="${defaults:+$defaults$'\n'}${LABELS[$i]}";; esac; done
        sel="$(ui_list "Step 1 of 5: How should answers be delivered?
(select one or more)" 1 "Back" "Next" "$defaults" "${LABELS[@]}")"
        [ "$sel" = "$BACK" ] && return 1
        r="$sel"; SEL=""; NOTIFY=""; CLIP=0
        for ((i = 0; i < 4; i++)); do
          case "$r" in *"${LABELS[$i]}"*) SEL="${SEL:+$SEL,}${KEYS[$i]}"; if [ "$i" = 3 ]; then CLIP=1; else NOTIFY="${NOTIFY:+$NOTIFY,}${KEYS[$i]}"; fi;; esac
        done
        [ -n "$NOTIFY" ] || NOTIFY=none
        [ -n "$SEL" ] && step=2;;
      2) # folder
        items=(); [ -n "$WATCH_DIR" ] && items+=("Keep current: $(safe "$WATCH_DIR")")
        items+=("Choose in Finder..." "New folder: Study Agent in my home" "Type the path...")
        choice="$(ui_list "Step 2 of 5: Which folder should the agent watch?" 0 "Back" "Next" "${items[0]}" "${items[@]}")"
        if [ "$choice" = "$BACK" ]; then step=1; continue; fi
        case "$choice" in
          "Keep current:"*) ;;
          "Choose in Finder...") r="$(pick_folder "${WATCH_DIR:-}")"; [ -n "$r" ] && WATCH_DIR="$r" || continue;;
          "New folder: "*) WATCH_DIR="$HOME/Study Agent"; mkdir -p "$WATCH_DIR" || { ui_msg "The folder could not be created."; continue; };;
          *) r="$(ui_text "Full path of the folder to watch:" "$WATCH_DIR" 0 "Back" "Next")"
             [ "$r" = "$BACK" ] && continue
             r="${r%/}"; case "$r" in "~"*) r="$HOME${r#\~}";; esac
             [ -d "$r" ] || { ui_msg "This is not an existing folder: $(safe "$r")"; continue; }; WATCH_DIR="$r";;
        esac
        step=3;;
      3) # guide
        items=(); local gp=() g; i=0
        for g in "$HERE"/guides/*_Agent_Guide.md; do
          [ -f "$g" ] || continue
          case "$(basename "$g")" in README.md) continue;; esac
          items+=("$(basename "$g" .md | sed 's/_Agent_Guide//; s/_/ /g')"); gp+=("$g")
        done
        for g in "$APP"/my-guides/*.md; do [ -f "$g" ] && { items+=("My file: $(basename "$g" .md)"); gp+=("$g"); }; done
        items+=("Choose my own file..."); gp+=("own")
        items+=("No guide"); gp+=("")
        defaults="${items[$((${#items[@]} - 1))]}"
        for ((i = 0; i < ${#gp[@]}; i++)); do
          [ -n "$CUR_GUIDE_SRC" ] || break
          if [ "${gp[$i]}" = "$CUR_GUIDE_SRC" ]; then defaults="${items[$i]}"; break; fi
          if [ "$(basename "${gp[$i]:-x}")" = "$(renamed_guide "$HERE/guides" "$(basename "$CUR_GUIDE_SRC")")" ]; then defaults="${items[$i]}"; fi
        done
        choice="$(ui_list "Step 3 of 5: Which tutor guide should the agent load?" 0 "Back" "Next" "$defaults" "${items[@]}")"
        if [ "$choice" = "$BACK" ]; then step=2; continue; fi
        GUIDE=""; for ((i = 0; i < ${#items[@]}; i++)); do [ "${items[$i]}" = "$choice" ] && GUIDE="${gp[$i]}"; done
        if [ "$GUIDE" = own ]; then
          r="$(pick_guide_file)"; [ -n "$r" ] || continue
          if ! r="$(add_own_guide "$r" "$APP")"; then ui_msg "$r"; continue; fi
          GUIDE="$r"; choice="$(basename "$r" .md)"
        fi
        CUR_GUIDE_SRC="$GUIDE"
        GUIDE_NAME="$choice"; fidx=0; step=4;;
      4) # details for the chosen methods
        local -a FV=() FL=() FH=() FR=()   # variable, label, hidden, required
        case ",$NOTIFY," in *",imessage,"*) FV+=(PHONE); FL+=("iMessage recipient (phone number with country code, for example +420123456789):"); FH+=(c); FR+=(1);; esac
        case ",$NOTIFY," in *",ntfy,"*) FV+=(TOPIC); FL+=("ntfy topic (empty = generate a random private one):"); FH+=(1); FR+=(0);; esac
        FV+=(AUTO); FL+=("Install new releases automatically? (checked once a day, from this repository's GitHub releases)"); FH+=(b); FR+=(0)
        if [ "$fidx" -ge "${#FV[@]}" ]; then
          if [ "$BACKFLAG" = 1 ]; then BACKFLAG=0; fidx=$((${#FV[@]} - 1)); else fidx=0; step=5; continue; fi
        fi
        var="${FV[$fidx]}"; cur="${!var}"
        if [ "${FH[$fidx]}" = b ]; then
          r="$(ui_buttons "Step 4 of 5: ${FL[$fidx]}" "Back" "No" "Yes")"
          case "$r" in Yes) AUTO=1; r="";; No) AUTO=0; r="";; *) r="$BACK";; esac
          if [ "$r" != "$BACK" ]; then fidx=$((fidx + 1)); continue; fi
        elif [ "${FH[$fidx]}" = c ]; then
          r="$(ui_buttons "Step 4 of 5: Who gets the answers by iMessage?${cur:+

Now: $cur}" "Back" "Type the number" "Choose from Contacts")"
          case "$r" in
            "Choose from Contacts") if ! r="$(pick_contact)"; then ui_msg "There is no access to Contacts. Allow it under Automation and Contacts in System Settings, or type the number."; open_privacy Privacy_Automation; continue; fi
              [ -n "$r" ] || continue
              valid_phone "$r" || r="$(ui_text "This number has no country code. Add it:" "$r" 0 "Back" "Next")"
              [ "$r" = "$BACK" ] && continue;;
            "Type the number") r="$(ui_text "${FL[$fidx]}" "$cur" 0 "Back" "Next")"; [ "$r" = "$BACK" ] && continue;;
            *) r="$BACK";;
          esac
          if [ "$r" != "$BACK" ]; then r="$(clean_phone "$r")"; valid_phone "$r" || { ui_msg "Enter the number with + and the country code."; continue; }; fi
        else
          r="$(ui_text "Step 4 of 5: ${FL[$fidx]}" "$cur" "${FH[$fidx]}" "Back" "Next")"
        fi
        if [ "$r" = "$BACK" ]; then if [ "$fidx" -gt 0 ]; then fidx=$((fidx - 1)); else step=3; fi; continue; fi
        r="$(printf '%s' "$r" | tr -d '\r\n')"; [ "$var" = PHONE ] && r="${r//[[:space:]]/}"
        if [ "${FR[$fidx]}" = 1 ] && [ -z "$r" ]; then ui_msg "This value is required."; continue; fi
        printf -v "$var" '%s' "$r"; fidx=$((fidx + 1));;
      5) # summary
        r="$(ui_buttons "Step 5 of 5: Summary

Delivery: ${SEL//clip/clipboard}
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

need_claude() { # Claude Code installed and signed in; otherwise a Terminal window does both
  while ! claude_ready; do
    [ "$(ui_buttons "The agent answers with Claude Code, which is not installed or not signed in on this Mac.

A Terminal window installs it and opens the sign-in in your browser. Come back here afterwards." "Cancel" "I am signed in" "Open Terminal")" = "Open Terminal" ] && { open_claude_window; ui_msg "Press OK when the Terminal window says that Claude is ready."; continue; }
    claude_ready && return 0
    [ "$(ui_buttons "Claude is still not signed in." "Quit" "Quit" "Try again")" = "Try again" ] || return 1
  done
}
do_install() {
  local out rc
  case ",$NOTIFY," in *,imessage,*) ;; *) PHONE="";; esac
  out="$(AUTO_UPDATE="$AUTO" NOTIFY="$NOTIFY" NTFY_TOPIC="$TOPIC" CLIPBOARD="$CLIP" CHECK=full CHECK_SHOW=0 \
    "$INSTALL_CMD" "$PHONE" "$WATCH_DIR" "$APP" "$GUIDE" </dev/null 2>&1)"; rc=$?
  if [ "$rc" != 0 ]; then ui_msg "Install failed (exit $rc):

$(safe_text "$out" | tail -n 14 | cut -c1-200)"; return; fi
  show_check
}
show_check() { # waits for the background check, then says what works and what to do about the rest
  local i bad names k v pane b
  ui_msg "macOS now asks for the permissions the agent needs. Choose Allow in every window, including the ones that appear after this one."
  while :; do
    for ((i = 0; i < ${CHECK_WAIT:-150}; i++)); do [ "$(check_value done)" = 1 ] && break; if [ $((i % 5)) = 4 ] && check_waiting; then start_job; fi; sleep 1; done
    load_settings; bad=""; names=""; pane=""
    for k in folder downloads claude clipboard macos ntfy imessage; do
      v="$(check_value "$k")"; [ -n "$v" ] || continue
      if [ "$v" = ok ]; then names="$names
works: $k"; else names="$names
NOT WORKING: $k ($v)"; bad="$bad $k"; fi
    done
    [ "$(check_value done)" = 1 ] || { names="$names
$(if check_waiting; then echo "macOS did not start the background job. Choose Check again."; else echo "The check did not finish. Is a macOS question still open?"; fi)"; bad="$bad unfinished"; }
    if [ -z "$bad" ]; then
      case ",$CUR_NOTIFY," in *,ntfy,*) names="$names

ntfy: subscribe in the phone app to $(safe "$CUR_TOPIC")";; esac
      ui_msg "Installed and running.
$names

A test message was sent. If it did not arrive, allow notifications for Script Editor in System Settings and check the phone number or the ntfy topic."; return
    fi
    case " $bad " in
      *" folder "*|*" downloads "*) if uses_helper; then pane=Privacy_FilesAndFolders; else pane=Privacy_AllFiles; fi;;
      *" imessage "*) pane=Privacy_Automation;; *" macos "*) pane=notifications;; *) pane=Privacy_FilesAndFolders;;
    esac
    b="$(ui_buttons "Installed, but something does not work yet.
$names

In System Settings turn on Study Agent Helper$(uses_helper || echo ' (here: /bin/bash, in Full Disk Access)') for what is missing, then check again. Details: agent.log in the agent folder." "Later" "Open System Settings" "Check again")"
    case "$b" in
      "Check again") ask_again; "$CONTROL_CMD" check "$APP" >/dev/null 2>&1;;
      "Open System Settings") open_privacy "$pane"; ui_msg "Press OK when you have changed it."; "$CONTROL_CMD" check "$APP" >/dev/null 2>&1;;
      *) return;;
    esac
  done
}

# ---------- update, uninstall ----------
update_agent() {
  if updates_by_git; then
    git -C "$HERE" fetch --quiet 2>/dev/null || { ui_msg "Could not reach GitHub (git fetch failed)."; return; }
    local ch; ch="$(git -C "$HERE" diff --stat 'HEAD...@{u}' 2>/dev/null | tail -n 12)"
    if [ -z "$ch" ]; then ui_msg "Already up to date."; return; fi
    [ "$(ui_buttons "These changes would be applied:

$(safe_text "$ch")" "Cancel" "Cancel" "Update")" = Update ] || return
    local out; out="$(UPDATE_YES=1 "$HERE/update.sh" "$APP" </dev/null 2>&1)"; out="$(safe_text "$out" | tail -n 8 | cut -c1-200)"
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
    out="$("$dst/update.sh" "$APP" </dev/null 2>&1)"; out="$(safe_text "$out" | tail -n 8 | cut -c1-200)"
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
  local choice st on items label m p
  while :; do
    if [ -f "$APP/config.env" ]; then
      st="$("$CONTROL_CMD" status "$APP" 2>&1)" && on=1 || on=0
      load_settings; AUL=OFF; [ "$CUR_AU" = 1 ] && AUL=ON
      if [ "$on" = 1 ]; then items=("Turn OFF" "Change settings..." "Check permissions..." "Update..." "Automatic updates: $AUL" "Show agent folder (logs)" "Uninstall..." "Quit"); label="Status: ON (watching for new files)"
      else items=("Turn ON" "Change settings..." "Check permissions..." "Update..." "Automatic updates: $AUL" "Show agent folder (logs)" "Uninstall..." "Quit"); label="Status: OFF (not watching)"; fi
      choice="$(ui_list "$label
Folder: $(safe "$CUR_WATCH")
Delivery: $CUR_NOTIFY$(for p in "$APP"/problem.*; do [ -f "$p" ] && printf '\nProblem: %s' "$(safe "$(cat "$p")")"; done)" 0 "Quit" "Select" "${items[0]}" "${items[@]}")"
    else
      choice="$(ui_list "Study Agent is not set up yet." 0 "Quit" "Select" "Set up the agent..." "Set up the agent..." "Quit")"
    fi
    case "$choice" in
      "Turn OFF") ui_msg "$("$CONTROL_CMD" off "$APP" 2>&1 | tail -n 3)";;
      "Turn ON") ui_msg "$("$CONTROL_CMD" on "$APP" 2>&1 | tail -n 3)";;
      "Change settings..."|"Set up the agent...") wizard;;
      "Check permissions...") if m="$("$CONTROL_CMD" check "$APP" 2>&1)"; then show_check; else ui_msg "$m"; fi;;
      "Update...") UPDATED=0; update_agent; [ "$UPDATED" = 1 ] && return 0;;
      "Automatic updates:"*) if [ "$CUR_AU" = 1 ]; then ui_msg "$("$CONTROL_CMD" autoupdate "$APP" off 2>&1 | tail -n 2)"; else ui_msg "$("$CONTROL_CMD" autoupdate "$APP" on 2>&1 | tail -n 2)"; fi;;
      "Show agent folder (logs)") "$OPEN_CMD" "$APP" 2>/dev/null;;
      "Uninstall...") uninstall_agent;;
      *) return 0;;
    esac
  done
}
main "$@"; exit $?
