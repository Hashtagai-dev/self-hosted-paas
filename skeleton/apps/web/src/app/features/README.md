# features/

| Folder | Routes | Owns |
|---|---|---|
| `servers/` | `/servers` | Servers and their health |
| `projects/` | `/projects` | Projects with environments |
| `app/` | `/apps/:id/*` | One app: deployments, logs, env, domains |
| `services/` | `/services/:id` | Databases and one-click services |
| `backups/` | `/backups` | Backup schedules and restores |
| `settings/` | `/settings/*` | Team, Git providers, S3, notifications, API tokens |

Each feature has:
- `<feature>.routes.ts`;
- `pages/` (routed screens: data + four states);
- `components/` (presentational);
- `<feature>.service.ts`.

A feature never imports another feature.
