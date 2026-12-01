# Proton Mail Bridge + protonmail-mcp + Cloudflare Tunnel

This folder reproduces the setup that lets Grok Bot read my Proton Mail (search, list, read, **draft only**) through an MCP server. No secrets live in this repo: the scripts and templates only reference Keychain item names.

```text
Grok Bot ──HTTPS──> Cloudflare Access (service token) ──> cloudflared tunnel ──> protonmail-mcp :8765 ──IMAP/SMTP──> Proton Mail Bridge :1144/:1026 ──> Proton
```

## Files

- `setup-protonmail-mcp.sh`: interactive, every step opt-in. Checks prerequisites, checks Keychain items (existence only), installs the wrapper and both LaunchAgents, runs a health check. Validate edits with `bash -n`.
- `protonmail-mcp-run`: wrapper symlinked to `~/.local/bin/protonmail-mcp-run`. Reads the two secrets from the Keychain at start-up and starts `protonmail-mcp --http`. Safety defaults: `PROTONMAIL_SEND_MODE=draft_only`, `PROTONMAIL_ALLOW_DESTRUCTIVE=false`, host allow-list limited to the tunnel hostname plus localhost.
- `com.eta444.protonmail-mcp.plist`: LaunchAgent template for the wrapper (`__HOME__` is filled in when installed).
- `com.eta444.cloudflared-proton-mcp.plist`: LaunchAgent template for the tunnel.
- `cloudflared-config.yml.template`: becomes `~/.cloudflared/config.yml` (`proton-mcp.georgedreemer.com` → `http://127.0.0.1:8765`).

## Keychain items (names only, account = `$USER`)

| Item | Used by | What it is |
|------|---------|------------|
| `protonmail-mcp-bridge` | `protonmail-mcp-run` | Bridge-generated IMAP/SMTP password (Bridge app → account → Mailbox configuration), not the Proton login password |
| `protonmail-mcp-http-token` | `protonmail-mcp-run` | bearer token protecting the local MCP HTTP endpoint |
| `cf-access-proton-mcp-client-id` | Grok Bot connector | Cloudflare Access service token client id |
| `cf-access-proton-mcp-client-secret` | Grok Bot connector | Cloudflare Access service token client secret |

Add an item with a Terminal prompt so the value never lands in shell history (a trailing `-w` with no value makes macOS ask for it), and keep a copy in 1Password:

```bash
security add-generic-password -a "$USER" -s protonmail-mcp-bridge -w
```

## Manual, one-time parts (not scripted on purpose)

1. **Bridge:** install (`brew install --cask proton-mail-bridge`), sign in, let the first sync finish. This Mac listens on IMAP `1144` and SMTP `1026`, not the `1143`/`1025` defaults.
2. **protonmail-mcp:** `uv tool install git+https://github.com/mattias242/protonmail-mcp-server@6413d8d`. That commit is pinned because the v0.4.0 release has no HTTP mode.
3. **Tunnel:** `cloudflared tunnel login`, `cloudflared tunnel create proton-mcp`, then `cloudflared tunnel route dns proton-mcp proton-mcp.georgedreemer.com`. `cert.pem` and the tunnel credentials JSON stay in `~/.cloudflared/` (mode 600) and are never copied or committed.
4. **Cloudflare Zero Trust (dashboard):** self-hosted Access application `proton-mcp` on `proton-mcp.georgedreemer.com`, policy `grok-bot-service-token` (action Service Auth) with the service token `grok-bot-proton-mcp`. The token's client id and secret go into the two `cf-access-*` Keychain items.

## Run it

```bash
bash ~/dev/dreemdev/tools/configs/protonmail-mcp/setup-protonmail-mcp.sh
```

Logs: `~/Library/Logs/protonmail-mcp.log`, `~/Library/Logs/cloudflared-proton-mcp.log`, audit trail `~/Library/Logs/protonmail-mcp-audit.log`.

```bash
# Restart a service
launchctl kickstart -k gui/$(id -u)/com.eta444.protonmail-mcp
launchctl kickstart -k gui/$(id -u)/com.eta444.cloudflared-proton-mcp
```

If the MCP stops answering after a Bridge update, check Bridge is running and signed in, then regenerate the Bridge password and update the `protonmail-mcp-bridge` Keychain item.
