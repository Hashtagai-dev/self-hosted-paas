# skeleton/

The folder tree of the **project you will create**, with the README of each folder at the same
path (`skeleton/apps/api/README.md` → `apps/api/README.md`). `PROJECT_README.md` becomes the
root `README.md`. Skill: `folder-readmes`.

The default stack is shown. For other stacks, keep the same folders and rules
(`start/stack.md` maps them).

```
<project>/
├── README.md                    ← PROJECT_README.md
├── apps/
│   ├── web/                     Angular 20+
│   │   └── src/app/
│   │       ├── core/  layout/  shared/ui/   (shared/ui/log-viewer, status-dot)
│   │       └── features/        auth, servers, projects, app (overview, deployments, logs, env, domains, settings), services, backups, settings
│   ├── api/                     NestJS
│   ├── worker/                  builds, deployments, backups, health checks, metrics collection, cert checks
│   └── agent/                   (optional) small Go/Node agent on each server: Docker API, metrics, log streaming
├── packages/
│   ├── shared/
│   └── db/
├── templates/                   one-click service definitions (compose + variables)
├── e2e/
├── infra/                       installer script for the control plane
└── specs/
```
