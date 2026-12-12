# Design

The tokens and general rules are in `guides/frontend.md`. This product's specifics:

- **An operations tool:**
  - clear state at a glance;
  - dark theme first-class;
  - monospace for logs, hosts, commits, env keys.
- **Status colours:** running green, building/deploying blue (animated pulse,
  `prefers-reduced-motion` → static), failed red, stopped grey, unreachable amber.
- **Dangerous actions** (delete server, delete app, restore in place, reveal secret): a
  confirmation typing the name; red buttons only there.
- **Deploy feedback:** the Deploy button opens the deployment detail at once with the step
  timeline; the steps tick as they complete.
- **Numbers:** resource bars with the values ("2.1 / 4 GB") and thresholds (amber > 80 %, red
  > 90 %).
