# Bulat's Immich setup

Public-safe configuration examples for a self-hosted Immich appliance:

- `immich-worker/immich`: Immich, VectorChord PostgreSQL, Valkey, Intel GPU
  transcoding/OpenVINO, optional WireGuard, and a Borg backup script.
- `immich-worker/authentik`: Authentik with PostgreSQL and no Redis dependency.
- `server-stack`: validated operator scripts for starting, stopping, updating,
  checking, and backing up the three Compose projects.
- `reverse-proxy`: reverse-proxy examples retained from the original repository.
- `vm-host`: the libvirt VM definition retained from the original repository.

The Immich-to-Telegram bot is maintained separately at
[Bulat-I/immich-telegram-sync](https://github.com/Bulat-I/immich-telegram-sync).

## Secrets

Real `.env`, `wg0.conf`, database dumps, credentials, keys, and runtime state are
deliberately excluded. Copy each `.env.example` to `.env`, copy
`wg0.conf.example` to `wg0.conf` only when WireGuard is needed, and fill those
files locally.
