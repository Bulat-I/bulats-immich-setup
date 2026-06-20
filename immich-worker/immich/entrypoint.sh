#!/usr/bin/env bash
set -euo pipefail

WG_IFACE="${WG_IFACE:-wg0}"
WG_CONF="${WG_CONF:-/etc/wireguard/wg0.conf}"
WG_ADDRESS="${WG_ADDRESS:-10.0.0.2/24}"
WG_PING_TARGET="${WG_PING_TARGET:-10.0.0.1}"
WG_EGRESS_INTERFACE="${WG_EGRESS_INTERFACE:-eth0}"
WG_DNS_SERVER="${WG_DNS_SERVER:-1.1.1.1}"
SLEEP_SEC="${SLEEP_SEC:-30}"

add_filter_rule() {
  chain="$1"
  shift
  iptables -C "$chain" "$@" >/dev/null 2>&1 ||
    iptables -A "$chain" "$@"
}

start_wg() {
  ip link add "$WG_IFACE" type wireguard 2>/dev/null || true
  wg setconf "$WG_IFACE" "$WG_CONF"
  ip address add "$WG_ADDRESS" dev "$WG_IFACE" 2>/dev/null || true
  ip link set "$WG_IFACE" up

  add_filter_rule FORWARD -i "$WG_IFACE" -j ACCEPT
  add_filter_rule FORWARD -o "$WG_IFACE" -j ACCEPT
  iptables -t nat -C POSTROUTING -o "$WG_EGRESS_INTERFACE" -j MASQUERADE >/dev/null 2>&1 ||
    iptables -t nat -A POSTROUTING -o "$WG_EGRESS_INTERFACE" -j MASQUERADE

  printf 'nameserver %s\n' "$WG_DNS_SERVER" > /etc/resolv.conf
}

stop_wg() {
  ip link delete "$WG_IFACE" 2>/dev/null || true
}

trap 'stop_wg; exit 0' SIGINT SIGTERM
start_wg

while true; do
  if ping -c1 -W3 "$WG_PING_TARGET" >/dev/null 2>&1; then
    sleep "$SLEEP_SEC"
    continue
  fi

  echo "$(date) WireGuard down, restarting interface..."
  stop_wg
  sleep 2
  start_wg
  sleep "$SLEEP_SEC"
done
