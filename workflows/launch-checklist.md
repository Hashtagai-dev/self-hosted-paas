# Launch checklist

- [ ] A deploy with a failing health check leaves the old version serving (tested end to end).
- [ ] Rollback to the previous deployment in < 10 s without a rebuild.
- [ ] Secrets never appear in build logs, API responses or the database in clear text (grep test).
- [ ] Backup → restore of PostgreSQL into a new service produces identical data (checksum).
- [ ] HTTPS certificates issued and renewed automatically; alert 14 days before expiry if renewal fails.
- [ ] Server reboot: apps and services come back automatically (restart policies) and the dashboard shows them healthy.
- [ ] Every screen has loading, empty, error and content states. Keyboard and contrast are
      checked.
- [ ] Backups with a tested restore. Error tracking, uptime checks and alerts on failed jobs.
- [ ] `guides/security.md` release checklist is done.
