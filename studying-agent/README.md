# studying-agent

Watches a folder on a Mac. For each new file, Claude answers the questions in it and the answers are sent by iMessage, one message per line (`1 - answer`), 5 seconds apart. Processed files move to your Downloads folder (`~/Downloads`, resolved at runtime; an existing file is never overwritten: a name clash becomes `name 2.png`). Failures move to `.failed/` inside the watched folder.

## Requirements (per Mac)

- macOS, signed into iMessage in the Messages app
- Claude Code CLI installed and logged in (`claude` works in Terminal)
- git (and `gh auth login` or a personal access token if the repository is private)

## Install

```bash
git clone https://github.com/fymmmb76w2-alt/quiz.me.git
cd quiz.me
git checkout claude/funny-pasteur-p7faj7
cd studying-agent
./install.sh "+420XXXXXXXXX" "/full/path/to/watch/folder" "/full/path/to/install/dir"
```

Optional 4th argument: a guide `.md` (e.g. `guides/4EK610_Agent_Guide.md`) read once per launch: the agent primes a Claude session with the guide (at install and at every login, before any file arrives), and each file then forks that primed session, so the guide is not processed again per file.

Arguments are optional; phone and watch folder are prompted if missing, install dir defaults to `~/.studying-agent`. Quote paths; do not backslash-escape them.

## One-time permissions

1. Approve the Automation prompt (allow control of Messages) when the test message is sent.
2. System Settings → Privacy & Security → Full Disk Access → `+` → Cmd+Shift+G → `/bin/bash` → enable.
3. iCloud Drive folders: right-click the folder in Finder → Keep Downloaded.
4. Downloads is privacy-protected as well; the Full Disk Access grant above covers it. If it is not writable the agent logs a warning and moves processed files to `.processed/` in the watched folder instead (created only then). If even that fails, the file name is recorded in `<install dir>/handled.list` and the file is never answered twice; the entry is dropped once the file is gone.

## Verify

```bash
echo "What is the capital of France?" > "/full/path/to/folder/test.txt"
sleep 90; cat <install dir>/agent.log
```

Expected: `processing test.txt`, `done test.txt -> <destination path>`, and one iMessage `1 - Paris`. `test.txt` is now in Downloads.

## Operate

`<install dir>` is the third install argument (default `~/.studying-agent`).

| Task | Command |
|---|---|
| Log | `cat <install dir>/agent.log` |
| launchd errors | `cat <install dir>/launchd.err` |
| Agent state | `launchctl list \| grep studying-agent` |
| Run now | `bash <install dir>/process.sh` |
| Change model | add `MODEL=<model-id>` to `<install dir>/config.env` (default `claude-opus-5-5`; reinstall resets it) |
| Change processed-files folder | add `DONE_DIR="/full/path"` to `<install dir>/config.env` (default `$HOME/Downloads`; reinstall resets it) |
| Reprocess a file | move it back from Downloads (the log line `done <name> -> <path>` shows where it went) into the watched folder |
| Change delay | add `SEND_DELAY=<seconds>` to `<install dir>/config.env` (default 5; reinstall resets it) |
| Update | `./update.sh <install dir>` (pulls, then reinstalls with the stored settings) |
| Which version runs | `cat <install dir>/VERSION`; the log shows `(version …)` on every file |
| Change phone/folder | rerun `./install.sh` with new values |
| Remove | `<install dir>/uninstall.sh` |

## Files

- `install.sh`: writes config, copies scripts to `<install dir>/`, registers the launchd agent (`WatchPaths` plus 60-second polling), sends a test message
- `process.sh`: evaluates new files and sends answers
- `send_imessage.applescript`: sends one iMessage
- `uninstall.sh`: removes agent and config

Config lives in `<install dir>/config.env` (permissions 600). The repository contains no phone numbers or paths.
