# <Product name>

<One sentence: whose servers this platform manages and what they deploy.>

## Run locally

```bash
pnpm install
docker compose -f infra/docker-compose.yml up -d
pnpm db:migrate && pnpm db:seed
pnpm dev
```

## Map

| Folder | What it is |
|---|---|
| `apps/web` | Dashboard |
| `apps/api` | REST API |
| `apps/worker` | Builds, deploys, backups, checks |
| `apps/agent` | Optional server agent |
| `templates/` | One-click services |
| `specs/` | What we build and why |

Each folder has its own README. Read it before changing that folder.

## Rules

- Failed deploys never take the site down.
- Immutable image per deploy; rollback = switch tag.
- Secrets encrypted, masked, runtime-only.
- Narrow, logged channel to servers.
- One deploy at a time per app.
- Pages compose components. Every screen has loading, empty, error and content states.
