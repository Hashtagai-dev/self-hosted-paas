---
name: add-service-template
description: Add a one-click service template to the self-hosted PaaS (e.g. Plausible, n8n, Uptime Kuma, MinIO, Meilisearch, WordPress) - compose with variables and generated secrets, volumes, health check, domain routing, backup method, upgrade notes, and an install test.
---

# Add a one-click service template

1. **Compose:** start from the project's official compose; pin the image versions (no
   `latest`); `${VARIABLES}` for the passwords, the domains, the sizes; named volumes; a
   restart policy; resource hints.
2. **`template.json`:** name, description, icon, category, docs URL; the variables with the
   types and generators (`password(32)`, `base64(32)`, `fqdn`); which service gets the
   Traefik labels and its port; the health check.
3. **Backups:** the method (database dump command, or a volume snapshot with the service
   stopped), the restore steps.
4. **Security:** nothing exposed except through Traefik; the default credentials replaced by
   the generated ones; the admin bootstrap documented.
5. **Test:** install on a fresh server → healthy within N minutes → the domain works over
   HTTPS → backup → restore into a new service → the data present.
6. **Upgrade notes:** the major-version migrations the user must know about.
