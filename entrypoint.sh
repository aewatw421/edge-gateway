#!/bin/sh
set -e

: "${PORT:=8080}"
: "${UUID:=1a61e699-67bc-4aab-abf6-af88515085ad}"

echo "[init] PORT=$PORT"

# Render nginx config with the runtime PORT
envsubst '${PORT}' < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

# Decode the core config and inject the UUID
base64 -d /opt/cfg.b64 > /opt/gwcfg.json
sed -i "s/__UUID__/${UUID}/g" /opt/gwcfg.json

# Supervise the core binary (restart on crash)
( while true; do /opt/bin/gw run -c /opt/gwcfg.json; echo "[gw] exited rc=$?, restarting"; sleep 2; done ) &

# nginx stays in the foreground so the health check always answers on PORT
exec nginx -g 'daemon off;'
