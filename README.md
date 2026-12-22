# Study Agent: screenshot in, answer out

A small background agent for macOS. Drop a screenshot, PDF or text file with study questions into a folder, and [Claude Code](https://claude.com/claude-code) answers it with your course guide. The answer arrives as a macOS banner, a phone push or an iMessage, and on your clipboard.

[![Test](https://github.com/fymmmb76w2-alt/Claude-CLI-screenshot-message-agent/actions/workflows/test.yml/badge.svg)](https://github.com/fymmmb76w2-alt/Claude-CLI-screenshot-message-agent/actions/workflows/test.yml)

## Install

Open Terminal, paste this and press Enter:

```bash
curl -fsSL https://raw.githubusercontent.com/fymmmb76w2-alt/Claude-CLI-screenshot-message-agent/main/studying-agent/bootstrap.sh -o /tmp/study-agent.sh && bash /tmp/study-agent.sh
```

You need a Mac and a Claude account; nothing in the command has to be changed. The setup opens right away, installs Claude Code and signs you in if needed, asks for every macOS permission, sends a test message and ends in the control panel.

macOS may warn about pasted commands in general. You can read [`bootstrap.sh`](studying-agent/bootstrap.sh) first.

**Prefer a window?** [Download Study-Agent.zip](https://github.com/fymmmb76w2-alt/Claude-CLI-screenshot-message-agent/releases/latest/download/Study-Agent.zip), open the folder and double-click **Study Agent.app** (the first time: right-click, Open).

## How it works

```
file dropped into the folder (also from an iPhone through iCloud Drive)
        │
   launchd notices it (at the latest after 60 seconds)
        │
   Claude reads a private copy, together with your guide
        │
   answer ──► banner · ntfy phone push · iMessage · clipboard
        │
   file moved to Downloads
```

| You choose | Options |
|---|---|
| Delivery | macOS banner, ntfy phone push (free, no account), iMessage, clipboard; any combination |
| Folder | any folder, picked in Finder |
| Guide | one of the [included guides](studying-agent/guides), **your own Markdown or text file**, one made from a folder, or none |
| iMessage number | from your contacts, or typed |

## Make your own guide

Drop a **folder** with lecture slides, notes and scans into the watched folder. The agent turns it into one guide, `<Name>_Agent_Guide.md`, in Downloads. Then choose it in the setup under Guide. [How it works, file types and limits](studying-agent/README.md#make-a-guide-from-a-folder)

## Everyday use

```bash
~/.studying-agent/app/setup.sh --control   # control panel: on/off, change settings, update now, check permissions
~/.studying-agent/control.sh off           # turn it off, also after a restart (on, status)
~/.studying-agent/uninstall.sh             # remove it; logs and your own guides are kept
```

Updates install by themselves once a day unless you switch them off.

## Privacy and security

- Claude runs with the `Read` tool only, on a private copy of one file at a time. It cannot run commands, change files or browse.
- Files, folders you drop for a guide, and your guide are sent to Claude under your own account. ntfy messages pass through the ntfy server.
- Only put files into the folder that you or people you trust created.
- The agent is not signed by Apple. What it may access, and the remaining risks, are in [SECURITY.md](studying-agent/SECURITY.md).

Use it for studying, and follow the rules of your school about AI assistance.

## Documentation

- [Full manual](studying-agent/README.md): every setting, permissions, troubleshooting
- [Changelog](studying-agent/CHANGELOG.md)
- [Writing a guide](studying-agent/guides/README.md)
- [Contributing](CONTRIBUTING.md)

The project started in [QUIZ.ME](https://github.com/fymmmb76w2-alt/QUIZ.ME); versions up to 0.4.0 were released there.
