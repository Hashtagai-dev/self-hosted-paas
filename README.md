# Blueprint: self-hosted-paas

A dashboard that turns your own servers into a Heroku/Vercel-like platform:
- **servers:** add a VPS by SSH key; the platform installs Docker and a reverse proxy
  (Traefik) and checks its health;
- **apps from Git** (GitHub/GitLab/Gitea or a public URL): push → **build** (Dockerfile,
  docker-compose, or **auto-detected** like Nixpacks) → **deploy**;
- **zero-downtime deploys** with health checks, **instant rollback** to any previous build;
- **domains** with **automatic HTTPS** (Let's Encrypt), redirects, wildcard previews;
- **one-click services:** PostgreSQL, MySQL, Redis, MongoDB, MinIO… with **scheduled
  backups** to S3;
- **environment variables and secrets** per environment (production, staging, preview);
- **logs** (build and runtime, live), **metrics** (CPU, memory, disk), **alerts**;
- **preview deployments** per pull request; **teams** and permissions; an **API** and
  webhooks.

> **You are the agent.** Read `start/how-to-work.md` once. It says how to read this Blueprint
> without wasting tokens, what you may decide alone and how to verify.

## Start here

| The request is… | Read, in this order |
|---|---|
| **A new PaaS** | `start/questionnaire.md` (ask) → `start/spec-driven.md` → `start/stack.md` → `architecture/` → `skeleton/README.md` → `data/` → `api/` → `backend/` → `frontend/` |
| Builds without a Dockerfile | `architecture/decisions/001-builds.md` → `backend/modules/builds/examples/detect-build.ts` |
| Zero-downtime deploys, rollback | `architecture/decisions/002-deploys.md` → `backend/modules/deployments/examples/deploy.ts` |
| Servers over SSH, the agent | `architecture/decisions/003-servers.md` |
| Domains and HTTPS | `backend/modules/deployments/examples/deploy.ts` (`traefikLabels`) |
| Databases and backups | `backend/modules/services/README.md` |

Always read `architecture/overview.md` and `architecture/anti-patterns.md` first.

## Map

```
self-hosted-paas/
├── start/          how to work · questionnaire · stack choices · spec-driven process
├── architecture/   overview · anti-patterns · security · references · decisions/
├── data/           data model + PostgreSQL schema
├── api/            endpoints · real-time
├── backend/        module structure · one README per module · examples of the hard parts
├── frontend/       screens with their components and states · design
├── infra/          processes, environments, deploy
├── skeleton/       the folder tree of the project you will create, with a README per folder
├── guides/         shared engineering guides (UI states, queues, data fetching, components…)
├── skills/         tasks the agent can run (installed into .claude/skills)
└── workflows/      new project · launch checklist
```

## Non-negotiable rules

1. **A failed deploy never takes the site down:** the new version gets traffic only after passing health checks; otherwise the old one keeps serving.
2. **Every deploy is an immutable image tag** (commit SHA + build id), so rollback is switching tags, not rebuilding.
3. **Secrets are encrypted at rest, masked in the UI and logs, and injected only at runtime.**
4. **The platform talks to servers only through a narrow channel** (SSH with a dedicated key, or an outbound agent), with every command logged.
5. **Backups are tested:** each scheduled backup records its size and checksum; restores are one click and drilled.
6. **One deployment at a time per app and environment;** new pushes queue or cancel the older one.
7. **Every screen has loading, empty, error and content states** (`guides/ui-states.md`).
8. **Componentize every screen and write human-readable code** (`guides/components.md`):
   - a page composes;
   - repeated items and named UI concepts are components;
   - full names, small functions, no clever one-liners.
9. **If no stack is requested**, use the defaults in `start/stack.md`.
