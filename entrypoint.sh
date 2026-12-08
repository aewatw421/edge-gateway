#!/bin/sh
set -e

: "${PORT:=8080}"
: "${UUID:=1a61e699-67bc-4aab-abf6-af88515085ad}"
: "${CORE_URL:=https://github.com/aewatw421/edge-gateway/releases/download/v1/gw}"

echo "[init] PORT=$PORT user=$(id -u)"

# Decode the core config and inject the UUID (writable /tmp)
base64 -d /opt/cfg.b64 > /tmp/gwcfg.json
sed -i "s/__UUID__/${UUID}/g" /tmp/gwcfg.json

# Fetch the core binary at runtime (kept out of the image), then supervise it
(
  mkdir -p /tmp/bin
  if [ ! -x /tmp/bin/gw ]; then
    for try in 1 2 3 4 5 6 7 8 9 10; do
      if curl -fsSL --retry 3 --retry-delay 2 --max-time 300 "$CORE_URL" -o /tmp/bin/gw.part; then
        mv /tmp/bin/gw.part /tmp/bin/gw && chmod +x /tmp/bin/gw && break
      fi
      echo "[gw] fetch attempt $try failed, retrying"; sleep 5
    done
  fi
  while true; do
    [ -x /tmp/bin/gw ] && /tmp/bin/gw run -c /tmp/gwcfg.json
    echo "[gw] core exited rc=$?, restarting"; sleep 3
  done
) &

# Foreground: HTTP front (health + WebSocket passthrough)
exec node /app/server.js
