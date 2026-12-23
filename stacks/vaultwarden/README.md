# Vaultwarden

A Bitwarden-compatible password manager server.

## How it's wired

- `vaultwarden` joins the external `proxy` network, which the `reverse-proxy`
  stack creates. Deploy that stack first. It publishes no ports on the host.
- Tailnet clients use `https://vault.<tailnet>.ts.net`, the Tailscale Service
  `svc:vault`, which the `reverse-proxy` stack hosts. `DOMAIN` is set to this
  name, so Bitwarden apps and passkeys use it.
- `https://vault.<PROXY_DOMAIN>` reaches the same server on the LAN. Passkeys
  and links the server generates still refer to `DOMAIN`.

## Configuration

`.env` comes from `.env.sops`; `.env.example` lists the keys. Sign-ups and
invitations are set in `compose.yaml` (`SIGNUPS_ALLOWED`,
`INVITATIONS_ALLOWED`).

## Storage

`DATA_DIR` holds the SQLite database and the server's RSA key.
