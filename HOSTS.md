# Host assignments

This file lists which Docker Compose stacks currently run on each host. It is
for reference only; there is no automation tied to this document.

Stacks on tardis run from deployed copies under `/opt/stacks/<stack>` (see
`make deploy` in the Makefile) — never directly from this repo checkout.

```
tardis (ds-s-01, 192.168.60.80 / tailnet "tardis")
  - arrgh-proton      # gluetun VPN + qbittorrent + *arr download suite (incl. listenarr, audiobooks, a public-tracker prowlarr on :9697)
  - audiobookshelf    # audiobook library + progress sync (tailnet "audiobooks", via reverse-proxy)
  - bandcampsync      # polls Bandcamp account, downloads new purchases into the music library; no sidecar, no UI
  - librofm-downloader # polls Libro.fm account, downloads new purchases into the audiobooks library (tailnet "librofm", via reverse-proxy)
  - glance            # dashboard (tailnet "glance", via reverse-proxy)
  - immich            # photos (tailnet "photos", via reverse-proxy)
  - jellyfin          # media server (tailnet "jelly", via reverse-proxy)
  - monitoring        # prometheus + grafana + alertmanager + ntfy bridge + cadvisor + node_exporter (tailnet "graf", via reverse-proxy)
  - navidrome         # music library, Subsonic API (tailnet "music", via reverse-proxy)
  - reverse-proxy     # Caddy on :80/:443, HTTPS for *.<PROXY_DOMAIN> on the LAN (tailnet "proxy")
  - syncthing         # phone-to-tardis file sync (audiobook downloads, SMS/MMS backup); no sidecar, bound to tardis's own tailnet address
  - vaultwarden       # password manager (tailnet "vault", via reverse-proxy)

crafty (192.168.60.81 / tailnet "crafty")
  - minecraft-java         # Fabric Java server (WorldEdit, Simple Voice Chat), RCON enabled
  - minecraft-vanilla-plus # personal Fabric server, fixed seed, RCON enabled (ports 25566/25576)
  - makemkv                # disc ripper (rip-only, jlesage/docker-makemkv, auto-rip-on-insert)
  - palworld               # dedicated server + palworld-exporter (Prometheus metrics, not yet scraped)
  - cadvisor               # per-container metrics on :8085, scraped by tardis Prometheus (host label "crafty")
```

Not deployed anywhere right now (repo definitions only):

```
  - mealie            # stale deployed copy in /opt/stacks/mealie, not running
  - nextcloud
  - minecraft-bedrock
  - internal / random
  - arm               # disc ripper; not running
```

Decommissioned: delamain (its stacks moved to tardis or were retired).
Retired on tardis: homeassistant (migrated to another host ~2026-06-17;
leftover /opt/stacks/homeassistant + appdata pending deletion), tsdproxy
(removed 2026-07-03).

Update this file whenever you add, remove, or relocate a stack.
