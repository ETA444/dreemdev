#!/usr/bin/env bash
set -e

FORCE_FLAG=""
INSTALL_CURSOR=0

for arg in "$@"; do
  case "$arg" in
    --force)
      FORCE_FLAG="--force"
      ;;
    --install-cursor)
      INSTALL_CURSOR=1
      ;;
    *)
      echo "Unknown option: $arg"
      echo "Usage: $0 [--force] [--install-cursor]"
      exit 1
      ;;
  esac
done

if [ -n "$FORCE_FLAG" ]; then
  echo "Installing/updating VS Code / Cursor extensions (force mode)..."
else
  echo "Installing VS Code / Cursor extensions (no force)..."
fi

# Not published on Open VSX (Cursor's marketplace). Still installed for
# VS Code; skipped for Cursor with a warning.
CURSOR_SKIP=(
  "ms-python.vscode-pylance"
  "ms-toolsai.datawrangler"
  "ms-toolsai.python-ds-extension-pack"
  "MattyStacks.sieve-language-support"
  "ms-vscode-remote.remote-ssh"
  "ms-vscode-remote.remote-containers"
  "GitHub.copilot"
  "GitHub.copilot-chat"
)

cursor_should_skip() {
  local id="$1"
  local skip
  for skip in "${CURSOR_SKIP[@]}"; do
    if [ "$skip" = "$id" ]; then
      return 0
    fi
  done
  return 1
}

# Opt-in only: never install Cursor unless --install-cursor is passed.
if [ "$INSTALL_CURSOR" -eq 1 ]; then
  if command -v cursor >/dev/null 2>&1; then
    echo "Cursor CLI already on PATH; skipping Homebrew install."
  elif command -v brew >/dev/null 2>&1; then
    echo "Installing Cursor via Homebrew (opt-in)..."
    brew install --cask cursor
    if ! command -v cursor >/dev/null 2>&1; then
      echo "Cursor was installed, but the 'cursor' CLI is not on PATH."
      echo "Open Cursor and run: Shell Command: Install 'cursor' command in PATH"
      echo "Then re-run this script to install extensions in Cursor."
    fi
  else
    echo "ERROR: --install-cursor requires Homebrew, which was not found."
    exit 1
  fi
fi

HAS_CODE=0
HAS_CURSOR=0
if command -v code >/dev/null 2>&1; then
  HAS_CODE=1
else
  echo "Warning: 'code' CLI not found on PATH; skipping VS Code installs."
fi
if command -v cursor >/dev/null 2>&1; then
  HAS_CURSOR=1
else
  echo "Warning: 'cursor' CLI not found on PATH; skipping Cursor installs."
fi

if [ "$HAS_CODE" -eq 0 ] && [ "$HAS_CURSOR" -eq 0 ]; then
  echo "ERROR: Neither 'code' nor 'cursor' is on PATH. Install an editor CLI and retry."
  exit 1
fi

install_ext() {
  local id="$1"
  if [ "$HAS_CODE" -eq 1 ]; then
    code --install-extension "$id" $FORCE_FLAG
  fi
  if [ "$HAS_CURSOR" -eq 1 ]; then
    if cursor_should_skip "$id"; then
      echo "Warning: skipping $id for Cursor (not available on Open VSX)."
    else
      cursor --install-extension "$id" $FORCE_FLAG
    fi
  fi
}

############################
# Python & Data Science
############################

install_ext ms-python.python
install_ext ms-python.vscode-pylance
install_ext ms-toolsai.jupyter
install_ext ms-toolsai.datawrangler
install_ext ms-toolsai.python-ds-extension-pack
install_ext MattyStacks.sieve-language-support

############################
# Code Quality, Typing & Tasks
############################

install_ext charliermarsh.ruff
install_ext ms-python.black-formatter
install_ext ms-python.isort
install_ext ms-python.flake8
install_ext ms-vscode.makefile-tools

############################
# Git & Version Control
############################

install_ext eamodio.gitlens
install_ext mhutchie.git-graph
install_ext donjayamanne.githistory
install_ext github.vscode-pull-request-github

############################
# Remote, Containers & Infra
############################

install_ext ms-vscode-remote.remote-ssh
install_ext ms-vscode-remote.remote-containers
install_ext ms-azuretools.vscode-docker
install_ext hashicorp.terraform
# [depreciated] install_ext iterative.dvc

############################
# Productivity & Files
############################

install_ext tamasfe.even-better-toml
install_ext redhat.vscode-yaml
install_ext Gruntfuggly.todo-tree
install_ext esbenp.prettier-vscode
install_ext streetsidesoftware.code-spell-checker
install_ext sleistner.vscode-fileutils
install_ext usernamehw.errorlens
install_ext ms-vscode.live-server

############################
# AI / Code Intelligence
############################

install_ext GitHub.copilot
install_ext GitHub.copilot-chat
install_ext Continue.continue
install_ext TabNine.tabnine-vscode

############################
# Web / JS / TS / Solidity
############################

install_ext dbaeumer.vscode-eslint
install_ext meganrogge.template-string-converter
install_ext JuanBlanco.solidity

############################
# Themes & Appearance
############################

install_ext dracula-theme.theme-dracula
install_ext pkief.material-icon-theme
install_ext zhuangtongfa.Material-theme
install_ext enkia.tokyo-night

echo "Done."
