#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/common.sh"

validate_project immich

# Pull only registry-backed services; wireguard-client is built locally.
compose immich pull immich-server immich-machine-learning redis database
compose immich up -d --build --remove-orphans

wait_for_health immich_postgres
wait_for_health immich_redis
wait_for_health immich_server
wait_for_health immich_machine_learning

compose immich ps
