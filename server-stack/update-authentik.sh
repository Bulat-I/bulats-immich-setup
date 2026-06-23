#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/common.sh"

validate_project authentik

echo "Pulling the versions selected by $AUTHENTIK_COMPOSE."
echo "Review Authentik release notes before changing AUTHENTIK_TAG."
compose authentik pull
compose authentik up -d --remove-orphans

wait_for_health authentik-db
wait_for_health authentik-server
wait_for_health authentik-worker

compose authentik ps
