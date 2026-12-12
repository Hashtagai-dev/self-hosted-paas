# Anti-patterns

| Don't | Why it breaks | Do instead |
|---|---|---|
| `docker stop old && docker run new` | Downtime and no way back if the new one fails | Start next to it, health-check, switch, drain (`deploy.ts`) |
| Rebuilding to roll back | Slow; the old commit may not build anymore | Keep the last N images; rollback = redeploy an old image |
| Tagging images `latest` | You can't tell what runs | `app:<sha>-<buildId>` |
| Printing env vars in build logs | Secrets leak to anyone with log access | Mask known secret values in all log streams; BuildKit secrets for build-time |
| Running arbitrary shell from the dashboard as root | One XSS = root on every server | Typed operations; the web terminal only for admins, audited, with re-auth |
| Backups that are never restored | They fail when needed | Verify (size, checksum), restore drills, alert on failures |
| Unlimited containers | One app eats the server | CPU/memory limits per app; disk alerts |
| One giant `ApplicationPage` | Unreadable | `AppLayout` with tabs → `AppOverview`, `DeploymentList` → `DeploymentRow`, `DeploymentDetail` (`StepTimeline`, `LogViewer`), `EnvVarEditor`, `DomainList`, `AppSettings` |
| A spinner while logs load | Slow-feeling | The log viewer opens immediately and streams lines; the skeleton only for the metadata |
