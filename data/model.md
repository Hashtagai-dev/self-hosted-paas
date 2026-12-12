# Data model

```
teams 1─* servers · teams 1─* projects 1─* environments 1─* applications 1─* builds 1─* deployments
environments 1─* services (one-click) 1─* backup_schedules 1─* backups
applications 1─* domains · env_vars (app or environment level) · audit_log
```

| Entity | Key fields | Rules |
|---|---|---|
| **servers** | `name`, `host`, `port`, `user`, `ssh_private_key_encrypted`, `mode` ssh/agent, `status`, `last_check_at`, resources | |
| **applications** | `environment_id`, `server_id`, `name`, `slug`, `source` (git repo/branch or image), `build_pack`, build settings, `port`, `health_path`, `resources` (cpu, memory), `auto_deploy` | Slug unique per server |
| **builds** | `application_id`, `commit_sha`, `image_tag`, `status`, `log` (chunks), `started_at`, `finished_at` | |
| **deployments** | `application_id`, `build_id`, `step`, `is_serving`, `error`, `triggered_by`, `env_snapshot_hash`, timestamps | One active (not finished) per app; one serving per app |
| **domains** | `application_id`, `hostname`, `https`, `redirect_to` | Hostname globally unique |
| **env_vars** | `environment_id` or `application_id`, `key`, `value_encrypted`, `is_secret`, `available_at_build` | Unique key per owner |
| **services / backups** | template, compose, volumes; schedule (cron), retention, S3 target; backup rows with `size`, `sha256`, `status` | |
