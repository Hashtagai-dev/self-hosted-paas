# 002: Zero-downtime deploys and rollback

**Status:** accepted

The steps are in `examples/deploy.ts` (`advance`):
1. `queued` — one active deployment per app/environment (`data/schema.sql` partial unique
   index); a new push cancels a queued one or waits for a running one (setting).
2. `cloning` → `building` (skipped for image-based apps).
3. `starting`:
   - `docker run` the new container with the same Traefik labels (`traefikLabels`) **plus a
     different container name**;
   - Traefik load-balances only to healthy containers.
4. `health_checking`:
   - HTTP `GET <healthPath>` inside the network every 2 s, up to 30 times (or the Docker
     `HEALTHCHECK`);
   - apps without a health endpoint: a TCP check on the port + "stayed up for 10 s".
5. `switching`: mark the new deployment as serving; the old container gets
   `traefik.enable=false` (removed from the load balancer).
6. `draining`: wait for the grace period (default 10 s) for in-flight requests; stop the old.
7. `done`.

**Failure before `switching`:** stop and remove the new container; the old one never stopped
serving.

**Rollback:** a new deployment of an earlier build's image with the current env (or the env
snapshot of that deployment — setting). No rebuild.

**Stateful apps / migrations:** a "pre-deploy command" runs in a one-off container of the new
image before `starting` (e.g. `npm run migrate`); migrations must be backwards-compatible
because the old version serves during the switch.
