# Audiobookshelf

Audiobookshelf, serving both the owner's wife's audiobook library (see
`planning/audiobook-library.md` in the outer repo) and a shared podcast
library (see `planning/podcast-library.md`).

## How it's wired

- `audiobookshelf` joins the external `proxy` network, which the `reverse-proxy`
  stack creates. Deploy that stack first.
- Tailnet clients use `https://audiobooks.<tailnet>.ts.net`, the Tailscale Service
  `svc:audiobooks`, which the `reverse-proxy` stack hosts.
- LAN clients use `https://audiobooks.<PROXY_DOMAIN>`, or the host directly on
  `${ABS_PORT}`.
- `ABS_AUDIOBOOKS` bind-mounts the library root
  (`/mnt/bulk-pool-01/data/media/audiobooks`), the same path the
  `syncthing` stack's `_incoming` folder lands purchased zips into and
  (eventually) the Listenarr torrent-acquisition path hardlinks into.
- `ABS_PODCASTS` bind-mounts a second library root
  (`/mnt/bulk-pool-01/data/media/podcasts`), added as a separate
  Audiobookshelf library of type Podcast. Unlike audiobooks, nothing
  external populates this path — Audiobookshelf's own scheduler downloads
  new episodes directly from each subscribed show's RSS feed.

## Metadata providers

Audiobookshelf's default metadata providers (Audible, OpenLibrary) need no
API key. Only chase a provider key if match quality on real titles turns
out to be poor — see `planning/audiobook-library.md`'s open questions.
