#!/bin/bash
# Turn the study agent on or off without uninstalling it.
# usage: control.sh status|on|off [install dir]      (install dir default: the folder of this script, else ~/.studying-agent)
#   off: stops the launchd job and disables it, so it also stays off after logout/reboot. Files and settings are kept.
#   on : enables the job and starts it again; it processes whatever is waiting in the watched folder.
# exit code of "status": 0 = on, 1 = off.
CMD="${1:-status}"
APP="${2:-$(cd "$(dirname "$0")" && pwd)}"
[ -f "$APP/config.env" ] || APP="$HOME/.studying-agent"
[ -f "$APP/config.env" ] || { echo "no installation found (config.env missing in $APP)"; exit 2; }
LABEL=$(sed -n 's/^LABEL=//p' "$APP/config.env" | tr -cd 'A-Za-z0-9._-')
[ -n "$LABEL" ] || { echo "LABEL missing in $APP/config.env"; exit 2; }
LC="${LAUNCHCTL:-launchctl}"
DOMAIN="gui/$(id -u)"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

is_on() { "$LC" print "$DOMAIN/$LABEL" >/dev/null 2>&1; }

case "$CMD" in
  status) if is_on; then echo "ON  (watching, label $LABEL)"; exit 0; else echo "OFF (label $LABEL)"; exit 1; fi;;
  off)
    "$LC" bootout "$DOMAIN/$LABEL" 2>/dev/null
    "$LC" disable "$DOMAIN/$LABEL" 2>/dev/null
    if is_on; then echo "could not stop the agent"; exit 1; fi
    echo "OFF: agent stopped. Turn it on again with: $0 on";;
  on)
    [ -f "$PLIST" ] || { echo "plist missing ($PLIST): run the installer again"; exit 1; }
    "$LC" enable "$DOMAIN/$LABEL" 2>/dev/null
    is_on || "$LC" bootstrap "$DOMAIN" "$PLIST" || { echo "could not start the agent"; exit 1; }
    echo "ON: agent running.";;
  *) echo "usage: $0 status|on|off [install dir]"; exit 2;;
esac
