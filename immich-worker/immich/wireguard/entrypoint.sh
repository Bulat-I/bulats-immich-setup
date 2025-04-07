#!/bin/bash

ip link add wg0 type wireguard
wg setconf wg0 /etc/wireguard/wg0.conf
ip address add 10.0.0.2/24 dev wg0
ip link set wg0 up

iptables -A FORWARD -i wg0 -j ACCEPT
iptables -A FORWARD -o wg0 -j ACCEPT
iptables -t nat -A POSTROUTING -o enp1s0 -j MASQUERADE

echo "nameserver 8.8.8.8" > /etc/resolv.conf

trap "ip link delete wg0" SIGINT SIGTERM

while :; do sleep 2073600; done
#wg-quick up wg0

