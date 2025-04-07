FROM alpine:latest

RUN apk update && apk add --no-cache wireguard-tools iptables bash curl

COPY wg0.conf /etc/wireguard/wg0.conf
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
