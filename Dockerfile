FROM alpine:3.20

RUN apk add --no-cache nginx gettext curl ca-certificates

COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY cfg.b64 /opt/cfg.b64
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENV PORT=8080
EXPOSE 8080
CMD ["/entrypoint.sh"]
