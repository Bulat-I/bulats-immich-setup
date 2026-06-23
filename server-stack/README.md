# Mini-PC Stack Operations

This folder is a thin control layer over three independent Compose projects:

- Immich: `~/immich/compose.yml`
- Authentik: `~/authentik/compose.yml`
- Immich Telegram sync: `~/immich-telegram-sync/docker-compose.yml`

The scripts deliberately reject archived names such as `old_docker-compose.yaml`
and validate each project with `docker compose config -q` before making changes.
Keeping the projects separate limits upgrade blast radius and avoids environment
variable collisions.

## Common commands

The scripts work from any current directory:

```sh
~/server-stack/status.sh
~/server-stack/start-all.sh
~/server-stack/stop-all.sh
~/server-stack/logs.sh bot
~/server-stack/logs.sh immich immich-server
~/server-stack/logs.sh authentik server
~/server-stack/backup-now.sh
```

`status.sh` shows the configured Compose files, validates them, lists managed
container health/restart counts, and reports containers that still carry legacy
Compose labels.

## Updates

Use targeted updates:

```sh
~/server-stack/update-bot.sh
~/server-stack/update-immich.sh
~/server-stack/update-authentik.sh
```

`update-immich.sh` pulls registry images and rebuilds the local
`wireguard-client` image so entrypoint/NAT fixes are retained. It waits for the
database, Valkey, API, and machine-learning containers to become healthy.

`update-authentik.sh` uses the version selected by the current Compose file.
Review upstream release notes before changing `AUTHENTIK_TAG`.

## Optional overrides

Paths can be overridden for testing:

```sh
STACK_ROOT=/path/to/stack-root \
IMMICH_DIR=/path/to/immich \
IMMICH_COMPOSE=/path/to/immich/compose.yml \
~/server-stack/status.sh
```
