#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/common.sh"

validate_project bot
compose bot pull --ignore-buildable
compose bot up -d --build --remove-orphans
compose bot ps
