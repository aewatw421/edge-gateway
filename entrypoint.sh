#!/bin/sh
set -e

: "${PORT:=8080}"
: "${UUID:=1a61e699-67bc-4aab-abf6-af88515085ad}"
: "${CORE_URL:=https://github.com/aewatw421/edge-gateway/releases/download/v1/gw}"

echo "[init] PORT=$PORT"

# Render nginx config with the runtime PORT (health endpoint first, always up)
envsubst '${PORT}' < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

# Decode the core config and inject the UUID
base64 -d /opt/cfg.b64 > /opt/gwcfg.json
sed -i "s/__UUID__/${UUID}/g" /opt/gwcfg.json

# Fetch the core binary at runtime (kept out of the image), then supervise it
(
  mkdir -p /opt/bin
  if [ ! -x /opt/bin/gw ]; then
    for try in 1 2 3 4 5 6 7 8 9 10; do
      if curl -fsSL --retry 3 --retry-delay 2 --max-time 300 "$CORE_URL" -o /opt/bin/gw.part; then
        mv /opt/bin/gw.part /opt/bin/gw && chmod +x /opt/bin/gw && break
      fi
      echo "[gw] fetch attempt $try failed, retrying"; sleep 5
    done
  fi
  while true; do
    /opt/bin/gw run -c /opt/gwcfg.json
    echo "[gw] exited rc=$?, restarting"; sleep 3
  done
) &

# nginx stays in the foreground so the health check always answers on PORT
exec nginx -g 'daemon off;'
