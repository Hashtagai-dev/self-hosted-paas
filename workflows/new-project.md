# Workflow: new project from this Blueprint

1. **Questionnaire** (`start/questionnaire.md`). Record the answers in
   `specs/000-foundation/spec.md`.
2. **Foundation:**
   - Pick the stack (`start/stack.md`).
   - Scaffold with the official generators.
   - Copy the skeleton READMEs (skill `folder-readmes`).
   - Set up lint, format, tests, CI and docker compose.
3. **Data:** migrations from `data/schema.sql`, plus a seed with realistic sample data.
4. **Slices, in order.** Each one is a spec, then tasks, then verification (`start/spec-driven.md`):
   1. Add a server by SSH; install Docker + Traefik; health.
   2. App from a public Git repo with a Dockerfile: build on the server, run, domain with HTTPS.
   3. Deployments list, logs (build + runtime), rollback.
   4. Zero-downtime with health checks; environment variables and secrets.
   5. Auto-detected builds (no Dockerfile).
   6. GitHub App: private repos, push-to-deploy, PR previews.
   7. One-click databases + S3 backups + restore.
   8. Metrics, alerts, teams, API tokens, docker-compose apps, multi-server / Swarm.
5. **Verify each slice:**
   - lint, test, build;
   - open every screen in its four states;
   - test permissions with a second user.
6. Then `launch-checklist.md`.
