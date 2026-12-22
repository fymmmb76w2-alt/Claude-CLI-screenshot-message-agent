# Contributing

1. Collaborators may push to `main` directly; everyone else opens a pull request. The install command starts with `bootstrap.sh` from `main`, so a mistake in that file reaches new users at once: run the test (step 3) before you push.
2. Every change a user can notice needs a line under `[Unreleased]` in `studying-agent/CHANGELOG.md` and, if it changes how something is used, an update of the manual.
3. The test must pass: `bash tests/macos.sh` on a Mac. It installs the agent into a temporary folder with a stand-in for Claude, so it costs nothing and does not touch your own installation. GitHub runs it on every pull request.

## Rules for the code

- Plain bash that works with version 3.2, the one macOS ships. No other dependencies.
- File names, answers and settings are untrusted text: quote them, pass them to AppleScript as arguments, never build code from them.
- Nothing may fail silently. Tell the user what happened and what to do.
- Do not rebuild `Study Agent Helper.app` without need: a rebuilt helper loses its macOS permissions on every installation.
- Never commit phone numbers, ntfy topics, tokens or a `config.env`.

## Where things are

| File in `studying-agent/` | Job |
|---|---|
| `bootstrap.sh` | the one-line install command |
| `setup.sh`, `gui.sh`, `lib.sh` | setup and control panel in the terminal, the same in windows, shared functions |
| `install.sh` | writes the settings, builds the helper, registers the background job |
| `process.sh`, `notify.sh`, `check.sh` | answer files, deliver answers, check permissions |
| `autoupdate.sh`, `update.sh` | updates |

## Guides

Only add course material that you wrote yourself or may publish. For anything else use **Choose my own file** in the setup; it stays on your Mac.

## Release (maintainers, on a Mac with `gh` signed in)

1. Move the `[Unreleased]` entries into a new `[X.Y.Z]` section and merge it.
2. `cd studying-agent && git switch main && git pull && ./release.sh X.Y.Z`

Installed agents update themselves within a day of use, except to a new major version.
