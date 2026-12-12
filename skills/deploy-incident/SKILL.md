---
name: deploy-incident
description: Investigate a failed or bad deployment on the self-hosted PaaS - read the step timeline and logs, classify (build, start, health check, runtime, proxy/TLS, resources), roll back safely, fix, and write a short incident note.
---

# Investigate a deployment problem

1. **Is the site up?** Check the serving deployment and the domain. If users are affected by
   the new version (it passed the health checks but misbehaves) → **roll back first** to the
   previous deployment; investigate after.
2. **Which step failed?** (`StepTimeline`)
   - **building:** the dependency install, an out-of-memory, missing build-time env vars
     (`available_at_build`), a private registry auth;
   - **starting:** a wrong start command or port, a missing runtime env var, the file
     permissions;
   - **health_checking:** the wrong `health_path`, the app listening on 127.0.0.1 instead of
     0.0.0.0, a slow boot (raise the attempts), a database migration not run;
   - **runtime after the switch:** the logs, the resources (CPU/memory limits), the
     dependencies (database, Redis) reachable on the internal network?
   - **proxy/TLS:** the DNS record, the ACME rate limits, the port 80 blocked (HTTP-01).
3. **Fix** and redeploy; confirm the health and the logs.
4. **Note:** what happened, the user impact, the timeline, the fix, and the prevention (e.g. add
   a health endpoint that checks the database).
