# Reverse proxy

Caddy and a Tailscale container (`reverse-proxy-ts`). Caddy serves
`<name>.<PROXY_DOMAIN>` to the LAN on tardis's ports 80 and 443.

| Name | Backend |
|---|---|
| `https://ha.<PROXY_DOMAIN>` | Home Assistant, `192.168.40.10:8123` |
| `https://music.<PROXY_DOMAIN>` | `navidrome:4533`, over the `proxy` network |
| `https://jelly.<PROXY_DOMAIN>` | `jellyfin:8096`, over the `proxy` network |
| `https://audiobooks.<PROXY_DOMAIN>` | `audiobookshelf:80`, over the `proxy` network |
| `https://librofm.<PROXY_DOMAIN>` | `librofm-downloader:8080`, over the `proxy` network |
| `https://photos.<PROXY_DOMAIN>` | `immich-server:2283`, over the `proxy` network |
| `https://graf.<PROXY_DOMAIN>` | `grafana:3000`, over the `proxy` network |
| `https://vault.<PROXY_DOMAIN>` | `vaultwarden:80`, over the `proxy` network |
| `https://glance.<PROXY_DOMAIN>` | `glance:8080`, over the `proxy` network |
| `https://sonarr.<PROXY_DOMAIN>` | `192.168.60.80:8989` |
| `https://sonarr-anime.<PROXY_DOMAIN>` | `192.168.60.80:8990` |
| `https://radarr.<PROXY_DOMAIN>` | `192.168.60.80:7878` |
| `https://radarr-anime.<PROXY_DOMAIN>` | `192.168.60.80:7879` |
| `https://prowlarr.<PROXY_DOMAIN>` | `192.168.60.80:9696` |
| `https://prowlarr-public.<PROXY_DOMAIN>` | `192.168.60.80:9697` |
| `https://bazarr.<PROXY_DOMAIN>` | `192.168.60.80:6767` |
| `https://qbittorrent.<PROXY_DOMAIN>` | `192.168.60.80:8081` |
| `https://listenarr.<PROXY_DOMAIN>` | `192.168.60.80:4545` |

## How it's wired

- `caddy` has its own network namespace and publishes ports 80 and 443, so
  restarting `reverse-proxy-ts` does not affect the LAN names.
- `reverse-proxy-ts` joins the tailnet as `proxy`, tagged `tag:containers`, and hosts the
  Tailscale Services listed below.
- The stack creates a Docker network named `proxy`. A stack that joins it as an
  external network is reachable from Caddy by container name.
- One Let's Encrypt wildcard certificate covers `*.<PROXY_DOMAIN>`, proven
  through a DNS challenge at Hurricane Electric. A new service needs only a
  Caddyfile block.

## Tailnet names

| Service | Backend |
|---|---|
| `svc:music` | `http://navidrome:4533` |
| `svc:ha` | `http://192.168.40.10:8123` |
| `svc:vault` | `http://vaultwarden:80` |
| `svc:photos` | `http://immich-server:2283` |
| `svc:graf` | `http://grafana:3000` |
| `svc:jelly` | `http://jellyfin:8096` |
| `svc:audiobooks` | `http://audiobookshelf:80` |
| `svc:librofm` | `http://librofm-downloader:8080` |
| `svc:glance` | `http://glance:8080` |

`serve-services.sh` holds the list. Run it after `make deploy` when you add a
line. Each Service also needs, in the Tailscale admin console, a definition with
endpoint `tcp:443` and an `autoApprovers` entry for `tag:containers`. A machine
with the same name must be renamed first.

Define the Service before running the script. If a Service was advertised
before it existed, or under a wrong name, it stays unapproved. Clear it and run
the script again:

```bash
docker exec reverse-proxy-ts tailscale serve clear svc:<name>
```

## Requirements outside this stack

- **DNS:** one wildcard host override on OPNsense, `*.<PROXY_DOMAIN>` to
  `192.168.60.80`. Don't add an override for a single name under it: Unbound
  then fails to start. No public address record is needed.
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
