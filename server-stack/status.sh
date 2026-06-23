#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/common.sh"

printf 'Configured Compose files\n'
printf '  Immich:   %s\n' "$IMMICH_COMPOSE"
printf '  Authentik:%s\n' " $AUTHENTIK_COMPOSE"
printf '  Bot:      %s\n' "$BOT_COMPOSE"

printf '\nCompose validation\n'
validation_failed=false
for project in immich authentik bot; do
  if check_project "$project" >/dev/null 2>&1; then
    printf '  %-9s OK\n' "$project"
  else
    printf '  %-9s FAILED\n' "$project"
    validation_failed=true
  fi
done

printf '\nCompose projects\n'
docker compose ls

printf '\nManaged containers\n'
for container in \
  immich_server immich_postgres immich_redis immich_machine_learning \
  wireguard-client authentik-server authentik-worker authentik-db \
  immich-telegram-sync telegram-bot-api
do
  if docker inspect "$container" >/dev/null 2>&1; then
    docker inspect "$container" --format \
      '{{.Name}} state={{.State.Status}} health={{if .State.Health}}{{.State.Health.Status}}{{else}}n/a{{end}} restarts={{.RestartCount}} compose={{index .Config.Labels "com.docker.compose.project.config_files"}}'
  else
    printf '/%s state=missing\n' "$container"
  fi
done

printf '\nLegacy Compose labels\n'
legacy_found=false
for container_id in $(docker ps -aq); do
  container=$(
    docker inspect "$container_id" --format '{{.Name}}' 2>/dev/null || true
  )
  compose_file=$(
    docker inspect "$container_id" \
      --format '{{index .Config.Labels "com.docker.compose.project.config_files"}}' \
      2>/dev/null || true
  )
  case "$compose_file" in
    *old_docker-compose*|*.before-*)
      printf '  %s -> %s\n' "$container" "$compose_file"
      legacy_found=true
      ;;
  esac
done
if [ "$legacy_found" = false ]; then
  printf '  none\n'
fi

printf '\nDisk usage\n'
df -h / /dev/data_pool /dev/backup 2>/dev/null || df -h /

if [ "$validation_failed" = true ]; then
  exit 1
fi
