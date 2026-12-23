# Navidrome

Navidrome, serving the owner's wife's Bandcamp purchases as a Spotify-like music
library (see `planning/music-library.md` in the outer repo).

## How it's wired

- `navidrome` joins the external `proxy` network, which the `reverse-proxy`
  stack creates. Deploy that stack first.
- Tailnet clients (including Subsonic-compatible mobile apps) use
  `https://music.<tailnet>.ts.net`, the Tailscale Service `svc:music`, which
  the `reverse-proxy` stack hosts.
- LAN clients use `https://music.<PROXY_DOMAIN>`, or the host directly on
  `${NAVIDROME_PORT}`.
- The official image has no `PUID`/`PGID` environment variables; ownership
  is set via the compose `user:` field instead (`2000:2000`, the `apps`
  service user).
- `NAVIDROME_MUSIC` bind-mounts the library root
  (`/mnt/bulk-pool-01/data/media/music`), read-only — the same path the
  `bandcampsync` stack writes new purchases into.

## Clients

Navidrome exposes a Subsonic-compatible API, so any Subsonic client
(Symfonium, DSub, Sonixd, Amperfy, …) works against it without a
Navidrome-specific app.
