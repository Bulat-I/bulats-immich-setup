# Authentik stack

This is the current Authentik deployment shape: Authentik server and worker with
PostgreSQL 16. Redis is not required by this deployment.

```bash
cp .env.example .env
# Replace every placeholder before continuing.
docker compose config -q
docker compose up -d
```
