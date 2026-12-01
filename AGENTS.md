# AGENTS.md

Guide for AI agents (Grok Bot, Cursor, and others) working in this repository.

## What this repo is

`dreemdev` is a personal, versioned Mac dev bootstrap: dotfiles, setup scripts, editor configs, mail filters, and scratch project environments. The root [`README.md`](README.md) is the hub of the repo.

The checkout is expected to live at `~/dev/dreemdev` on the owner's Mac. Setup scripts hard-code that path and macOS Application Support paths.

## Layout

- [`dotfiles/.zshrc`](dotfiles/.zshrc) — main shell config; alias manual: [`dotfiles/README.md`](dotfiles/README.md)
- [`tools/configs/terminal/setup/setup-basics.sh`](tools/configs/terminal/setup/setup-basics.sh) — interactive new-Mac setup (every step is opt-in); manual: [`setup-basics-manual.md`](tools/configs/terminal/setup/setup-basics-manual.md)
- [`tools/configs/terminal/profiles/flabber/`](tools/configs/terminal/profiles/flabber/) — macOS Terminal.app profile (`flabber-dark`)
- [`tools/configs/vscode/`](tools/configs/vscode/) — VS Code and Cursor settings, keybindings, snippets, and setup scripts; manual: [`tools/configs/vscode/README.md`](tools/configs/vscode/README.md)
- [`tools/configs/protonmail-mcp/`](tools/configs/protonmail-mcp/) — Proton Mail Bridge + protonmail-mcp + cloudflared LaunchAgents and setup script (no secrets, Keychain item names only); manual: [`tools/configs/protonmail-mcp/README.md`](tools/configs/protonmail-mcp/README.md)
- [`tools/scripts/mail-filters/`](tools/scripts/mail-filters/) — ProtonMail Sieve filters (one file per Proton filter; see the filter order in the root README)
- [`tools/templates/vscode/`](tools/templates/vscode/) — starter workspace template
- [`projects/python/playground/`](projects/python/playground/) and [`projects/r/playground/`](projects/r/playground/) — scratch environments
- [`projects/r/dreemstat/`](projects/r/dreemstat/) — R package of data-science helpers
- [`.flake8`](.flake8) and [`cspell.json`](cspell.json) — repo-root flake8 and Code Spell Checker config

## Setup scripts — do not run unless asked

- `setup-basics.sh` can install Xcode CLT, Homebrew, Python, R, Oh My Zsh, AlDente, bandwhich, Git identity, SSH keys, this repo, the `.zshrc` symlink, playgrounds, and extra GitHub clones.
- `setup-vscode-symlinks.sh` links `settings.json`, `keybindings.json`, and `snippets/` into VS Code (`~/Library/Application Support/Code/User`) and Cursor (`~/Library/Application Support/Cursor/User`). Existing real files (not already symlinks) are backed up first.
- `setup-protonmail-mcp.sh` can install Bridge, uv, protonmail-mcp and cloudflared, write LaunchAgents into `~/Library/LaunchAgents`, and load them with `launchctl`. It only checks Keychain items for existence. Never read, print or copy Keychain values, `~/.cloudflared/cert.pem` or the tunnel credentials JSON.
- `setup-vscode-extensions.sh` installs the extension list with `code` and/or `cursor` when those CLIs are on PATH. `--force` updates. `--install-cursor` is the only way it will run `brew install --cask cursor`. Eight extensions that are not on Open VSX are skipped for Cursor (listed in the VS Code manual).

**Do not run these setup scripts, and do not change the user's system configuration** (Homebrew packages, `~/.zshrc`, editor User folders, SSH keys, Git identity, and similar) **unless the user explicitly asks you to.** Edit files in the repo and leave the user to run the scripts.

## Conventions

- Shell config is symlinked from `~/dev/dreemdev/dotfiles/.zshrc` to `~/.zshrc`. Editor config is symlinked from `tools/configs/vscode/` into each editor's User folder. Edit the copies in this repo, never the live `~/.zshrc` or User files directly.
- Prefer symlinks from the repo over copying config onto the machine.
- Setup scripts are `bash` (`set -e`; `setup-basics.sh` also uses `set -u` and `set -o pipefail`). Match the surrounding style: small helpers, clear `echo`s, no drive-by refactors.
- Paths are macOS-centric.
- After editing a shell script, validate with `bash -n path/to/script.sh`. Sieve files cannot be tested locally; paste them into Proton (**Settings → Filters → Add filter → Sieve**) and use the preview there. Do not run the setup scripts just to test them.
- Keep docs in sync with behavior: root [`README.md`](README.md) (hub), plus the folder manuals (`dotfiles/README.md`, `tools/configs/vscode/README.md`, `tools/configs/terminal/setup/setup-basics-manual.md`, `tools/configs/protonmail-mcp/README.md`, and this file when agent rules change).

## Git

Work on the branch that is already checked out. Do not create new branches. Do not commit or push.

The owner reviews local work and commits file by file himself, with short messages in his style (recent commits use `feat:` / `fix:` / `auto:` prefixes, an imperative subject, and an optional body). Offer commit messages when asked; never run `git commit` or `git push`.
