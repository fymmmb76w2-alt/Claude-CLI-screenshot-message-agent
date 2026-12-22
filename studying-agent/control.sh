#!/bin/bash
# Turn the study agent on or off without uninstalling it.
# usage: control.sh status|on|off [install dir]      (install dir default: the folder of this script, or ~/.studying-agent when run from the project folder)
#   off: stops the launchd job and disables it, so it also stays off after logout/reboot. Files and settings are kept.
#   on : enables the job and starts it again; it processes whatever is waiting in the watched folder.
#   check [install dir] [quiet]: the background job checks every permission now and writes check.result
#   autoupdate <install dir> on|off|status: switch automatic updates (AUTO_UPDATE in config.env); `autoupdate.sh --force` updates right now
# exit code of "status": 0 = on, 1 = off.
CMD="${1:-status}"
APP="${2:-$(cd "$(dirname "$0")" && pwd)}"
[ -f "$APP/config.env" ] || [ ! -f "$APP/install.sh" ] || APP="$HOME/.studying-agent" # only from the project folder, never from another installation
[ -f "$APP/config.env" ] || { echo "no installation found (config.env missing in $APP)"; exit 2; }
# byte-wise (C locale): BSD sed/tr stop with "illegal byte sequence" on a config that contains bytes invalid in UTF-8
LABEL=$(LC_ALL=C sed -n 's/^LABEL=//p' "$APP/config.env" | LC_ALL=C tr -cd 'A-Za-z0-9._-')
[ -n "$LABEL" ] || { echo "config.env in $APP is damaged (no LABEL): run the setup again and choose Install now"; exit 2; }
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
    "$LC" kickstart "$DOMAIN/$LABEL" >/dev/null 2>&1 # macOS may leave the first start pending; no effect if it runs already
    echo "ON: agent running.";;
  check)
    is_on || { echo "the agent is off: turn it on first"; exit 1; }
    rm -f "$APP/check.result"; printf '%s' "${3:-full}" > "$APP/check.request"
    "$LC" kickstart -k "$DOMAIN/$LABEL" >/dev/null 2>&1 || { echo "could not start the check"; exit 1; };;
  autoupdate)
    case "${3:-status}" in
      on|off)
        v=0; [ "${3}" = on ] && v=1
        { LC_ALL=C grep -a -v '^AUTO_UPDATE=' "$APP/config.env"; echo "AUTO_UPDATE=$v"; } > "$APP/.config.tmp" && chmod 600 "$APP/.config.tmp" && mv -f "$APP/.config.tmp" "$APP/config.env"
        [ "$v" = 1 ] && echo "Automatic updates: ON (checked at most once a day)" || echo "Automatic updates: OFF";;
      *) if LC_ALL=C grep -aq '^AUTO_UPDATE=1' "$APP/config.env"; then echo "Automatic updates: ON"; else echo "Automatic updates: OFF"; fi;;
    esac;;
  *) echo "usage: $0 status|on|off|check [install dir]   |   $0 autoupdate <install dir> on|off|status"; exit 2;;
esac
