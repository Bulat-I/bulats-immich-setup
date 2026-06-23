#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/common.sh"

validate_all

compose bot stop
compose immich stop
compose authentik stop

"$SCRIPT_DIR/status.sh"
