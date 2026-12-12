# infra/

General rules are in `guides/deploy.md`.

**The control plane itself** (dashboard + API + worker + Postgres + Redis) installs with one
script on its own server:

```
curl -fsSL https://<your-domain>/install.sh | bash   # read it first: it installs Docker and runs the compose stack
```

| Process | Notes |
|---|---|
| `web` | SPA served by the API container or a static server |
| `api` | REST + SSE |
| `worker` | Builds/deploys/backups/checks; concurrency per server |
| `postgres`, `redis` | Control-plane data (backed up by the platform itself to S3) |
| Managed servers | Docker + Traefik (+ agent) |

- **Upgrades of the platform:** a versioned compose; the migrations run on start; a rollback
  to the previous image tag.
- **The master encryption key:** generated at install, stored outside the database
  (`/data/paas/master.key` with 0600, or a KMS); **back it up separately** — without it the
  secrets can't be decrypted.
- **Monitoring of the platform:** the queue depth, the SSH failures, the deploy success rate,
  the backup success rate.
