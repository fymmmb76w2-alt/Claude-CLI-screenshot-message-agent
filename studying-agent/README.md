# studying-agent

Watches a folder on a Mac. For each new file, Claude answers the questions in it and the answers are delivered line by line: as a macOS banner, a phone push (ntfy) or iMessage, and on the clipboard. Processed files move to your Downloads folder (`~/Downloads`, resolved at runtime; an existing file is never overwritten: a name clash becomes `name 2.png`). Failures move to `.failed/` inside the watched folder.

## Download and open (no terminal)

[![Download Study Agent](https://img.shields.io/badge/Download-Study%20Agent-2ea44f?style=for-the-badge)](https://github.com/fymmmb76w2-alt/Claude-CLI-screenshot-message-agent/releases/latest/download/Study-Agent.zip)

1. Click the button. The browser saves `Study-Agent.zip` in Downloads; Safari unpacks it to `Downloads/Study Agent` (in other browsers double-click the zip).
2. Open the `Study Agent` folder and double-click **Study Agent.app**. The first time, macOS may refuse an app from the internet: right-click it, choose Open, confirm (macOS 15: System Settings, Privacy & Security, Open Anyway).
3. A window opens. Follow the steps; **Back** works on every page.

The same window is the control panel afterwards: open the app again to turn the agent off or on, change any setting (the wizard starts with your current values), update, open the log folder or uninstall. The folder can be moved anywhere (for example Applications) before the first start. Everything below (terminal commands) does the same and stays available.

## Install with one command

```bash
curl -fsSL https://raw.githubusercontent.com/fymmmb76w2-alt/Claude-CLI-screenshot-message-agent/main/studying-agent/bootstrap.sh -o /tmp/study-agent.sh && bash /tmp/study-agent.sh
```

Needs a Mac and a Claude account, nothing else: no git, no administrator password, nothing to adjust in the command. The next thing you see is the setup. It is also the way to repair or reinstall: settings are kept.

macOS may warn that a pasted command could be malware. The warning is generic for commands that download and run a script. Checking is a good habit: read [`bootstrap.sh`](bootstrap.sh) first, or use the download button above.

What the setup asks, one page at a time:

| Page | What happens |
|---|---|
| Claude (only if needed) | A second Terminal window installs Claude Code and opens the sign-in in your browser. The setup continues by itself when you are signed in |
| 1. Delivery | Toggles (green dot = on): macOS banner, ntfy phone push, iMessage, copy to clipboard. The clipboard alone is enough |
| 2. Folder | Choose it in a Finder window, create `~/Study Agent`, type a path, or keep the current one |
| 3. Guide | One of the guides in `guides/`, **your own Markdown or text file** from a Finder window, or none |
| 4. Details | iMessage: pick the number **from your contacts** or type it. ntfy: the topic. Then automatic updates on or off, and a summary |
| 5. Permissions and test | macOS shows its questions now; choose Allow in each. The page shows live what works, sends a test message, and explains every point that does not work, with a button to the right System Settings page |

Then the control panel opens (see below).

**Keys:** up/down or `k`/`j` move; Enter or space toggles an entry (right arrow also selects in single-choice lists); in the delivery list go down to **Continue** or press `c`. **Back:** Backspace, left arrow or `b` (or click the Back row); in a text question type `<` and Enter. `q` quits. Mouse clicks work in terminals with mouse reporting (iTerm2, Ghostty, kitty); Apple's Terminal is keyboard only unless you set `SETUP_MOUSE=1`.

**Colours** follow the background of your terminal, light or dark. If it cannot be detected, the setup uses only bold and inverted text. Force it with `SETUP_THEME=light`, `dark` or `plain`; `SETUP_ASCII=1` uses plain symbols.

**From a git clone** (developers): `./setup.sh` in this folder starts the same setup. `./setup.sh <install dir>` targets another install folder (default `~/.studying-agent`).

## Install without the menu

```bash
git clone https://github.com/fymmmb76w2-alt/Claude-CLI-screenshot-message-agent.git
cd Claude-CLI-screenshot-message-agent
cd studying-agent
./install.sh "+420XXXXXXXXX" "/full/path/to/watch/folder" "/full/path/to/install/dir"
```

Optional 4th argument: a guide `.md` (e.g. `guides/Econometrics_Agent_Guide.md`) read once per launch: the agent primes a Claude session with the guide (at install and at every login, before any file arrives), and each file then forks that primed session, so the guide is not processed again per file.

Arguments are optional; phone and watch folder are prompted if missing, install dir defaults to `~/.studying-agent`. Quote paths; do not backslash-escape them.

## Notifications

Why self-iMessage is silent: the agent sends through Messages.app on the Mac. If the recipient is your own Apple ID or number, the message comes from yourself, so Apple does not raise a notification on your other devices (it arrives, but without a banner or sound). That is why it only works when a friend's Mac sends to your phone. For studying alone, pick another backend.

Backends are chosen with the `NOTIFY` variable (comma separated, default `imessage`, so existing installs behave exactly as before). Every line of the answer is delivered as its own notification, hard-split at 200 characters, on every selected backend. A backend that fails is logged and skipped, the others still deliver (ntfy retries once).

| Backend | Phone push | Cost | Setup | What leaves the Mac | Notes |
|---|---|---|---|---|---|
| `macos` | no (banner on this Mac only) | free | none, allow Script Editor in System Settings > Notifications | nothing | works offline; you must be at the Mac; long text is truncated in the banner |
| `ntfy` | yes (iOS/Android app) | free | install app, subscribe to the topic | answers go to the ntfy server (public ntfy.sh: topic is the only secret, unencrypted) | no account; public server limits: request burst then roughly 1 per 10 s per IP, plus a daily cap, so very long answers can hit HTTP 429 (logged) |
| `imessage` | only when sent from another Mac/account | free | Messages signed in | Apple | silent when sending to yourself |
| email to self | yes (Mail push) | free | needs SMTP credentials | answers go via your mail provider | not implemented here: slow, and tokens or app passwords are needed |
| 2nd Apple ID / number | yes | a SIM or Apple ID | sign the Mac into iMessage with ID A and send to ID B | Apple | works with plain `imessage`, no code change: install with the other ID's number or email as the phone |

Recommendation for studying alone: `NOTIFY=ntfy,macos`. ntfy gives a real push on the phone with no account, no cost and no second person, the macOS banner gives an instant local alert, and neither depends on Messages.  Use a self-hosted ntfy server if the answers must not pass through a public server.

Install examples (the positional arguments are unchanged; the phone can be `""` when `imessage` is not selected):

```bash
NOTIFY=ntfy,macos ./install.sh "" "/full/path/to/folder" "/full/path/to/install/dir" guides/Econometrics_Agent_Guide.md
NOTIFY=imessage,ntfy ./install.sh "+420XXXXXXXXX" "/full/path/to/folder"
NOTIFY=none ./install.sh "" "/full/path/to/folder"      # clipboard only
NOTIFY=ntfy NTFY_SERVER=https://ntfy.example.org NTFY_TOPIC=my-topic ./install.sh "" "/full/path/to/folder"
```

Settings: `NOTIFY`, `NTFY_TOPIC` (generated as `studying-<12 hex>` from `openssl rand` when ntfy is selected and it is unset; printed at the end of the install), `NTFY_SERVER` (default `https://ntfy.sh`), `NTFY_PRIORITY`, `NTFY_TOKEN`, `MACOS_SOUND` (e.g. `Glass`), `SEND_DELAY` (iMessage, default 5 s), `NOTIFY_DELAY` (all other backends, default 1 s). They are stored in `<install dir>/config.env` (permissions 600, may contain tokens) and `update.sh` keeps them; to change them, run `NOTIFY=... ./update.sh <install dir>` (values given on the command line win over the stored ones).

After installing with ntfy: install the ntfy app on your phone (App Store / Google Play), tap `+`, subscribe to the printed topic (for a self-hosted server use "Use another server"), and allow notifications. The install then sends a test notification through every enabled backend.

Test any backend at any time (uses the stored config, environment variables override it):

```bash
bash <install dir>/notify.sh "test"                     # all configured backends
NOTIFY=macos bash <install dir>/notify.sh "test"        # banner only
NOTIFY=ntfy bash <install dir>/notify.sh "test"         # ntfy only (also imessage)
```

Privacy: on the public ntfy.sh server anyone who knows the topic can read the answers and publish to it, so keep the generated topic secret and do not paste it anywhere. The text of every answer line is sent to the server. A self-hosted ntfy server keeps the text on your own machine (the ntfy.sh upstream is then only used to wake the iOS app). Nothing is sent to ntfy unless it is in `NOTIFY`. Tokens live only in `config.env` and are not printed in the log.

## Permissions

Everything is asked for on the last page of the setup, by the same background job that will do the work. **Check permissions** in the control panel (or `./setup.sh --check`) repeats it at any time.

| macOS asks | Why | Where to change it later (System Settings > Privacy & Security) |
|---|---|---|
| Study Agent Helper: files in Desktop, Documents, Downloads or iCloud Drive | read new files, move finished ones to Downloads | Files and Folders |
| Study Agent Helper: control Messages | iMessage delivery | Automation |
| Terminal: Contacts | only if you pick the number from your contacts | Contacts, Automation |
| Notifications | macOS banner; allow them for Script Editor | Notifications (in the main list) |

**Why there is a helper app.** macOS gives file permissions to the program that a background job starts. For a shell script that program is `/bin/bash`; macOS never asks about it, access just fails, and the only cure is Full Disk Access for every bash script on the Mac. So the installer builds `Study Agent Helper.app` in the install folder with Apple's own tools (`osacompile`, `codesign`); it only starts `process.sh`, has no Dock icon, and gets the normal questions. It is built once, because a rebuilt app would lose its permissions.

**If macOS keeps blocking the folder:** choose Use Full Disk Access on the check page. It opens the right page and shows the helper in Finder, ready to drag into the list. Starting `/bin/bash` directly is the last resort and needs Full Disk Access for bash.

macOS also shows "Background Items Added" once after the installation; that is the agent.

**Nothing fails silently afterwards.** If access to the folder is lost, or an answer cannot be delivered, you get one banner and the control panel shows the problem until it is solved. A file that could not be answered is announced and moved to `.failed`. If Downloads is not writable, finished files go to `.processed/` in the watched folder.

For iCloud Drive folders: right-click the folder in Finder and choose Keep Downloaded.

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

**Your own guide** does not have to be in the repository: choose **Choose my own file** in the setup. The file is copied to `<install dir>/my-guides/`, stays on your Mac, is never replaced by an update, and is kept when you uninstall. After editing the original, choose it again.

Releases are tagged `agent-vX.Y.Z` and listed under the repository's Releases page; [CHANGELOG.md](CHANGELOG.md) lists every change. The installed version is in `<install dir>/VERSION` and in the first log line of each run. To install a specific release: `git fetch --tags && git checkout agent-v0.1.0 && ./setup.sh`; to follow the latest: `./update.sh <install dir>`. Maintainers: move the `[Unreleased]` entries of the changelog to a new `[X.Y.Z]` section, commit, push, then `./release.sh X.Y.Z`.

## Make a guide from a folder

Drop a **folder** with your course material into the watched folder. The agent reads every file in it, also in subfolders, and saves one guide in Downloads. A folder `daně a pojistné 2026` becomes `DaněAPojistné2026_Agent_Guide.md`.

1. Drop the folder. The agent starts when nothing in it has changed for 45 seconds, so a copy or an iCloud sync can finish; with the 60-second schedule this takes up to two minutes.
2. You get one message when it starts and one when the guide is finished. The folder is then moved to Downloads too.
3. To use the guide: control panel > **Change settings** > step 3, **Guide**. It is in the list under its name.

**Prepare the folder, so that nothing is in the guide twice:**

- **One version of each lecture.** Prefer the PDF: charts and pictures are read only from a PDF.
- **PDF and PowerPoint of the same lecture:** give them the same name and keep them in the same subfolder (`lecture 1.pdf`, `lecture 1.pptx`). The agent then uses the PDF, and from the PowerPoint file only the speaker notes. The same holds for Word, Keynote and Pages files next to their PDF.
- **Two different documents need different names.** The same name means the same content, so an older PDF next to a newer PowerPoint file would win.
- **Leave out** older versions, exports of single chapters and your own summary of the same slides. The agent recognizes identical files and identical texts under any name, but not the same topic in other words.

Skipped duplicates are listed at the end of the guide.

**What is in the guide:** the title, the answer rules (always the text of [`base_rules.md`](base_rules.md)), five model answers for the course, and the knowledge base: one section per file. Files that could not be used are listed at the end with the reason. **Check the guide before you rely on it**: it is an automatic summary. The material is the only source; a calculation in it that is wrong by its own numbers is marked `(!)`.

| Read | Not read |
|---|---|
| PDF, Word (`docx`, `doc`), `odt`, `rtf`, PowerPoint (`pptx`), Excel (`xlsx`), text, Markdown, CSV, HTML, images (PNG, JPEG, HEIC, ...) | Keynote, Pages, Numbers, `ppt`, `xls`: export them as PDF. PDFs with a password, video, audio |

Without a PDF of the same name, from PowerPoint only text and speaker notes are read, not pictures. If the slides have important charts, export them as PDF.

**Usage:** the material is worked through in parts (20 PDF pages, about 50 000 characters of text, or 5 images), and each part is one request to Claude under your account, plus one for the model answers. A folder with more than 80 parts is refused. If the usage limit is reached, the folder goes to `.failed`; finished parts are kept for 14 days, so move it back later and it continues.

**Left alone:** folders that were in the watched folder before this version, or before you chose that folder. To use one, rename it. If Downloads, Desktop, Documents or your home folder itself is watched, the feature is off, because folders appear there all the time; `FOLDER_GUIDES=1` turns it on.

Settings in `<install dir>/config.env`: `FOLDER_GUIDES` (0 = off), `GUIDE_MAX_PARTS` (80), `GUIDE_MODEL` (default: the same as for answers), `GUIDE_TIMEOUT` (900 seconds per part), `FOLDER_WAIT` (45 seconds).

## Automatic updates (on by default, can be switched off)

When on, the agent checks the latest GitHub release once a day (at the end of a run), downloads `Study-Agent.zip`, verifies its SHA-256 against the published `Study-Agent.zip.sha256`, and replaces its own scripts and the loaded guide. It sends a notification ("Study agent updated to X"). Previous scripts stay in `<install dir>/previous/`. A new **major** version (for example 1.x to 2.x) is never installed automatically: you get a notification and update from the app. The installed version is in `<install dir>/VERSION`.

```bash
<install dir>/control.sh autoupdate <install dir> on      # or off, status
<install dir>/autoupdate.sh --check                        # is a newer release available?
<install dir>/autoupdate.sh --force                        # update right now
```

New installs have it on; the setup asks explicitly (Off keeps full manual control), and an install that already stored a choice keeps it. The same switch is a question in the setup (terminal and window) and the item "Automatic updates" in the app's main menu. Not part of auto-update: the app and installer files (`Study Agent.app`, `setup.sh`, `install.sh`); download a new release for those. To roll back, copy the files from `previous/` over the ones in the install folder and set `AUTO_UPDATE=0`.

## Clipboard

Each answer is also copied to the clipboard (`pbcopy`), so you can paste it directly. It is copied before the messages are sent. With several files in one run the clipboard holds the last answer. Turn it on or off on the first page of the setup (Copy to clipboard). The answer text is private: anything else you copy replaces it, and clipboard managers may keep a history.

## Control panel

The panel opens by itself when the installation finishes. Open it again at any time:

```bash
./setup.sh --control [install dir]
```

| Entry | What it does |
|---|---|
| Turn OFF / Turn ON | stops or starts the agent; off also survives a reboot |
| Change settings | goes back to the setup with your current choices filled in; press Enter to keep each one, Back on the first page returns to the panel. Nothing changes until you choose Install now, which also turns the agent on |
| Update now | git clone: fetches, lists the changed files and asks before installing. Downloaded folder: gets the latest release, checks its SHA-256 and replaces the copy in `<install dir>/app`. Settings are kept, and an agent that is off stays off |
| Check permissions | repeats the permissions and test page |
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
- `bootstrap.sh`: the one-line command: downloads the agent to `<install dir>/app` and opens the setup
- `setup.sh`: the setup, the permissions page and the control panel in the terminal
- `lib.sh`: functions shared by the setup, the app and the installer (versions, Claude sign-in, Finder and Contacts pickers)
- `pick_contact.js`: the list of contacts
- `check.sh`: checks every permission from inside the background job
- `install.sh`: writes config, copies scripts to `<install dir>/`, registers the launchd agent (`WatchPaths` plus 60-second polling), sends a test message
- `process.sh`: evaluates new files and sends answers
- `folders.sh`: makes a guide from a folder; with `base_rules.md` (the answer rules at the top of every guide), `split_pdf.js` (cuts long PDFs, uses PDFKit of macOS) and `office_text.pl` (text of PowerPoint and Excel files)
- `notify.sh`: pluggable notifier (imessage, macos, ntfy), also runnable on its own to test
- `send_imessage.applescript`: sends one iMessage
- `notify_macos.applescript`: shows one macOS banner (text and title via argv)
- `control.sh`: turns the agent on or off (`on`, `off`, `status`) without uninstalling; copied to `<install dir>/`
- `update.sh`: fetches, shows the changes, asks, then reinstalls with the stored settings
- `uninstall.sh`: removes agent and config

Config lives in `<install dir>/config.env` (permissions 600). The repository contains no phone numbers or paths.

## Security

See [SECURITY.md](SECURITY.md): threat model, hardening, residual risks.
