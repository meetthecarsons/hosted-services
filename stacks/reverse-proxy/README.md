# Reverse proxy

Caddy with a Tailscale sidecar (`reverse-proxy-ts`). Caddy serves
`<name>.<PROXY_DOMAIN>` to the LAN on tardis's ports 80 and 443.

| Name | Backend |
|---|---|
| `https://ha.<PROXY_DOMAIN>` | Home Assistant, `192.168.40.10:8123` |

## How it's wired

- `caddy` runs with `network_mode: service:tailscale`, so its port mappings
  live on the `tailscale` service. Recreate the two together
  (`docker compose up -d`), never the sidecar alone.
- The sidecar joins the tailnet as `proxy`, tagged `tag:containers`. It has no
  serve config, so it publishes no services to the tailnet.
- The stack creates a Docker network named `proxy`. A stack that joins it as an
  external network is reachable from Caddy by container name.
- One Let's Encrypt wildcard certificate covers `*.<PROXY_DOMAIN>`, proven
  through a DNS challenge at Hurricane Electric. A new service needs a
  Caddyfile block and a DNS override, and nothing at he.net.

## Requirements outside this stack

- **DNS:** a host override on OPNsense, `ha.<PROXY_DOMAIN>` to `192.168.60.80`.
  No public address record is needed.
- **he.net:** a TXT record `_acme-challenge.<PROXY_DOMAIN>` with dynamic DNS
  enabled. Its key goes in `.env` as `HE_API_KEY`.
- **Home Assistant:** Settings > System > Network > HTTP server, with
  Trust X-Forwarded-For on and `192.168.60.80` as a trusted proxy. Without it,
  Home Assistant answers `400: Bad Request`.
- **Firewall:** clients need TCP 443 to tardis (UDP 443 for HTTP/3). TRUSTED
  has it; FAMILY does not.

## Changing the Caddyfile

`make deploy` does not restart Caddy when only the Caddyfile changes:

```bash
make deploy SERVICE=reverse-proxy
docker restart caddy
```

A change to the `Dockerfile` needs a rebuild: run `docker compose build --pull`
in `/opt/stacks/reverse-proxy`, then `docker compose up -d`.
