#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/common.sh"

BACKUP_SCRIPT="${BACKUP_SCRIPT:-$IMMICH_DIR/immich_backup.sh}"

[ -f "$BACKUP_SCRIPT" ] || die "Backup script does not exist: $BACKUP_SCRIPT"
[ -x "$BACKUP_SCRIPT" ] || die "Backup script is not executable: $BACKUP_SCRIPT"

validate_project immich
validate_project authentik

exec "$BACKUP_SCRIPT"
