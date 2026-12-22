#!/bin/bash
# usage: <install dir>/uninstall.sh   (or ./uninstall.sh for the default ~/.studying-agent)
APP="$(cd "$(dirname "$0")" && pwd)"
# only the copy in the project folder (install.sh is next to it) means the default installation; an installed copy never touches another one
[ -f "$APP/config.env" ] || [ ! -f "$APP/install.sh" ] || APP="$HOME/.studying-agent"
[ -f "$APP/config.env" ] || { echo "nothing to remove: no installation in $APP"; exit 1; }
# shellcheck disable=SC1090
LABEL=$(LC_ALL=C sed -n 's/^LABEL=//p' "$APP/config.env" 2>/dev/null | LC_ALL=C tr -cd 'A-Za-z0-9._-')
[ -n "$LABEL" ] || LABEL=com.studying-agent
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
tccutil reset All "com.studying-agent.helper.${LABEL##*.}" >/dev/null 2>&1 # forget the permissions given to the helper
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
launchctl enable "gui/$(id -u)/$LABEL" 2>/dev/null
rm -f "$PLIST"
rm -rf "$APP/config.env" "$APP/process.sh" "$APP/notify.sh" "$APP/send_imessage.applescript" "$APP/notify_macos.applescript" "$APP/guide.md" "$APP/session.id" "$APP/session.sig" "$APP/handled.list" "$APP/VERSION" "$APP/control.sh" "$APP/autoupdate.sh" "$APP/autoupdate.stamp" "$APP/install.log" "$APP/previous" "$APP/check.sh" "$APP/check.request" "$APP/check.result" "$APP"/problem.* "$APP/helper.id" "$APP/Study Agent Helper.app" "$APP/app" "$APP/folders.sh" "$APP/split_pdf.js" "$APP/office_text.pl" "$APP/base_rules.md" "$APP/build" "$APP/folders.seen" "$APP/folders.ready" "$APP/lock" "$APP/stage"
echo "removed $LABEL (logs and your own guides are kept in $APP)"
