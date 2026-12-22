# Changelog

Versions follow `MAJOR.MINOR.PATCH`; releases are tagged `agent-vX.Y.Z` on GitHub. Every user-facing change is listed under `[Unreleased]` in the same commit that makes it; `./release.sh X.Y.Z` turns that section into a release.

## [Unreleased]

## [0.6.1] - 2026-12-22

### Changed
- Guides from folders contain every content only once. If a document (PowerPoint, Word, Keynote, Pages, ...) is next to a PDF with the same name, the PDF is used, and from a PowerPoint file only its speaker notes. Identical files and identical texts are used once. The end of the guide lists the duplicates.
- How-to: preparing a folder for a guide without duplicates.

### Fixed
- A folder could stay in the watched folder without anything happening after "waiting until it is complete": the agent relied on a 60-second timer, which macOS can delay for minutes. It now waits by itself.
- Speaker notes could be assigned to the wrong slide, and slide numbers were read as notes.
- An automatic update from 0.5.1 or older left out the files that make guides if the agent was installed from a git clone. The agent now notices missing files and adds them.

## [0.6.0] - 2026-12-22

### Added
- A folder dropped into the watched folder becomes a guide: `<Name>_Agent_Guide.md` in Downloads, made from all files in it (PDF, Word, PowerPoint, Excel, text, images), always with the same answer rules at the top (`base_rules.md`). It also appears in the setup under Guide. Question files are still answered while a guide is being made, and an interrupted guide continues where it stopped. Folders that were already there are left alone. Turn it off with `FOLDER_GUIDES=0`.

### Fixed
- Question PDFs with more than 10 pages: Claude needs an extra program for them that a Mac does not have. They are now split first.

## [0.5.1] - 2026-12-22

### Fixed
- The downloads of all releases from 0.2.0 to 0.5.0 were empty (they contained only the version number). The download button, Update and automatic updates never worked, and the install command failed from 0.5.0 on ("the download is incomplete"). The files are complete now. The failed automatic updates did not change installed agents.
- Running the uninstaller of a second installation twice removed the agent in `~/.studying-agent`. The uninstaller and `control.sh` now act only on the installation they belong to.
- `release.sh` unpacks the finished zip and compares every file with the repository before anything is published.
- Setup: "Permissions and test" could wait for ever at the first attempt, because macOS had loaded the background job without starting it. The job is now started explicitly (also when the agent is turned on), and the page says whether the job is starting or macOS is asking.
- Setup: light colours on a dark window in Apple Terminal (profile Basic in dark mode).

### Added
- Setup: a warning if the ntfy topic is easy to guess.

### Changed
- Guide `TaxesSocialSecurity`: the first line of an answer is the question number; closed questions are answered with the letter of the correct option (options without letters are lettered from a).

## [0.5.0] - 2026-12-22

### Added
- One command from a fresh Mac to the setup screen: `bootstrap.sh` needs no git, downloads the latest release (SHA-256 checked) to `<install dir>/app` and opens the setup. Claude Code and the sign-in are the first page of the setup, only if they are missing.
- Permissions and test page: the background job itself asks for every permission during the setup, sends a test message and shows live what works. Each failure is explained, with a button to the right System Settings page. Repeat it with **Check permissions** in the control panel or `./setup.sh --check`.
- `Study Agent Helper.app`, built during the installation: macOS shows its normal questions for it, so `/bin/bash` no longer needs Full Disk Access.
- Your own guide from a Finder window (Markdown or text). It stays on the Mac and is never replaced by an update.
- The iMessage number can be picked from your contacts. Numbers are checked for a country code.
- Copy to clipboard is a toggle on the first page; the clipboard alone, without messages, is allowed.
- New folder in my home (`~/Study Agent`) as a choice for the watched folder.
- Problems are never silent: one banner and a line in the control panel when the folder is blocked or missing or an answer cannot be delivered; a file that could not be answered is announced.

- Control panel in the terminal: opens by itself after the installation (no Enter), and has two new entries. **Change settings** goes back to the setup with the current choices filled in (Back on the first page returns to the panel). **Update now** looks for a new version, installs it with the stored settings and restarts the panel; an agent that is off stays off. The panel shows the installed version, and the installer's output is kept in `<install dir>/install.log`.

### Changed
- The project moved to its own repository, `fymmmb76w2-alt/Claude-CLI-screenshot-message-agent`. Installed agents follow by themselves: automatic updates use the new address from this version on.
- Colours follow the light or dark background of the terminal, with readable contrast on both; plain bold and inverted text if it cannot be detected (`SETUP_THEME=light|dark|plain`).
- The window app has the same new choices, the Claude sign-in and the permission check.

### Removed
- Telegram and Pushover. An installation that used them continues with its other methods, or with the macOS banner.

### Fixed
- `update.sh` and the app's Update never downloaded anything in a git clone (they looked for `.git` in the wrong folder and only reinstalled the code already there). They now fetch, show the changes and ask, as documented.
- Settings added to `config.env` by hand (`CLIPBOARD`, `MODEL`, `DONE_DIR`, `NTFY_SERVER`, delays, limits) survive a reinstall, an update and a change of settings. Before, the setup dropped them, so a self-hosted ntfy server silently went back to the public one.
- Updating from a newly downloaded folder uses the guide of the new version instead of the one in the old folder.
- README install commands: the comment after `git checkout` was read as file names by zsh (`pathspec '#' did not match`), so the checkout failed and the setup was not found.
- `install.sh` finds a freshly installed `claude` in `~/.local/bin` even when that folder is not in `PATH`.
- Terminal setup: guide names up to 26 characters are shown in full (`FinancialMarketRegulation` was cut to `FinancialMarketRegu...`).

## [0.4.0] - 2026-12-22

### Added
- New guide `FinancialMarketRegulation_Agent_Guide.md` (Regulace a dohled finančního trhu, 1MT302). Closed questions are answered as `1 - b`, open questions in messages of at most 200 characters. It is large (about 195,000 tokens): it needs a model with a 1M-token context, such as the default one, and uses noticeably more of the Claude usage limit than the other guides.

### Changed
- A guide can define its own answer format, which then replaces the built-in "title line plus steps" format. Guides are passed to Claude through stdin or a file instead of a command-line argument, so large guides load.

## [0.3.0] - 2026-12-22

### Added
- The answer of every processed file (single question, several questions or screenshot) is also copied to the macOS clipboard with `pbcopy`, as plain text with control characters removed and accents kept. The copy happens before the messages are sent, so it is ready at once. `CLIPBOARD=0` in `<install dir>/config.env` turns it off. With several files in one run the clipboard holds the last answer.
- Automatic updates, on by default for new installs and offered as a question in every setup (`AUTO_UPDATE=1`): once a day, at the end of a run, the agent checks the latest GitHub release, verifies the SHA-256 of `Study-Agent.zip`, and replaces its own scripts and the loaded guide atomically (previous ones are kept in `previous/`). Major versions are never applied automatically; you get a notification instead. Switch it in the setup (terminal and window), in the app's main menu, or with `control.sh autoupdate <install dir> on|off`; update right now with `<install dir>/autoupdate.sh --force`.
- The installer copies scripts through a temporary name and renames them, so a running agent is never overwritten in place.

### Changed
- Terminal setup navigation: every page after the first has a Back row; Backspace, left arrow or `b` goes to the previous page (typing `<` and Enter does the same in a text prompt, clicking the Back row works with the mouse), right arrow selects in single-choice lists, `q` quits. Each question is its own page and Back returns to the exact previous question, including from the summary.
- `BusinessValuation` and `TaxesSocialSecurity` guides: new output rule 8 (one simple correct answer, never a discussion of the other options, alternatives or exceptions), conceptual and multiple-choice answers shortened to the answer plus at most one reason line, model answers trimmed accordingly.
- Guide names no longer contain course codes: `Econometrics_Agent_Guide.md`, `TaxesSocialSecurity_Agent_Guide.md`, `BusinessValuation_Agent_Guide.md` (standard `<Subject>_Agent_Guide.md`). `guides/RENAMES` maps the old names, so installed agents (also through automatic updates) keep their guide.

### Fixed
- Terminal setup rebuilt on full-screen pages drawn at absolute screen positions (no more rows piling up or drifting; long values are clipped to the window width), keys and mouse reports are no longer echoed, the path prompt supports arrow keys (readline) and refuses relative or non-existing folders, a damaged saved folder is no longer offered as "Keep current".
- Scrolling the mouse wheel in a menu no longer prints mouse codes (`^[[<64;116;24M`) or stacks copies of the menu: input echo is off while a menu is open and a menu is redrawn only when something changed.
- `control.sh`/`uninstall.sh` read `config.env` byte-wise: on macOS `sed` failed with "illegal byte sequence" on a config containing bytes that are invalid in UTF-8, which made the panel show OFF with "LABEL missing". A missing or damaged config is now reported as such instead of OFF.
- Apple Terminal: mouse reporting is off by default there (it printed mouse codes as text); the menus work with the keyboard, or use `Study Agent.app` for buttons. `SETUP_MOUSE=1` forces it on. Every mouse mode is switched off when the setup starts and ends, and the setup banner shows its version.
- `install.sh` refuses folders, install folders and phone numbers containing control characters (a path made of arrow-key escape codes used to be accepted and even created as a folder).

## [0.2.0] - 2026-12-21

### Added
- Graphical interface without a terminal: `Study Agent.app` (native macOS dialogs). Main menu with status, turn on/off, change settings, update, show agent folder, uninstall. The setup wizard has a Back on every page, so settings can be changed at any time without `./setup.sh`.
- Download button in the README: `Study-Agent.zip` (attached to every release) unpacks into the Downloads folder; double-click `Study Agent.app`. No command has to be pasted.
- `release.sh` builds and attaches `Study-Agent.zip`; the installed version of a downloaded release is shown correctly.
- `update.sh` and the app's Update work for downloaded (non-git) folders too.
- `.DS_Store` ignored; `release.sh` ignores untracked files.

### Fixed
- Terminal setup, delivery menu: Enter on an entry now toggles it (before, Enter only continued and left the previous choice, for example iMessage, unchanged). Continue is a row you reach with the down arrow (or press `c`).
- Guide lists no longer show `guides/README.md` as a guide.

## [0.1.0] - 2026-12-20

First release.

### Added
- Folder watcher (launchd) that evaluates new files with Claude and sends the answers line by line (title line, then one step per line, 200 characters maximum per line, 5 s between iMessages).
- Tutor guides loaded once per launch: `4EK610_Econometrics`, `BusinessValuation`, `1VF224_TaxesSocialSecurity` (new in this release; summary of Taxes and Social Security, 2026).
- Delivery backends: macOS banner, ntfy, iMessage, Telegram, Pushover (any combination).
- Interactive, mouse-clickable setup (`./setup.sh`): delivery method, Finder folder picker, guide, summary.
- On/off panel at the end of the setup, `./setup.sh --control`, and `control.sh on|off|status`.
- `update.sh` (shows the changed files and asks before applying) and `uninstall.sh`.
- iCloud download waiting, ASCII staging copy, processed files moved to `~/Downloads`.
- Guide file naming standard `<COURSECODE>_<Subject>_Agent_Guide.md` (see `guides/README.md`); `update.sh` follows a renamed guide by its course code.

### Security
- Claude runs with read access to the staged file only (no shell, no MCP, no settings), time limit, size and count limits, answer caps, control characters stripped, safe quoting of every installer value. Details and residual risks: `SECURITY.md`.
