#!/bin/sh
# Advertise the tailnet names this stack hosts, as Tailscale Services. Each one
# must be defined in the admin console. The config persists in the
# reverse-proxy-ts volume, so run this after adding a line or losing the volume.
set -eu

serve() {
  docker exec reverse-proxy-ts tailscale serve --service="svc:$1" --https=443 "$2"
}

serve music http://navidrome:4533
