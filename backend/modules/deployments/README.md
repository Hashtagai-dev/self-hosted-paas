# deployments module

**Owns:** `deployments`. See `decisions/002-deploys.md`.

- **The job** drives `advance` (`examples/deploy.ts`); each step is an idempotent function that can be retried after a worker restart (it checks the real container state first).
- `switching` calls `switch_serving` (`data/schema.sql`) and updates the old container's labels.
- **Cleanup:** keep the last 10 images; never remove the serving or the previous image.
