#!/bin/bash
# Installs the agent on a real Mac into a temporary folder, with a stand-in for Claude, and lets it answer a file.
# Tests: bash 3.2 syntax, AppleScript/JavaScript, the helper app and its signature, launchd, the permission check, answering, control, uninstall.
set -u
cd "$(dirname "$0")/../studying-agent" || exit 1
[ "$(uname)" = Darwin ] || { echo "run this on a Mac"; exit 1; }
FAILS=0
ok() { if [ "$1" = 0 ]; then echo "ok    $2"; else echo "FAIL  $2"; FAILS=$((FAILS + 1)); fi; }
T="$HOME/.studying-agent-test.$$"; APP="$T/agent"; W="$T/watch"; D="$T/done"; mkdir -p "$APP" "$W" "$D" "$T/bin"
CLIP="$(pbpaste 2>/dev/null)"
cleanup() { [ ! -f "$APP/config.env" ] || [ ! -f "$APP/uninstall.sh" ] || bash "$APP/uninstall.sh" >/dev/null 2>&1; rm -rf "$T"; printf '%s' "$CLIP" | pbcopy 2>/dev/null; }
trap cleanup EXIT
REAL="$HOME/.studying-agent"; real_state() { cat "$REAL/config.env" "$REAL/VERSION" 2>/dev/null; ls "$HOME/Library/LaunchAgents" 2>/dev/null | grep '^com\.studying-agent' | grep -vF "${L:-none}"; } # your own agent
REAL_BEFORE="$(real_state)"
# the release zip is complete, and the published install command downloads a complete agent
V="$(sed -n 's/^## \[\([0-9.]*\)\].*/\1/p' CHANGELOG.md | head -n 1)"
DRY_RUN=1 ./release.sh "$V" > "$T/release.log" 2>&1; ok $? "release zip for $V is complete"; grep 'zip' "$T/release.log"
curl -fsSL "https://raw.githubusercontent.com/fymmmb76w2-alt/Claude-CLI-screenshot-message-agent/main/studying-agent/bootstrap.sh" -o "$T/live.sh" && BOOTSTRAP_ONLY=1 STUDY_AGENT_HOME="$T/live" /bin/bash "$T/live.sh" </dev/null && [ -f "$T/live/app/install.sh" ]; ok $? "the published install command downloads the agent"
cp -R . "$T/code" && cd "$T/code" || exit 1   # work on a copy, your files are not touched

echo "macOS $(sw_vers -productVersion), $(/bin/bash --version | head -n 1)"
for f in *.sh "Study Agent.app/Contents/MacOS/StudyAgent"; do /bin/bash -n "$f"; ok $? "syntax $f"; done
for f in *.applescript; do osacompile -o "$T/x.scpt" "$f"; ok $? "compiles $f"; done
osacompile -l JavaScript -o "$T/x.scpt" pick_contact.js; ok $? "compiles pick_contact.js"

cat > "$T/bin/claude" <<'C'
#!/bin/bash
case "$*" in "auth status") echo '{ "loggedIn": true }';; *input.*) echo '1 - b (ěščř)';; *) echo ok;; esac
C
chmod +x "$T/bin/claude"; export PATH="$T/bin:$PATH"
printf 'DONE_DIR=%q\n' "$D" > "$APP/config.env"
install_agent() { NOTIFY=none CLIPBOARD=1 AUTO_UPDATE=0 CHECK_WAIT=90 HOME="$HOME" /bin/bash ./install.sh "" "$W" "$APP" guides/Econometrics_Agent_Guide.md; }
# lib.sh puts ~/.local/bin first, where a real claude may be: the stand-in has to win
sed -i '' 's#^export PATH="\$HOME/.local/bin:\$PATH#export PATH="$PATH:$HOME/.local/bin#' lib.sh
install_agent; ok $? "install.sh"
H="$APP/Study Agent Helper.app"
grep -q '^RUNNER_KIND=app' "$APP/config.env"; ok $? "the background job uses the helper app"
codesign --verify --strict "$H"; ok $? "helper signature is valid"
[ "$(plutil -extract LSBackgroundOnly xml1 -o - "$H/Contents/Info.plist" | grep -c '<true/>')" = 1 ]; ok $? "helper never takes the focus"
[ "$(sed -n 's/^done=//p' "$APP/check.result" 2>/dev/null)" = 1 ]; ok $? "the check finishes at the first attempt"
for k in folder downloads claude clipboard; do [ "$(sed -n "s/^$k=//p" "$APP/check.result")" = ok ]; ok $? "check in the background job: $k"; done
SIG="$(codesign -dvvv "$H" 2>&1 | grep '^CDHash=')"

echo "1. a or b?" > "$W/Snímek 1.txt"
for ((i = 0; i < 90; i++)); do [ -f "$D/Snímek 1.txt" ] && break; sleep 1; done
[ -f "$D/Snímek 1.txt" ]; ok $? "a new file is answered and moved (after ${i}s)"
[ "$(LANG=en_US.UTF-8 pbpaste)" = '1 - b (ěščř)' ]; ok $? "the answer is on the clipboard, accents intact"
[ "$(codesign -dvvv "$H" 2>&1 | grep '^CDHash=')" = "$SIG" ]; ok $? "helper is unchanged after running"
install_agent >/dev/null; ok $? "second installation"
[ "$(sed -n 's/^done=//p' "$APP/check.result" 2>/dev/null)" = 1 ]; ok $? "the job starts again at once and finishes its check"
[ "$(codesign -dvvv "$H" 2>&1 | grep '^CDHash=')" = "$SIG" ]; ok $? "helper is not rebuilt, permissions stay"
bash "$APP/control.sh" status >/dev/null; ok $? "status ON"
bash "$APP/control.sh" off >/dev/null; bash "$APP/control.sh" status >/dev/null; [ $? = 1 ]; ok $? "turned OFF"
bash "$APP/control.sh" on >/dev/null; bash "$APP/control.sh" status >/dev/null; ok $? "turned ON"
[ "$FAILS" = 0 ] || { echo "--- agent.log"; tail -n 40 "$APP/agent.log"; echo "--- launchd"; cat "$APP"/launchd.* 2>/dev/null | tail -n 20; }
L="$(sed -n 's/^LABEL=//p' "$APP/config.env")"
bash "$APP/uninstall.sh"; [ ! -e "$HOME/Library/LaunchAgents/$L.plist" ] && [ ! -d "$H" ]; ok $? "uninstall"
bash "$APP/uninstall.sh" >/dev/null; [ $? = 1 ]; ok $? "a second uninstall finds nothing"
[ "$(real_state)" = "$REAL_BEFORE" ]; ok $? "your own agent is untouched"
echo; if [ "$FAILS" = 0 ]; then echo "All tests passed."; else echo "$FAILS failed."; exit 1; fi
