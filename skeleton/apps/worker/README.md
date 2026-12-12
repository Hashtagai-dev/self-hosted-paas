# apps/worker

The background job process (pg-boss by default). Same modules as the API, separate entrypoint.

**Jobs** (`src/jobs/`):
- `server.validate / server.install (Docker, Traefik)`
- `build.run`
- `deployment.run`
- `deployment.cleanup (old images, keep N)`
- `backup.run (cron)`
- `health.check (servers, apps)`
- `metrics.collect`
- `certificates.check (expiry)`

**Rules** (`guides/async-work.md`):
- Jobs are idempotent and receive ids, not whole objects.
- Retries with backoff, then a dead-letter state.
- No personal data in payloads or logs.
