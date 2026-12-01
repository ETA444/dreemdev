# VS Code & Cursor Setup Scripts

This folder contains scripts that define my **standard VS Code and Cursor setup** for Python, data science, machine learning/AI, web dev, and DevOps. It is meant to help me quickly bootstrap a new Mac or dev machine. Cursor is optional: the scripts still work with VS Code alone.

## Overview of Scripts

- `setup-vscode-extensions.sh`: Installs (and optionally updates) my curated extension stack in VS Code and, when the `cursor` CLI is on PATH, in Cursor. Pass `--force` to update all extensions to their latest versions — useful as a periodic maintenance command. Pass `--install-cursor` to opt in to installing Cursor via Homebrew (`brew install --cask cursor`) if it is not already present; this is never run unless you pass the flag.
- `setup-vscode-symlinks.sh`: Symlinks `settings.json`, `keybindings.json`, and the `snippets/` folder from this repo into VS Code's and Cursor's local user config folders, so any edits here are reflected in both editors automatically.

Run from terminal (after the `code` CLI is available; the `cursor` CLI is needed only if you also use Cursor):

```bash
chmod +x setup-vscode-extensions.sh
chmod +x setup-vscode-symlinks.sh

# Fresh install / ensure everything in the list is present
./setup-vscode-extensions.sh

# Install + update everything in the list to latest versions
./setup-vscode-extensions.sh --force

# Opt in to install Cursor via Homebrew, then install extensions
./setup-vscode-extensions.sh --install-cursor

# Combine both flags if you also want to update extensions
./setup-vscode-extensions.sh --force --install-cursor

# Symlink settings.json, keybindings.json and snippets/ into VS Code and Cursor
./setup-vscode-symlinks.sh
```

If you install Cursor with Homebrew (or from [cursor.com](https://cursor.com)) and the `cursor` CLI is missing, open Cursor and run **Shell Command: Install 'cursor' command in PATH**, then re-run `setup-vscode-extensions.sh`.

---

## Overview of Configuration Files

Note: All are symlinked to the actual system paths by `setup-vscode-symlinks.sh`

- VS Code: `~/Library/Application Support/Code/User`
- Cursor: `~/Library/Application Support/Cursor/User`

Existing real files (not already symlinks) in either folder are backed up with a `.bak.YYYYMMDD-HHMMSS` suffix before linking.

### `settings.json` highlights
- **Editor Basics**: Menlo/Monaco font, rulers at 80/120, formatting on save/paste.
- **Python / Data Science**: Ruff as the default formatter and linter (pylint/flake8 disabled to avoid noise), with `.venv` auto-activation.
- **Jupyter**: Optimizations for notebook interactive windows and workspace root handling.
- **Excludes**: Cleaned up file explorer and search trees (ignoring `__pycache__`, `.venv`, `.ipynb_checkpoints`, etc.).
- **Todo Tree**: points at Homebrew ripgrep (`todo-tree.ripgrep.ripgrep` = `/opt/homebrew/bin/rg`). Install with `brew install ripgrep` if `rg` is missing.

### `keybindings.json` highlights
- `cmd+shift+j`: Execute Jupyter cell and select below.
- `cmd+l`: Select from cursor to end of line.
- `cmd+k cmd+0` / `cmd+k cmd+j`: Fold/unfold all code blocks.
- `` ctrl+` ``: Toggle integrated terminal.
- `cmd+shift+y`: Toggle output panel.

**Cursor shortcut clash:** Cursor opens its own Settings with `cmd+shift+j`. This repo binds that chord to `notebook.cell.executeAndSelectBelow` when a notebook cell is focused. In a notebook, the Jupyter binding wins; outside a notebook, Cursor Settings should still work. If the clash bothers you, change one of the two shortcuts.

### `snippets/python.code-snippets` highlights

Snippets are triggered by typing the prefix and pressing `Tab` in any Python file or Jupyter cell.

A detailed manual for the snippets can be found here: `tools/configs/vscode/snippets/README.md`

---

## Cursor support and Open VSX gaps

Cursor uses the Open VSX extension registry, not the VS Code Marketplace. The extensions script installs each ID with `code` when that CLI is on PATH, and with `cursor` when that CLI is on PATH.

These six extensions are **not on Open VSX**. They are still installed for VS Code, but the script skips them for Cursor and prints a warning:

- `ms-python.vscode-pylance`
- `ms-toolsai.datawrangler`
- `ms-toolsai.python-ds-extension-pack`
- `MattyStacks.sieve-language-support`
- `ms-vscode-remote.remote-ssh` (Cursor may offer a first-party Remote SSH replacement you can install from its Extensions panel)
- `ms-vscode-remote.remote-containers`

You can also import an existing local VS Code setup from Cursor Settings (General > Account, or Command Palette: "Import VS Code Extensions and Settings") and still use these scripts to keep the repo-managed settings in sync.

---
## `setup-vscode-extensions.sh` in detail

### 1. Python & Data Science

Installed by the script:

```bash
code --install-extension ms-python.python
code --install-extension ms-python.vscode-pylance
code --install-extension ms-python.jupyter
code --install-extension ms-toolsai.jupyter
code --install-extension ms-toolsai.datawrangler
code --install-extension ms-toolsai.python-ds-extension-pack
```

Notes:

- `ms-python.python` and `ms-python.vscode-pylance` are the core Python + language server stack.
- `ms-python.jupyter` and `ms-toolsai.jupyter` give first‑class Jupyter notebook support. [web:127]
- `ms-toolsai.datawrangler` adds a visual data grid and transformations, similar to GUI data tools. [web:125]
- `ms-toolsai.python-ds-extension-pack` is Microsoft’s curated pack for Python data science work in VS Code. [web:125]

---

### 2. Code Quality, Typing & Tasks

```bash
code --install-extension charliermarsh.ruff
code --install-extension ms-python.black-formatter
code --install-extension ms-python.isort
code --install-extension ms-python.flake8
code --install-extension ms-vscode.makefile-tools
```

Notes:

- `ruff` is the modern, fast linter that can replace/aggregate many older tools. [web:106]
- `black-formatter`, `isort`, and `flake8` cover formatting, imports, and extra linting. [web:108]
- `makefile-tools` helps with running Make-based workflows (CI, data pipelines, etc.). [web:115]

---

### 3. Git & Version Control

```bash
code --install-extension eamodio.gitlens
code --install-extension mhutchie.git-graph
code --install-extension donjayamanne.githistory
code --install-extension github.vscode-pull-request-github
```

Notes:

- `GitLens` is the main Git “superpower” extension (blame, history, insights). [web:102]
- `git-graph` gives me a visual commit graph.
- `githistory` provides per-file history and diff views.
- `vscode-pull-request-github` integrates GitHub PRs and reviews directly into VS Code. [web:101]

---

### 4. Remote, Containers & Infra

```bash
code --install-extension ms-vscode-remote.remote-ssh
code --install-extension ms-vscode-remote.remote-containers
code --install-extension ms-azuretools.vscode-docker
code --install-extension hashicorp.terraform
code --install-extension iterative.dvc
```

Notes:

- `remote-ssh` lets me work on remote machines as if they were local. [web:110]
- `remote-containers` enables Dev Containers, great for reproducible data/ML environments. [web:110]
- `vscode-docker` brings Docker management into the IDE.
- `hashicorp.terraform` supports infrastructure-as-code.
- `iterative.dvc` integrates DVC into VS Code for data/experiment versioning. [web:106]

---

### 5. Productivity & Files

```bash
code --install-extension tamasfe.even-better-toml
code --install-extension redhat.vscode-yaml
code --install-extension Gruntfuggly.todo-tree
code --install-extension esbenp.prettier-vscode
code --install-extension streetsidesoftware.code-spell-checker
code --install-extension sleistner.vscode-fileutils
code --install-extension usernamehw.errorlens
code --install-extension ms-vscode.live-server
code --install-extension davidanson.vscode-markdownlint
```

Notes:

- `even-better-toml` and `vscode-yaml` cover common config formats (pyproject, CI, K8s, etc.). [web:102]
- `todo-tree` surfaces TODO/FIXME across the codebase.
- `Prettier` formats JS/TS/HTML/CSS and complements Black for Python. [web:133]
- `code-spell-checker` catches typos in code and docs. [web:101]
- `fileutils` speeds up creating/moving/renaming files.
- `errorlens` brings diagnostics inline, closer to JetBrains IDE behavior. [web:106]
- `live-server` is handy for quick web previews during dev.
- `vscode-markdownlint` lints Markdown files.

---

### 6. AI / Code Intelligence

```bash
code --install-extension anthropic.claude-code
code --install-extension openai.chatgpt
code --install-extension openai.codex-audio
code --install-extension Continue.continue
```

Notes:

- `claude-code`, `chatgpt`, and `codex-audio` are the in-editor AI tools in regular use.
- `Continue` is an open, model‑agnostic assistant that can connect to different LLMs.

---

### 7. Web / JS / TS / Solidity

```bash
code --install-extension dbaeumer.vscode-eslint
code --install-extension meganrogge.template-string-converter
code --install-extension JuanBlanco.solidity
```

Notes:

- `ESLint` is the standard JS/TS linter. [web:102]
- `template-string-converter` makes working with JS template strings nicer.
- `solidity` adds syntax highlighting, linting, and tooling for smart contracts.

---

### 8. Themes & Appearance

```bash
code --install-extension dracula-theme.theme-dracula
code --install-extension pkief.material-icon-theme
code --install-extension zhuangtongfa.Material-theme
code --install-extension enkia.tokyo-night
```
