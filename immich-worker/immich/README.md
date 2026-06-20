# Immich stack

This Compose stack uses:

- Immich server with `/dev/dri` exposed for hardware transcoding.
- Immich machine learning with the OpenVINO image and Intel GPU access.
- Valkey for cache/queue storage.
- PostgreSQL 14 with VectorChord.
- An optional WireGuard client profile.

## Start

```bash
cp .env.example .env
# Edit .env before continuing.
docker compose config -q
docker compose up -d
```

For the optional WireGuard service:

```bash
cp wg0.conf.example wg0.conf
# Fill wg0.conf locally. Never commit it.
docker compose --profile wireguard up -d
```
