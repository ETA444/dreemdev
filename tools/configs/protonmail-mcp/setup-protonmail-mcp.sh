#!/usr/bin/env bash

set -euo pipefail

GREEN="\\033[32m"
YELLOW="\\033[33m"
CYAN="\\033[36m"
RESET="\\033[0m"

# Core paths
REPO_DIR="$HOME/dev/dreemdev/tools/configs/protonmail-mcp"
BIN_DIR="$HOME/.local/bin"
AGENTS_DIR="$HOME/Library/LaunchAgents"
CF_DIR="$HOME/.cloudflared"
UID_NUM="$(id -u)"

# Defaults (not secrets); override from the environment if they ever change
TUNNEL_NAME="${TUNNEL_NAME:-proton-mcp}"
TUNNEL_ID="${TUNNEL_ID:-58c77383-914d-4bcd-abca-db82f6b16e19}"
MCP_HOSTNAME="${MCP_HOSTNAME:-proton-mcp.georgedreemer.com}"
MCP_REPO="${MCP_REPO:-git+https://github.com/mattias242/protonmail-mcp-server@6413d8d}"

# Keychain item names (values are NEVER read, printed or copied by this script)
KC_REQUIRED=(protonmail-mcp-bridge protonmail-mcp-http-token)
KC_CLOUDFLARE=(cf-access-proton-mcp-client-id cf-access-proton-mcp-client-secret)

confirm() {
  local prompt_text="$1"
  read -r -p "$prompt_text [Y/n]: " reply
  reply="${reply:-Y}"
  if [[ "$reply" =~ ^[Yy]$ ]]; then
    return 0
  fi
  return 1
}

keychain_has() {
  # Existence check only: no -w / -g flag, so the secret is never output
  /usr/bin/security find-generic-password -a "$USER" -s "$1" >/dev/null 2>&1
}

render() {
  # render <template> <dest>: fills __HOME__ and __TUNNEL_ID__, backs up a differing real file
  local src="$1" dest="$2" tmp
  tmp="$(mktemp)"
  sed -e "s|__HOME__|$HOME|g" -e "s|__TUNNEL_ID__|$TUNNEL_ID|g" "$src" > "$tmp"
  if [ -e "$dest" ] && ! cmp -s "$tmp" "$dest"; then
    local backup="${dest}.bak.$(date +%Y%m%d-%H%M%S)"
    echo "Backing up existing file: $dest -> $backup"
    cp "$dest" "$backup"
  fi
  mv "$tmp" "$dest"
  echo "Wrote $dest"
}

check_prereqs() {
  echo -e "${CYAN}=== Checking prerequisites ===${RESET}"
  command -v brew >/dev/null || { echo "Homebrew is required (see setup-basics.sh)."; exit 1; }

  if [ -d "/Applications/Proton Mail Bridge.app" ]; then
    echo "Proton Mail Bridge: installed."
  elif confirm "Install Proton Mail Bridge (brew cask)?"; then
    brew install --cask proton-mail-bridge
    echo -e "${YELLOW}Open Bridge, sign in, and wait for the first sync to finish before continuing.${RESET}"
  fi

  command -v uv >/dev/null || { confirm "Install uv (brew)?" && brew install uv; }

  if [ -x "$BIN_DIR/protonmail-mcp" ]; then
    echo "protonmail-mcp: installed."
  elif confirm "Install protonmail-mcp with uv from $MCP_REPO?"; then
    uv tool install "$MCP_REPO"
  fi

  command -v cloudflared >/dev/null || { confirm "Install cloudflared (brew)?" && brew install cloudflared; }
}

check_keychain() {
  echo -e "${CYAN}=== Checking Keychain items (existence only) ===${RESET}"
  local missing=0 item
  for item in "${KC_REQUIRED[@]}" "${KC_CLOUDFLARE[@]}"; do
    if keychain_has "$item"; then
      echo "  ok       $item"
    else
      echo "  MISSING  $item"
      missing=1
    fi
  done
  if [ "$missing" -eq 1 ]; then
    echo
    echo "Add each missing item yourself; the trailing -w with no value makes macOS prompt for the secret:"
    echo '  security add-generic-password -a "$USER" -s <item-name> -w'
    echo "Bridge password: Bridge app > account > Mailbox configuration. Keep copies in 1Password."
  fi
  for item in "${KC_REQUIRED[@]}"; do
    keychain_has "$item" || { echo -e "${YELLOW}Required items are missing; services will fail to start.${RESET}"; return 1; }
  done
}

install_mcp_service() {
  echo -e "${CYAN}=== Installing the protonmail-mcp wrapper and LaunchAgent ===${RESET}"
  mkdir -p "$BIN_DIR" "$AGENTS_DIR" "$HOME/Library/Logs"
  ln -sfh "$REPO_DIR/protonmail-mcp-run" "$BIN_DIR/protonmail-mcp-run"
  chmod +x "$REPO_DIR/protonmail-mcp-run"
  # Back up an existing real wrapper (not already a symlink) before replacing it
  if [ -e "$BIN_DIR/protonmail-mcp-run" ] && [ ! -L "$BIN_DIR/protonmail-mcp-run" ]; then
    local backup="$BIN_DIR/protonmail-mcp-run.bak.$(date +%Y%m%d-%H%M%S)"
    echo "Backing up existing wrapper: $BIN_DIR/protonmail-mcp-run -> $backup"
    mv "$BIN_DIR/protonmail-mcp-run" "$backup"
  fi
  render "$REPO_DIR/com.eta444.protonmail-mcp.plist" "$AGENTS_DIR/com.eta444.protonmail-mcp.plist"
  launchctl bootout "gui/$UID_NUM/com.eta444.protonmail-mcp" 2>/dev/null || true
  launchctl bootstrap "gui/$UID_NUM" "$AGENTS_DIR/com.eta444.protonmail-mcp.plist"
  echo -e "${GREEN}protonmail-mcp LaunchAgent loaded.${RESET}"
}

install_tunnel_service() {
  echo -e "${CYAN}=== Installing the cloudflared tunnel LaunchAgent ===${RESET}"
  if [ ! -f "$CF_DIR/cert.pem" ]; then
    echo -e "${YELLOW}No cert.pem: run 'cloudflared tunnel login' first (browser sign-in, you only).${RESET}"
    return 1
  fi
  if [ ! -f "$CF_DIR/$TUNNEL_ID.json" ]; then
    echo -e "${YELLOW}No tunnel credentials for $TUNNEL_ID in $CF_DIR.${RESET}"
    echo "Create the tunnel with:  cloudflared tunnel create $TUNNEL_NAME"
    echo "then DNS with:           cloudflared tunnel route dns $TUNNEL_NAME $MCP_HOSTNAME"
    echo "and re-run with TUNNEL_ID=<new id> set. This script never copies credentials."
    return 1
  fi
  mkdir -p "$CF_DIR"
  render "$REPO_DIR/cloudflared-config.yml.template" "$CF_DIR/config.yml"
  chmod 600 "$CF_DIR/config.yml"
  render "$REPO_DIR/com.eta444.cloudflared-proton-mcp.plist" "$AGENTS_DIR/com.eta444.cloudflared-proton-mcp.plist"
  launchctl bootout "gui/$UID_NUM/com.eta444.cloudflared-proton-mcp" 2>/dev/null || true
  launchctl bootstrap "gui/$UID_NUM" "$AGENTS_DIR/com.eta444.cloudflared-proton-mcp.plist"
  echo -e "${GREEN}cloudflared LaunchAgent loaded.${RESET}"
}

health_check() {
  echo -e "${CYAN}=== Health check ===${RESET}"
  local code
  code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "http://127.0.0.1:8765/" || true)"
  echo "Local MCP endpoint answered HTTP ${code:-none} (401/404/406 means it is up and token-protected)."
  launchctl print "gui/$UID_NUM/com.eta444.protonmail-mcp" 2>/dev/null | grep -E 'state =|last exit' || true
  launchctl print "gui/$UID_NUM/com.eta444.cloudflared-proton-mcp" 2>/dev/null | grep -E 'state =|last exit' || true
  echo "Logs: ~/Library/Logs/protonmail-mcp.log and ~/Library/Logs/cloudflared-proton-mcp.log"
}

echo -e "${CYAN}Proton Mail Bridge + protonmail-mcp + cloudflared setup (every step is opt-in)${RESET}"

confirm "Check/install prerequisites (Bridge, uv, protonmail-mcp, cloudflared)?" && check_prereqs
if check_keychain; then
  confirm "Install the protonmail-mcp wrapper + LaunchAgent?" && install_mcp_service
  confirm "Install the cloudflared tunnel LaunchAgent?" && install_tunnel_service
fi
confirm "Run the health check?" && health_check

echo -e "${GREEN}Done.${RESET} Cloudflare Access (app + Service Auth policy + service token) is configured in the Cloudflare dashboard; see README.md."
