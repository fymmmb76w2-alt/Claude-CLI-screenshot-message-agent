# studying-agent

Watches a folder on a Mac. For each new file, Claude answers the questions in it and the answers are sent by iMessage, one message per line (`1 - answer`), 5 seconds apart. Processed files move to your Downloads folder (`~/Downloads`, resolved at runtime; an existing file is never overwritten: a name clash becomes `name 2.png`). Failures move to `.failed/` inside the watched folder.

## Download and open (no terminal)

[![Download Study Agent](https://img.shields.io/badge/Download-Study%20Agent-2ea44f?style=for-the-badge)](https://github.com/fymmmb76w2-alt/QUIZ.ME/releases/latest/download/Study-Agent.zip)

1. Click the button. The browser saves `Study-Agent.zip` in Downloads; Safari unpacks it to `Downloads/Study Agent` (in other browsers double-click the zip).
2. Open the `Study Agent` folder and double-click **Study Agent.app**. The first time, macOS may refuse an app from the internet: right-click it, choose Open, confirm (macOS 15: System Settings, Privacy & Security, Open Anyway).
3. A window opens. Follow the steps; **Back** works on every page.

The same window is the control panel afterwards: open the app again to turn the agent off or on, change any setting (the wizard starts with your current values), update, open the log folder or uninstall. The folder can be moved anywhere (for example Applications) before the first start. Everything below (terminal commands) does the same and stays available.

## Requirements (per Mac)

- macOS, signed into iMessage in the Messages app
- Claude Code CLI installed and logged in, and git. The command below installs both if they are missing; `Study Agent.app` does not, so on a fresh Mac run the command first

## Fresh Mac: one command

```bash
curl -fsSL https://raw.githubusercontent.com/fymmmb76w2-alt/QUIZ.ME/claude/funny-pasteur-p7faj7/studying-agent/bootstrap.sh -o /tmp/study-agent.sh && bash /tmp/study-agent.sh
```

The command installs whatever is missing and waits for each step before the next one:

1. **git:** if it is missing, Apple's installer window opens. Click Install; the script waits until it is done.
2. **Claude Code:** if it is missing or signed out, a second Terminal window opens, installs it and starts the sign-in in your browser. The first window waits, then continues.
3. **Study agent:** it is downloaded to `~/quiz.me` (another folder: put `STUDY_AGENT_DIR="/full/path"` before `bash`) and the setup menu opens.

If something is interrupted, run the same command again; finished steps are skipped. macOS may warn that a pasted command could be malware. The warning is generic for commands that download and run a script, and it is a good habit to check: read [`bootstrap.sh`](bootstrap.sh) first, or use the download button instead.

## Interactive setup in the terminal

```bash
cd quiz.me/studying-agent
git pull origin claude/funny-pasteur-p7faj7
./setup.sh
```

`./install.sh` with no arguments starts the same menu. The menus are coloured and work with the keyboard (up/down, Enter or space, c) **and the mouse**: click an entry to toggle or select it, click the Continue button, scroll with the wheel. Mouse clicks need a terminal with mouse reporting (iTerm2, Ghostty, kitty). Apple's Terminal.app is keyboard only by default (`SETUP_MOUSE=1 ./setup.sh` forces mouse on); the window app `Study Agent.app` has real buttons. If a terminal ever prints codes like `^[[<64;116;24M` when you scroll, run `printf '\033[?1000l\033[?1002l\033[?1003l\033[?1006l'; reset`; `NO_MOUSE=1 ./setup.sh` forces keyboard only and `SETUP_ASCII=1` uses plain symbols. The wizard asks, one step at a time:

1. **Delivery method(s):** macOS banner, ntfy phone push, iMessage, Telegram, Pushover (up/down to move, Enter or space to toggle, then down to Continue and Enter, or press c).
2. **Folder to watch:** choose it in a Finder window, type the path, or keep the current one.
3. **Tutor guide:** pick one of the files in `guides/`, or none.
4. **Details** for the chosen methods (phone number, ntfy topic, bot tokens), then a summary and a confirmation before it installs.

Re-run `./setup.sh` any time to change settings; the current values are the defaults. `./setup.sh <install dir>` targets another install folder (default `~/.studying-agent`). Without a terminal it falls back to numbered prompts.

**Navigation in the terminal setup:** up/down or `k`/`j` move; Enter or space toggles an entry (right arrow also selects in single-choice lists); in the delivery list go down to **Continue** or press `c`. **Back** to the previous page: Backspace, left arrow or `b` (or click the Back row); in a text question type `<` and Enter. `q` quits without installing. Each question is its own page, so going back never loses what you entered earlier.

## Install without the menu

```bash
git clone --branch claude/funny-pasteur-p7faj7 https://github.com/fymmmb76w2-alt/QUIZ.ME.git quiz.me
cd quiz.me
cd studying-agent
./install.sh "+420XXXXXXXXX" "/full/path/to/watch/folder" "/full/path/to/install/dir"
```

Optional 4th argument: a guide `.md` (e.g. `guides/Econometrics_Agent_Guide.md`) read once per launch: the agent primes a Claude session with the guide (at install and at every login, before any file arrives), and each file then forks that primed session, so the guide is not processed again per file.

Arguments are optional; phone and watch folder are prompted if missing, install dir defaults to `~/.studying-agent`. Quote paths; do not backslash-escape them.

## Notifications

Why self-iMessage is silent: the agent sends through Messages.app on the Mac. If the recipient is your own Apple ID or number, the message comes from yourself, so Apple does not raise a notification on your other devices (it arrives, but without a banner or sound). That is why it only works when a friend's Mac sends to your phone. For studying alone, pick another backend.

Backends are chosen with the `NOTIFY` variable (comma separated, default `imessage`, so existing installs behave exactly as before). Every line of the answer is delivered as its own notification, hard-split at 200 characters, on every selected backend. A backend that fails is logged and skipped, the others still deliver (ntfy, Telegram and Pushover retry once).

| Backend | Phone push | Cost | Setup | What leaves the Mac | Notes |
|---|---|---|---|---|---|
| `macos` | no (banner on this Mac only) | free | none, allow Script Editor in System Settings > Notifications | nothing | works offline; you must be at the Mac; long text is truncated in the banner |
| `ntfy` | yes (iOS/Android app) | free | install app, subscribe to the topic | answers go to the ntfy server (public ntfy.sh: topic is the only secret, unencrypted) | no account; public server limits: request burst then roughly 1 per 10 s per IP, plus a daily cap, so very long answers can hit HTTP 429 (logged) |
| `telegram` | yes | free | create bot with @BotFather, get chat id | answers go to Telegram | 4096 chars per message, about 1 message/s per chat |
| `pushover` | yes | one-time 4.99 USD per platform after 30-day trial | account + app token | answers go to Pushover | 10,000 messages/month per app, 1024 chars per message |
| `imessage` | only when sent from another Mac/account | free | Messages signed in | Apple | silent when sending to yourself |
| email to self | yes (Mail push) | free | needs SMTP credentials | answers go via your mail provider | not implemented here: slow, and tokens or app passwords are needed |
| 2nd Apple ID / number | yes | a SIM or Apple ID | sign the Mac into iMessage with ID A and send to ID B | Apple | works with plain `imessage`, no code change: install with the other ID's number or email as the phone |

Recommendation for studying alone: `NOTIFY=ntfy,macos`. ntfy gives a real push on the phone with no account, no cost and no second person, the macOS banner gives an instant local alert, and neither depends on Messages. Telegram is the next best (more setup, but private to your account). Use a self-hosted ntfy server or Telegram if the answers must not pass through a public server.

Install examples (the positional arguments are unchanged; the phone can be `""` when `imessage` is not selected):

```bash
NOTIFY=ntfy,macos ./install.sh "" "/full/path/to/folder" "/full/path/to/install/dir" guides/Econometrics_Agent_Guide.md
NOTIFY=imessage,ntfy ./install.sh "+420XXXXXXXXX" "/full/path/to/folder"
NOTIFY=telegram TELEGRAM_BOT_TOKEN=123:abc TELEGRAM_CHAT_ID=987654 ./install.sh "" "/full/path/to/folder"
NOTIFY=ntfy NTFY_SERVER=https://ntfy.example.org NTFY_TOPIC=my-topic ./install.sh "" "/full/path/to/folder"
```

Settings: `NOTIFY`, `NTFY_TOPIC` (generated as `studying-<12 hex>` from `openssl rand` when ntfy is selected and it is unset; printed at the end of the install), `NTFY_SERVER` (default `https://ntfy.sh`), `NTFY_PRIORITY`, `NTFY_TOKEN`, `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID`, `PUSHOVER_TOKEN`, `PUSHOVER_USER`, `MACOS_SOUND` (e.g. `Glass`), `SEND_DELAY` (iMessage, default 5 s), `NOTIFY_DELAY` (all other backends, default 1 s). They are stored in `<install dir>/config.env` (permissions 600, may contain tokens) and `update.sh` keeps them; to change them, run `NOTIFY=... ./update.sh <install dir>` (values given on the command line win over the stored ones).

After installing with ntfy: install the ntfy app on your phone (App Store / Google Play), tap `+`, subscribe to the printed topic (for a self-hosted server use "Use another server"), and allow notifications. The install then sends a test notification through every enabled backend.

Test any backend at any time (uses the stored config, environment variables override it):

```bash
bash <install dir>/notify.sh "test"                     # all configured backends
NOTIFY=macos bash <install dir>/notify.sh "test"        # banner only
NOTIFY=ntfy bash <install dir>/notify.sh "test"         # ntfy only (also telegram, pushover, imessage)
```

Privacy: on the public ntfy.sh server anyone who knows the topic can read the answers and publish to it, so keep the generated topic secret and do not paste it anywhere. The text of every answer line is sent to the server. A self-hosted ntfy server keeps the text on your own machine (the ntfy.sh upstream is then only used to wake the iOS app). Nothing is sent to ntfy, Telegram or Pushover unless that backend is in `NOTIFY`. Tokens live only in `config.env` and are not printed in the log.

## One-time permissions

1. `imessage` only: approve the Automation prompt (allow control of Messages) when the test message is sent. `macos` only: allow notifications for Script Editor (System Settings > Notifications) after the first test banner.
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
| Change model | add `MODEL=<model-id>` to `<install dir>/config.env` (default `claude-opus-5-5`; kept on reinstall) |
| Change processed-files folder | add `DONE_DIR="/full/path"` to `<install dir>/config.env` (default `$HOME/Downloads`; kept on reinstall) |
| Reprocess a file | move it back from Downloads (the log line `done <name> -> <path>` shows where it went) into the watched folder |
| Change delay | `SEND_DELAY=<seconds>` (iMessage, default 5) or `NOTIFY_DELAY=<seconds>` (other backends, default 1) in `<install dir>/config.env`; or pass it to `update.sh` |
| Change notification backends | `NOTIFY=ntfy,macos ./update.sh <install dir>` (see Notifications) |
| Turn off / on | `<install dir>/control.sh off`, `on`, `status` (off also survives reboot; settings are kept). The setup ends in the control panel; reopen it with `./setup.sh --control [install dir]` |
| Update | `./update.sh <install dir>` (fetches, shows the changed files, asks for confirmation, then reinstalls with the stored settings; `UPDATE_YES=1` skips the question) |
| Limits | `MAX_ANSWER_LINES` (60), `MAX_ANSWER_BYTES` (12000), `MAX_FILE_BYTES` (20000000), `MAX_FILES_PER_RUN` (20), `CLAUDE_TIMEOUT` (300 s) in `<install dir>/config.env` |
| Which version runs | `cat <install dir>/VERSION`; the log shows `(version …)` on every file |
| Change phone/folder | rerun `./install.sh` with new values |
| Remove | `<install dir>/uninstall.sh` |

## Guides and releases

Guides live in `guides/` and are named `<Subject>_Agent_Guide.md` (no course codes); the setup menu lists all of them. Available: `Econometrics` (Gretl GUI steps), `TaxesSocialSecurity` (Czech taxes and social security, 2026), `BusinessValuation`, `FinancialMarketRegulation` (large, needs a 1M-context model such as the default). Naming rules and how to add one: [guides/README.md](guides/README.md).

Releases are tagged `agent-vX.Y.Z` and listed under the repository's Releases page; [CHANGELOG.md](CHANGELOG.md) lists every change. The installed version is in `<install dir>/VERSION` and in the first log line of each run. To install a specific release: `git fetch --tags && git checkout agent-v0.1.0 && ./setup.sh`; to follow the latest: `./update.sh <install dir>`. Maintainers: move the `[Unreleased]` entries of the changelog to a new `[X.Y.Z]` section, commit, push, then `./release.sh X.Y.Z`.

## Automatic updates (on by default, can be switched off)

When on, the agent checks the latest GitHub release once a day (at the end of a run), downloads `Study-Agent.zip`, verifies its SHA-256 against the published `Study-Agent.zip.sha256`, and replaces its own scripts and the loaded guide. It sends a notification ("Study agent updated to X"). Previous scripts stay in `<install dir>/previous/`. A new **major** version (for example 1.x to 2.x) is never installed automatically: you get a notification and update from the app. The installed version is in `<install dir>/VERSION`.

```bash
<install dir>/control.sh autoupdate <install dir> on      # or off, status
<install dir>/autoupdate.sh --check                        # is a newer release available?
<install dir>/autoupdate.sh --force                        # update right now
```

New installs have it on; the setup asks explicitly (Off keeps full manual control), and an install that already stored a choice keeps it. The same switch is a question in the setup (terminal and window) and the item "Automatic updates" in the app's main menu. Not part of auto-update: the app and installer files (`Study Agent.app`, `setup.sh`, `install.sh`); download a new release for those. To roll back, copy the files from `previous/` over the ones in the install folder and set `AUTO_UPDATE=0`.

## Clipboard

Each answer is also copied to the clipboard (`pbcopy`), so you can paste it directly. It is copied before the messages are sent. With several files in one run the clipboard holds the last answer. Turn it off with `CLIPBOARD=0` in `<install dir>/config.env` (or `NOTIFY` stays as is; the clipboard is independent of the delivery method). The answer text is private: anything else you copy replaces it, and clipboard managers may keep a history.

## Control panel

The panel opens by itself when the installation finishes. Open it again at any time:

```bash
./setup.sh --control [install dir]
```

| Entry | What it does |
|---|---|
| Turn OFF / Turn ON | stops or starts the agent; off also survives a reboot |
| Change settings | goes back to the setup with your current choices filled in; press Enter to keep each one, Back on the first page returns to the panel. Nothing changes until you choose Install now, which also turns the agent on |
| Update now | git clone: fetches, lists the changed files and asks before installing. Downloaded folder: gets the latest release, checks its SHA-256 and puts it in `~/Downloads/Study Agent <version>`. Settings are kept, and an agent that is off stays off |
| Quit | closes the panel; the agent stays as it is |

If the agent updated itself and this folder still has older code, Change settings asks you to choose Update now first, so that you do not go back to the old version by accident. The installer's output is in `<install dir>/install.log`.

## Turn the agent on or off

```bash
<install dir>/control.sh status   # ON or OFF
<install dir>/control.sh off      # stop watching; stays off after reboot, settings kept
<install dir>/control.sh on       # start again; waiting files are processed
./setup.sh --control              # control panel
```

## Files

- `gui.sh` and `Study Agent.app`: the graphical interface (native dialogs); the app only starts `gui.sh`
- `autoupdate.sh`: opt-in automatic update from GitHub releases (copied to the install folder)
- `release.sh`: maintainers: tags a release and attaches `Study-Agent.zip`
- `setup.sh`: interactive menu (delivery, Finder folder picker, guide) that calls install.sh
- `install.sh`: writes config, copies scripts to `<install dir>/`, registers the launchd agent (`WatchPaths` plus 60-second polling), sends a test message
- `process.sh`: evaluates new files and sends answers
- `notify.sh`: pluggable notifier (imessage, macos, ntfy, telegram, pushover), also runnable on its own to test
- `send_imessage.applescript`: sends one iMessage
- `notify_macos.applescript`: shows one macOS banner (text and title via argv)
- `control.sh`: turns the agent on or off (`on`, `off`, `status`) without uninstalling; copied to `<install dir>/`
- `update.sh`: fetches, shows the changes, asks, then reinstalls with the stored settings
- `uninstall.sh`: removes agent and config

Config lives in `<install dir>/config.env` (permissions 600). The repository contains no phone numbers or paths.

## Security

See [SECURITY.md](SECURITY.md): threat model, hardening, residual risks.
