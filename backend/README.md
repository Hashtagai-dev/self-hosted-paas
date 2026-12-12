# backend/

**Read when:** building the API or the worker.

```
apps/api/src/modules/
├── servers/        add, validate, install, health, metrics
├── projects/  environments/
├── applications/   settings, detect
├── builds/         plan (examples/detect-build.ts), generate Dockerfile, run, logs
├── deployments/    the step machine (examples/deploy.ts), switch, rollback, cleanup
├── domains/        DNS check, Traefik labels, certificates
├── env-vars/       encryption, masking, reveal
├── services/       templates, compose up/down, volumes
├── backups/        schedules, run, restore, verify
├── git-providers/  GitHub App, webhooks, previews
└── audit/  notifications/ (email, Slack, Discord, Telegram)
apps/worker/src/ssh/   connection pool, typed operations, shell quoting, streaming
```

## Examples (the hard parts; type-checked and tested)

| File | Shows |
|---|---|
| `modules/builds/examples/detect-build.ts` | Choosing how to build and run from the repository files (Next.js, Angular SSR/static, Vite, NestJS, Python, Go, static) |
| `modules/deployments/examples/deploy.ts` | The deployment steps with health checks, cancel rules, failure before/after the switch; Traefik labels for domains with HTTPS |
| `../data/schema.sql` | One active and one serving deployment per app, `switch_serving`, env var scopes, verified backups |
