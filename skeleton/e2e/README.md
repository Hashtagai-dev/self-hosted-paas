# e2e/

Playwright against a seeded stack.

**Journeys:**
- add a server (IP + SSH key) → "Ready" after install;
- new app from GitHub repo → detected "Next.js" → deploy → open https://app.example.com;
- push a commit → new deployment → logs stream → switch with zero downtime;
- break the health endpoint → deploy fails → site still up → fix → redeploy;
- add PostgreSQL → daily backup to S3 → restore yesterday's backup into a copy.
