#!/usr/bin/env sh
set -eu

: "${UPLOAD_LOCATION:?set UPLOAD_LOCATION}"
: "${BACKUP_PATH:?set BACKUP_PATH}"

IMMICH_DB_USER="${IMMICH_DB_USER:-postgres}"
AUTHENTIK_DB_USER="${AUTHENTIK_DB_USER:-authentik}"
TELEGRAM_SYNC_DIR="${TELEGRAM_SYNC_DIR:-/opt/immich-telegram-sync}"
DATABASE_BACKUP_DIR="$UPLOAD_LOCATION/database-backup"

mkdir -p "$DATABASE_BACKUP_DIR/immich-telegram-sync"

docker exec -t immich_postgres pg_dumpall --clean --if-exists \
  --username="$IMMICH_DB_USER" > "$DATABASE_BACKUP_DIR/immich-database.sql"
docker exec -t authentik-db pg_dumpall --clean --if-exists \
  --username="$AUTHENTIK_DB_USER" > "$DATABASE_BACKUP_DIR/authentik-database.sql"

if [ -d "$TELEGRAM_SYNC_DIR" ]; then
  docker compose -f "$TELEGRAM_SYNC_DIR/docker-compose.yml" \
    --project-directory "$TELEGRAM_SYNC_DIR" exec -T immich-telegram-sync \
    python -c 'import sqlite3; src=sqlite3.connect("/app/data/state.sqlite3"); dst=sqlite3.connect("/app/data/state-backup.sqlite3"); src.backup(dst); dst.close(); src.close()'
  cp "$TELEGRAM_SYNC_DIR/data/state-backup.sqlite3" \
    "$DATABASE_BACKUP_DIR/immich-telegram-sync/state.sqlite3"
fi

borg create "$BACKUP_PATH/immich-borg::{now}" "$UPLOAD_LOCATION" \
  --exclude "$UPLOAD_LOCATION/thumbs/" \
  --exclude "$UPLOAD_LOCATION/encoded-video/"
borg prune --keep-weekly=3 --keep-monthly=3 "$BACKUP_PATH/immich-borg"
borg compact "$BACKUP_PATH/immich-borg"
