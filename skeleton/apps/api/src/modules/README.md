# modules/

`servers`, `projects`, `environments`, `applications`, `builds`, `deployments`, `domains`,
`env-vars`, `services`, `backups`, `git-providers`, `audit`, `notifications` (+ `auth`,
`teams`). Modules with hard parts are described in the Blueprint's
`backend/modules/<name>/README.md`.

**Rule:** only the worker talks to servers, through the typed SSH/agent operations.
