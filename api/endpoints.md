# Endpoints

All routes under `/api/v1` with a session or an API token (`Authorization: Bearer`, scopes
`read`, `deploy`, `admin`).

| Area | Method & path | Notes |
|---|---|---|
| Servers | `GET/POST /servers` · `POST /servers/:id/validate` · `POST /servers/:id/install` · `GET /servers/:id/metrics?range=` · `DELETE /servers/:id` | `POST` returns the public key to add to `authorized_keys` |
| Projects | `GET/POST /projects` · `POST /projects/:id/environments` | |
| Apps | `GET/POST /applications` · `GET/PATCH/DELETE /applications/:id` · `POST /applications/:id/detect` (→ the build plan with reasons) | |
| Deploy | `POST /applications/:id/deploy` (`{ commitSha?, force? }`) · `POST /applications/:id/rollback` (`{ deploymentId }`) · `POST /deployments/:id/cancel` · `GET /applications/:id/deployments` · `GET /deployments/:id` | `409 DEPLOYMENT_IN_PROGRESS` |
| Logs | `GET /builds/:id/logs` (SSE, from `seq`) · `GET /applications/:id/logs?since=&tail=` (SSE runtime logs) | Masked |
| Env | `GET /applications/:id/env` (secrets masked) · `PUT /applications/:id/env` · `POST /env/:id/reveal` (re-auth, audited) | Changes apply on the next deploy (banner "Redeploy to apply") |
| Domains | `POST /applications/:id/domains` (`{ hostname }`) → DNS check instructions · `POST /domains/:id/verify` · `DELETE` | `409` if the hostname is used |
| Services | `GET /templates` · `POST /services` (`{ template, environmentId, serverId, variables }`) · `POST /services/:id/start\|stop\|restart` | |
| Backups | `GET/POST /services/:id/backup-schedules` · `POST /services/:id/backups` (run now) · `POST /backups/:id/restore` (`{ targetServiceId }`) | |
| Git | `POST /webhooks/github` (signature) · `GET /git/repos` | Push → deploy; PR → preview environment |
