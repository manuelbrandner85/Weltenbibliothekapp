#!/usr/bin/env bash
# Runs on the VPS (root) after the LiveKit container is up.
# - Removes the retired Mensaena LiveKit stack (approved by the owner).
# - Stops the crash-looping Traefik container (port conflict with Caddy);
#   the container is kept so it can be restored if ever needed.
# - Makes the system Caddy the TLS front for livekit-wb.
set -euo pipefail
HOST=livekit-wb.srv1438024.hstgr.cloud

for c in livekit-livekit-1 livekit-redis-1; do
  if docker inspect "$c" >/dev/null 2>&1; then
    docker rm -f "$c" >/dev/null
    echo "removed Mensaena container $c"
  fi
done

for c in $(docker ps -a --format '{{.Names}}' | grep -i '^traefik' || true); do
  docker update --restart=no "$c" >/dev/null || true
  docker stop "$c" >/dev/null 2>&1 || true
  echo "stopped $c (restart policy disabled)"
done

if ! command -v caddy >/dev/null 2>&1; then
  echo "caddy not installed"; exit 1
fi
if [ -f /etc/caddy/Caddyfile ] && grep -q mensaena /etc/caddy/Caddyfile \
   && [ ! -f /etc/caddy/Caddyfile.mensaena.bak ]; then
  cp /etc/caddy/Caddyfile /etc/caddy/Caddyfile.mensaena.bak
  echo "backed up old Caddyfile"
fi
install -m 644 /tmp/livekit-wb-Caddyfile /etc/caddy/Caddyfile
caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
systemctl reload caddy || systemctl restart caddy

for i in $(seq 1 30); do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 \
    --resolve "$HOST:443:127.0.0.1" "https://$HOST/" || true)
  if [ "$code" = "200" ]; then echo "HTTPS OK via Caddy ($HOST)"; exit 0; fi
  sleep 4
done
echo "HTTPS not ready after 120s"
journalctl -u caddy --since '-3min' --no-pager | tail -20 | cut -c1-300
exit 1
