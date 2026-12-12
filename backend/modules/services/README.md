# services module

**Owns:** `services` and the templates.

- **Templates** (`templates/<name>/`): a `compose.yml` with `${VARIABLES}`, a `template.json` (name, icon, variables with generators such as `password(32)`, the ports, the volumes, the backup method, the health check).
- **Create:** render the compose → `docker compose -p <service-id> up -d` on the server; the volumes named per service; the passwords generated and stored as secrets.
- **Databases** are not exposed publicly by default; a toggle publishes a port with a warning.
