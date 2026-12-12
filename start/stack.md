# Stack: what can be used, and when

## Default: NestJS control plane + Docker + Traefik on the servers

| Part | Choice | Notes |
|---|---|---|
| Dashboard | **Angular 20+** | Log viewer with virtual scroll and ANSI colours (`xterm.js` for the web terminal) |
| API + worker | **NestJS** + **BullMQ** (Redis) | Queues: builds (per-server concurrency), deploys, backups, checks |
| DB | **PostgreSQL 16** | |
| Server access | **SSH** (`ssh2`) with a dedicated key per server; or an outbound **agent** (Go) using the Docker API | `decisions/003` |
| Runtime | **Docker** (single server) / **Docker Swarm** (multi-server) | Kubernetes only if the team already runs it |
| Proxy | **Traefik v3** (Docker labels, ACME HTTP-01/DNS-01) | Or Caddy |
| Builds | **Docker BuildKit**; detection like **Nixpacks/Railpack** | `decisions/001` |
| Registry | Local registry per server, or GHCR/Docker Hub for multi-server | |
| Backups | `pg_dump`/`mysqldump`/`redis-cli --rdb` streamed to S3 (`restic` optional) | |

## Track B: Next.js

Next.js 15+ for the dashboard (Dokploy's choice). Same backend.

## Other approaches

| Approach | Notes |
|---|---|
| Kamal (37signals) | CLI-only, no dashboard; great for one app |
| CapRover | Swarm-based, older but simple |
| Kubernetes + Argo CD | For teams already on Kubernetes |

## Not recommended

| Option | Why |
|---|---|
| Building on the control-plane machine for all servers | Single bottleneck; build on the target or a build server |
| Storing secrets in plain env files in Git | Leaks |
| Root SSH password logins | Use keys; disable password auth on the servers |
