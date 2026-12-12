# Questionnaire: ask before building

**How to use it:**
- Ask in **one message**, in the person's language. The questions are written for people who
  have never programmed.
- Skip what the request already answers.
- ★ marks the default.
- Record the answers in `specs/000-foundation/spec.md`.

---

**1. Who will use it?**
- a) ★ Our own team, to deploy our apps on our servers
- b) Our customers, each with their own servers (a product)
- c) Our customers, on servers we provide (a hosting business)

→ c adds isolation between customers, billing and abuse handling — much more work.

**2. How many servers, roughly?**
- a) ★ One to five
- b) Many (we need clusters, Docker Swarm or Kubernetes)

**3. What will be deployed?** (several)
- a) ★ Web apps and APIs from Git
- b) ★ Databases (PostgreSQL, MySQL, Redis…)
- c) Ready-made tools (WordPress, n8n, Plausible, Uptime Kuma…)
- d) Static sites

**4. Where is the code?**
- a) ★ GitHub
- b) GitLab / Bitbucket / Gitea
- c) Docker images from a registry only

**5. Do you want a preview site for every pull request?**
- a) Yes
- b) ★ Not now

**6. Where should backups go?**
- a) ★ S3-compatible storage (AWS S3, Backblaze B2, Cloudflare R2, MinIO)
- b) Another server
- c) No backups (not recommended)
