# 001: Builds

**Status:** accepted

- **Build sources, by priority:**
  1. `Dockerfile` (path configurable);
  2. `docker-compose.yml` (a compose app: each service built/run, Traefik labels added to the
     chosen service);
  3. **auto-detect** (`examples/detect-build.ts`) → generate a Dockerfile from the plan
     (install → build → start; static sites served by a tiny Caddy/nginx image);
  4. a prebuilt image from a registry (no build).
- **Where builds run:**
  - on the target server by default (`docker build` over SSH/agent);
  - a separate build server for small production servers;
  - images pushed to a registry when deploying to several servers.
- **Caching:** BuildKit cache per app (`--cache-to type=local`), lockfile-based install
  layers.
- **Tags:** `<app>:<commitSha>-<buildId>`; keep the last 10 images per app (cleanup job).
- **Build-time secrets:** BuildKit `--secret id=…` for private registries/npm tokens; never
  `ARG`.
- **Limits:** a build timeout (default 30 min), one build per server at a time (or N by the
  CPU count), cancellation kills the build.
- **Logs:** streamed line by line to the database (chunks) and SSE; masked.
