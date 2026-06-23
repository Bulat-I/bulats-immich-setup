#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/common.sh"

validate_all

compose authentik up -d --remove-orphans
compose immich up -d --build --remove-orphans
compose bot up -d --remove-orphans

wait_for_health authentik-db
wait_for_health authentik-server
wait_for_health immich_postgres
wait_for_health immich_redis
wait_for_health immich_server
wait_for_health immich_machine_learning

"$SCRIPT_DIR/status.sh"
