#!/usr/bin/env bash
set -e

# Base paths
REPO_VSCODE_DIR="$HOME/dev/dreemdev/tools/configs/vscode"
VSCODE_USER_DIR="$HOME/Library/Application Support/Code/User"
CURSOR_USER_DIR="$HOME/Library/Application Support/Cursor/User"

echo "Symlinking VS Code / Cursor config from:"
echo "  $REPO_VSCODE_DIR"
echo "to:"
echo "  $VSCODE_USER_DIR"
echo "  $CURSOR_USER_DIR"
echo

# Ensure target directories exist
mkdir -p "$VSCODE_USER_DIR"
mkdir -p "$CURSOR_USER_DIR"

# Backup existing item if it is a real file/folder (not already a symlink)
backup_if_real() {
  local target="$1"
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    local backup="${target}.bak.$(date +%Y%m%d-%H%M%S)"
    echo "Backing up existing item:"
    echo "  $target -> $backup"
    mv "$target" "$backup"
  fi
}

# Symlink helper — verifies source exists before linking
link_item() {
  local src="$1"
  local dest="$2"
  if [ ! -e "$src" ]; then
    echo "ERROR: Source not found, skipping:"
    echo "  $src"
    return 1
  fi
  echo "Linking:"
  echo "  $src -> $dest"
  ln -sfh "$src" "$dest"
}

# Link settings, keybindings and snippets into one editor's User folder
link_user_dir() {
  local dest_dir="$1"
  backup_if_real "$dest_dir/settings.json"
  link_item "$REPO_VSCODE_DIR/settings.json" "$dest_dir/settings.json"

  backup_if_real "$dest_dir/keybindings.json"
  link_item "$REPO_VSCODE_DIR/keybindings.json" "$dest_dir/keybindings.json"

  backup_if_real "$dest_dir/snippets"
  link_item "$REPO_VSCODE_DIR/snippets" "$dest_dir/snippets"
}

link_user_dir "$VSCODE_USER_DIR"
link_user_dir "$CURSOR_USER_DIR"

echo
echo "Done. Restart VS Code or Cursor if either was open."
