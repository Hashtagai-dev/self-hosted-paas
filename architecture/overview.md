# Overview

```
 Git push ──► webhook (GitHub App) ──► queue build ──► server (SSH/agent): git clone → detect/build → image app:<sha>-<build>
                                                                                │
                           deployment.run: start new container (labels for Traefik, env, healthcheck)
                                           → health check → switch traffic → drain old → done
                                           (failure before switch → old keeps serving)
 dashboard ◄── SSE logs/steps ◄── worker          servers: Docker + Traefik (HTTPS) + apps + services (+ backups → S3)
```

## Concepts

| Concept | Meaning |
|---|---|
| **Server** | A machine reachable by SSH (or with the agent), with Docker + Traefik installed; status and resources |
| **Project / environment** | A group of apps and services; environments (production, staging, previews) with their own variables |
| **Application** | Source (Git repo + branch, or an image), build settings, port, health check, domains, resources |
| **Build** | Producing an image from a commit; logs; an immutable tag |
| **Deployment** | Running a build on a server with the current config; steps (`examples/deploy.ts`) |
| **Service** | A one-click template (database, tool) as a compose stack with persistent volumes |
| **Domain** | A hostname routed to an app (HTTPS via Let's Encrypt), with redirects |
| **Backup** | A scheduled dump of a service to S3 with retention |
