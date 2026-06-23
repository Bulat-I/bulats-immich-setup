#!/usr/bin/env bash
set -euo pipefail

WG_IFACE="${WG_IFACE:-wg0}"
WG_CONF="${WG_CONF:-/etc/wireguard/wg0.conf}"
WG_ADDRESS="${WG_ADDRESS:-10.0.0.2/24}"
WG_NETWORK="${WG_NETWORK:-10.0.0.0/24}"
WG_PING_TARGET="${WG_PING_TARGET:-10.0.0.1}"
WG_DNS_SERVER="${WG_DNS_SERVER:-1.1.1.1}"
SLEEP_SEC="${SLEEP_SEC:-30}"

default_egress_interface() {
  ip route show default | awk 'NR == 1 { print $5 }'
}

add_filter_rule() {
  chain="$1"
  shift
  iptables -C "$chain" "$@" >/dev/null 2>&1 ||
    iptables -A "$chain" "$@"
}

add_nat_rule() {
  iptables -t nat -C POSTROUTING -s "$WG_NETWORK" -o "$egress_interface" \
    -j MASQUERADE >/dev/null 2>&1 ||
    iptables -t nat -A POSTROUTING -s "$WG_NETWORK" -o "$egress_interface" \
      -j MASQUERADE
}

start_wg() {
  egress_interface="${WG_EGRESS_INTERFACE:-$(default_egress_interface)}"
  if [ -z "$egress_interface" ] ||
    ! ip link show "$egress_interface" >/dev/null 2>&1; then
    echo "Cannot determine a valid LAN egress interface" >&2
    exit 1
  fi

  ip link add "$WG_IFACE" type wireguard 2>/dev/null || true
  wg setconf "$WG_IFACE" "$WG_CONF"
  ip address add "$WG_ADDRESS" dev "$WG_IFACE" 2>/dev/null || true
  ip link set "$WG_IFACE" up

  add_filter_rule FORWARD -i "$WG_IFACE" -j ACCEPT
  add_filter_rule FORWARD -o "$WG_IFACE" -j ACCEPT
  add_nat_rule

  printf 'nameserver %s\n' "$WG_DNS_SERVER" > /etc/resolv.conf
  echo "WireGuard started: address=$WG_ADDRESS egress=$egress_interface"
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
