#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/common.sh"

project="${1:-}"
if [ -z "$project" ]; then
  echo "Usage: $0 immich|authentik|bot [service]" >&2
  exit 2
fi
shift || true

validate_project "$project"
compose "$project" logs --tail="${LOG_TAIL:-200}" -f "$@"
