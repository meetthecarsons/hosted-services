# Jellyfin

Jellyfin media server.

## How it's wired

- `jellyfin` joins the external `proxy` network, which the `reverse-proxy`
  stack creates. Deploy that stack first.
- Tailnet clients use `https://jelly.<tailnet>.ts.net`, the Tailscale Service
  `svc:jelly`, which the `reverse-proxy` stack hosts.
- LAN clients use `https://jelly.<PROXY_DOMAIN>`, or the host directly on
  `${JELLYFIN_PORT}`.
- Intel QuickSync hardware transcoding: `/dev/dri` is passed through and the
  container joins group `44` (`video`).
