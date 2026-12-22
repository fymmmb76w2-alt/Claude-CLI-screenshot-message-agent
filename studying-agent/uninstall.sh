#!/bin/bash
# usage: <install dir>/uninstall.sh   (or ./uninstall.sh for the default ~/.studying-agent)
APP="$(cd "$(dirname "$0")" && pwd)"
[ -f "$APP/config.env" ] || APP="$HOME/.studying-agent"
# shellcheck disable=SC1090
LABEL=$(LC_ALL=C sed -n 's/^LABEL=//p' "$APP/config.env" 2>/dev/null | LC_ALL=C tr -cd 'A-Za-z0-9._-')
[ -n "$LABEL" ] || LABEL=com.studying-agent
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
launchctl enable "gui/$(id -u)/$LABEL" 2>/dev/null
rm -f "$PLIST"
rm -rf "$APP/config.env" "$APP/process.sh" "$APP/notify.sh" "$APP/send_imessage.applescript" "$APP/notify_macos.applescript" "$APP/guide.md" "$APP/session.id" "$APP/session.sig" "$APP/handled.list" "$APP/VERSION" "$APP/control.sh" "$APP/autoupdate.sh" "$APP/autoupdate.stamp" "$APP/install.log" "$APP/previous" "$APP/lock" "$APP/stage"
echo "removed $LABEL (logs kept in $APP)"
