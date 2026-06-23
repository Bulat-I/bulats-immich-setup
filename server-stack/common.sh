#!/bin/sh
set -eu

STACK_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

STACK_ROOT="${STACK_ROOT:-$HOME}"

IMMICH_DIR="${IMMICH_DIR:-$STACK_ROOT/immich}"
IMMICH_COMPOSE="${IMMICH_COMPOSE:-$IMMICH_DIR/compose.yml}"
AUTHENTIK_DIR="${AUTHENTIK_DIR:-$STACK_ROOT/authentik}"
AUTHENTIK_COMPOSE="${AUTHENTIK_COMPOSE:-$AUTHENTIK_DIR/compose.yml}"
BOT_DIR="${BOT_DIR:-$STACK_ROOT/immich-telegram-sync}"
BOT_COMPOSE="${BOT_COMPOSE:-$BOT_DIR/docker-compose.yml}"

die() {
  echo "ERROR: $*" >&2
  exit 1
}

project_dir() {
  case "$1" in
    immich) printf '%s\n' "$IMMICH_DIR" ;;
    authentik) printf '%s\n' "$AUTHENTIK_DIR" ;;
    bot) printf '%s\n' "$BOT_DIR" ;;
    *) die "Unknown project: $1" ;;
  esac
}

project_compose() {
  case "$1" in
    immich) printf '%s\n' "$IMMICH_COMPOSE" ;;
    authentik) printf '%s\n' "$AUTHENTIK_COMPOSE" ;;
    bot) printf '%s\n' "$BOT_COMPOSE" ;;
    *) die "Unknown project: $1" ;;
  esac
}

compose() {
  project="$1"
  shift
  directory=$(project_dir "$project")
  compose_file=$(project_compose "$project")
  docker compose -f "$compose_file" --project-directory "$directory" "$@"
}

check_project() {
  project="$1"
  directory=$(project_dir "$project")
  compose_file=$(project_compose "$project")

  [ -d "$directory" ] || {
    echo "$project directory does not exist: $directory" >&2
    return 1
  }
  [ -f "$compose_file" ] || {
    echo "$project Compose file does not exist: $compose_file" >&2
    return 1
  }

  case "$compose_file" in
    *old_docker-compose*|*.before-*)
      echo "$project points to an archived Compose file: $compose_file" >&2
      return 1
      ;;
  esac

  compose "$project" config -q
}

validate_project() {
  project="$1"
  check_project "$project" ||
    die "$project Compose validation failed: $(project_compose "$project")"
}

validate_all() {
  validate_project authentik
  validate_project immich
  validate_project bot
}

wait_for_health() {
  container="$1"
  timeout="${2:-180}"
  elapsed=0

  while [ "$elapsed" -lt "$timeout" ]; do
    state=$(docker inspect "$container" \
      --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}' \
      2>/dev/null || true)
    case "$state" in
      healthy|running) return 0 ;;
      unhealthy|exited|dead)
        die "$container entered state: $state"
        ;;
    esac
    sleep 2
    elapsed=$((elapsed + 2))
  done

  die "Timed out waiting for $container after ${timeout}s"
}
