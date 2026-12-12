# References

What was studied to write this Blueprint, and what was taken. No code was copied.

| Source | Taken |
|---|---|
| [coollabsio/coolify](https://github.com/coollabsio/coolify) | Servers over SSH with validation/installation, projects/environments, applications from Git (Dockerfile, compose, Nixpacks), Traefik labels with Let's Encrypt, one-click services catalogue, scheduled database backups to S3, preview deployments, rolling updates with health checks |
| [Dokploy](https://github.com/Dokploy/dokploy) | Docker Swarm multi-server, Traefik dynamic config, monitoring, compose apps |
| [Kamal](https://kamal-deploy.org) | Zero-downtime switch with a proxy, image tags per commit, rollback by redeploying an old image |
| [Nixpacks](https://nixpacks.com) / [Railpack](https://railpack.com) | Build detection from files |
| [Traefik](https://doc.traefik.io/traefik/) | Docker provider labels, ACME, middlewares |
