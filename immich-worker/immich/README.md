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

The WireGuard entrypoint detects the host's default-route interface for NAT.
Set `WG_EGRESS_INTERFACE` only when an explicit interface is required. Firewall
rules are checked before insertion so container restarts do not accumulate
duplicates.
