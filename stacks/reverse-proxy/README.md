# Reverse proxy

Caddy with a Tailscale sidecar (`reverse-proxy-ts`). Caddy serves `.lan` names
to the LAN on tardis's ports 80 and 443.

| Name | Backend |
|---|---|
| `https://ha.lan` | Home Assistant, `192.168.40.10:8123` |

## How it's wired

- `caddy` runs with `network_mode: service:tailscale`, so its port mappings
  live on the `tailscale` service. Recreate the two together
  (`docker compose up -d`), never the sidecar alone.
- The sidecar joins the tailnet as `proxy`, tagged `tag:containers`. It has no
  serve config, so it publishes no services to the tailnet.
- The stack creates a Docker network named `proxy`. A stack that joins it as an
  external network is reachable from Caddy by container name.
- Certificates come from Caddy's own CA, stored in the `caddy-data` volume.
  Clients show a warning until they trust its root certificate.

## Requirements outside this stack

- **DNS:** an Unbound host override on OPNsense, `ha.lan` to `192.168.60.80`.
- **Home Assistant:** Settings > System > Network > HTTP server, with
  Trust X-Forwarded-For on and `192.168.60.80` as a trusted proxy. Without it,
  Home Assistant answers `400: Bad Request`.
- **Firewall:** clients need TCP 443 to tardis (UDP 443 for HTTP/3). TRUSTED
  has it; FAMILY does not.

## Trusting the root certificate

Copy it out, then import it on each client:

```bash
docker cp caddy:/data/caddy/pki/authorities/local/root.crt caddy-root.crt
```

Only `root.crt` leaves the host. `root.key`, next to it, can sign a certificate
for any site your devices visit.

## Changing the Caddyfile

`make deploy` does not restart Caddy when only the Caddyfile changes:

```bash
make deploy SERVICE=reverse-proxy
docker restart caddy
```
