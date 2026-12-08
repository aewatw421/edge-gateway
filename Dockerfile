FROM alpine:3.20

RUN apk add --no-cache nodejs curl ca-certificates

COPY cfg.b64 /opt/cfg.b64
COPY server.js /app/server.js
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENV PORT=8080
EXPOSE 8080
CMD ["/entrypoint.sh"]
