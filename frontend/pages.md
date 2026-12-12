# Screens

Every screen lists its components (`guides/components.md`) and its states.

| Route | Components | Loading | Empty | Error |
|---|---|---|---|---|
| `/servers` | `ServerTable` → `ServerRow` (name, host, `StatusDot` + text, CPU/memory/disk bars, apps count), `AddServerDialog` (host, port, user, the generated public key with copy, validate button with step results) | Skeleton rows | "Add your first server" with the SSH key instructions | Validation steps show which failed and how to fix |
| `/projects` · `/projects/:id` | `ProjectGrid`, `EnvironmentTabs`, `ResourceGrid` (apps and services cards with status) , `NewResourceMenu` (app from Git, from image, compose, one-click service) | Skeleton cards | "Create a project" | — |
| `/apps/:id` | `AppHeader` (name, status, the main domain link, Deploy / Rollback / Restart), tabs: `AppOverview` (current deployment, commit, uptime, resources), `DeploymentList` → `DeploymentRow` (commit, message, author, duration, status, rollback action), `DeploymentDetail` (`StepTimeline`, `LogViewer`), `RuntimeLogs` (`LogViewer` live), `EnvVarEditor` (key, value masked, secret toggle, build-time toggle, bulk paste `.env`), `DomainList` (hostname, DNS status, HTTPS status), `AppSettings` (source, build pack with the detected plan and reasons, port, health path, resources, danger zone) | Metadata skeleton; logs stream immediately | "No deployments yet — Deploy" | Failed step highlighted with the log lines around the error |
| `/services/:id` | `ServiceHeader`, `ConnectionInfo` (internal URL, credentials masked), `BackupPanel` (schedule, last backups with size/status, run now, restore), `ServiceLogs` | Skeleton | — | — |
| `/settings/*` | Team members, Git providers (GitHub App install), S3 destinations (test button), notification channels, API tokens, audit log | Skeleton | — | Inline |

**Rules:**
- **`LogViewer`:**
  - virtual scroll;
  - ANSI colours;
  - follow mode (auto-scroll until the user scrolls up);
  - search;
  - download;
  - timestamps toggle.
- **Status is always text + colour + icon** (Running, Building, Deploying, Failed,
  Stopped).
