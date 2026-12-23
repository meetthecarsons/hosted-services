#!/bin/sh
# Advertise the tailnet names this stack hosts, as Tailscale Services. Each one
# must be defined in the admin console. The config persists in the
# reverse-proxy-ts volume, so run this after adding a line or losing the volume.
set -eu

serve() {
  docker exec reverse-proxy-ts tailscale serve --service="svc:$1" --https=443 "$2"
}

serve music http://navidrome:4533
serve jelly http://jellyfin:8096
serve audiobooks http://audiobookshelf:80
serve librofm http://librofm-downloader:8080
serve glance http://glance:8080
serve photos http://immich-server:2283
serve graf http://grafana:3000
serve vault http://vaultwarden:80
serve ha http://192.168.40.10:8123
