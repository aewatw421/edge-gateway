FROM alpine:3.20

RUN apk add --no-cache nginx gettext curl ca-certificates

# Fetch the gateway core binary (static, amd64) from the release asset
RUN mkdir -p /opt/bin \
 && curl -fsSL --retry 5 --retry-delay 2 --max-time 300 \
      "https://github.com/aewatw421/edge-gateway/releases/download/v1/gw" \
      -o /opt/bin/gw \
 && chmod +x /opt/bin/gw \
 && /opt/bin/gw version

COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY cfg.b64 /opt/cfg.b64
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENV PORT=8080
EXPOSE 8080
CMD ["/entrypoint.sh"]
