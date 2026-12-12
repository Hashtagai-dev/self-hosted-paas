-- self-hosted-paas: PostgreSQL 16 reference schema (control plane).
CREATE EXTENSION IF NOT EXISTS citext;

CREATE OR REPLACE FUNCTION gen_uuid_v7() RETURNS uuid AS $$
  SELECT encode(set_bit(set_bit(overlay(uuid_send(gen_random_uuid()) PLACING
    substring(int8send(floor(extract(epoch FROM clock_timestamp()) * 1000)::bigint) FROM 3)
    FROM 1 FOR 6), 52, 1), 53, 1), 'hex')::uuid;
$$ LANGUAGE sql VOLATILE;

CREATE TABLE teams (id uuid PRIMARY KEY DEFAULT gen_uuid_v7(), name text NOT NULL);

CREATE TABLE servers (
  id                         uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  team_id                    uuid NOT NULL REFERENCES teams(id) ON DELETE CASCADE,
  name                       text NOT NULL,
  host                       text NOT NULL,
  port                       int NOT NULL DEFAULT 22 CHECK (port BETWEEN 1 AND 65535),
  ssh_user                   text NOT NULL DEFAULT 'root',
  ssh_private_key_encrypted  bytea,
  mode                       text NOT NULL DEFAULT 'ssh' CHECK (mode IN ('ssh','agent')),
  status                     text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','installing','ready','unreachable','error')),
  last_check_at              timestamptz,
  UNIQUE (team_id, name),
  CHECK (mode = 'agent' OR ssh_private_key_encrypted IS NOT NULL)
);

CREATE TABLE projects (
  id       uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  team_id  uuid NOT NULL REFERENCES teams(id) ON DELETE CASCADE,
  name     text NOT NULL
);

CREATE TABLE environments (
  id          uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  project_id  uuid NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  name        text NOT NULL,                         -- production, staging, pr-123
  is_preview  boolean NOT NULL DEFAULT false,
  UNIQUE (project_id, name)
);

CREATE TABLE applications (
  id              uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  environment_id  uuid NOT NULL REFERENCES environments(id) ON DELETE CASCADE,
  server_id       uuid NOT NULL REFERENCES servers(id) ON DELETE RESTRICT,
  name            text NOT NULL,
  slug            text NOT NULL CHECK (slug ~ '^[a-z0-9][a-z0-9-]{1,40}$'),   -- container and router names
  source          jsonb NOT NULL,                    -- { "type": "git", "repo": "…", "branch": "main" } | { "type": "image", "image": "…" }
  build_pack      text NOT NULL DEFAULT 'auto' CHECK (build_pack IN ('auto','dockerfile','compose','image','static')),
  port            int NOT NULL DEFAULT 3000 CHECK (port BETWEEN 1 AND 65535),
  health_path     text DEFAULT '/health' CHECK (health_path IS NULL OR health_path ~ '^/'),
  cpu_limit       numeric(4,2),
  memory_limit_mb int,
  auto_deploy     boolean NOT NULL DEFAULT true,
  UNIQUE (server_id, slug)
);

CREATE TABLE builds (
  id              uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  application_id  uuid NOT NULL REFERENCES applications(id) ON DELETE CASCADE,
  commit_sha      text,
  image_tag       text NOT NULL,
  status          text NOT NULL DEFAULT 'queued' CHECK (status IN ('queued','running','succeeded','failed','cancelled')),
  started_at      timestamptz,
  finished_at     timestamptz,
  UNIQUE (application_id, image_tag)
);

CREATE TABLE build_log_chunks (
  build_id  uuid NOT NULL REFERENCES builds(id) ON DELETE CASCADE,
  seq       int NOT NULL,
  text      text NOT NULL,                           -- already masked
  PRIMARY KEY (build_id, seq)
);

CREATE TABLE deployments (
  id              uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  application_id  uuid NOT NULL REFERENCES applications(id) ON DELETE CASCADE,
  build_id        uuid NOT NULL REFERENCES builds(id) ON DELETE RESTRICT,
  step            text NOT NULL DEFAULT 'queued' CHECK (step IN ('queued','cloning','building','starting','health_checking','switching','draining','done','failed','cancelled')),
  is_serving      boolean NOT NULL DEFAULT false,
  rollback_of     uuid REFERENCES deployments(id) ON DELETE SET NULL,
  error           text,
  triggered_by    text NOT NULL,                     -- "push:<sha>", "user:<id>", "rollback", "api"
  created_at      timestamptz NOT NULL DEFAULT now(),
  finished_at     timestamptz,
  CHECK (NOT is_serving OR step IN ('switching','draining','done'))
);
-- At most one deployment in progress per application…
CREATE UNIQUE INDEX deployments_one_active ON deployments (application_id)
  WHERE step NOT IN ('done','failed','cancelled');
-- …and exactly one serving at a time.
CREATE UNIQUE INDEX deployments_one_serving ON deployments (application_id) WHERE is_serving;

-- Switching traffic: the previous deployment stops serving, then the new one serves (two steps, so the
-- unique "one serving" index is never violated mid-statement). Locks the app's rows to serialize switches.
CREATE OR REPLACE FUNCTION switch_serving(p_deployment uuid) RETURNS void AS $$
DECLARE app uuid;
BEGIN
  SELECT application_id INTO app FROM deployments WHERE id = p_deployment;
  PERFORM 1 FROM deployments WHERE application_id = app FOR UPDATE;
  UPDATE deployments SET is_serving = false WHERE application_id = app AND is_serving AND id <> p_deployment;
  UPDATE deployments SET is_serving = true WHERE id = p_deployment;
END $$ LANGUAGE plpgsql;

CREATE TABLE domains (
  id              uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  application_id  uuid NOT NULL REFERENCES applications(id) ON DELETE CASCADE,
  hostname        citext NOT NULL UNIQUE CHECK (hostname ~ '^(\*\.)?([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,}$'),
  https           boolean NOT NULL DEFAULT true,
  redirect_to     citext
);

CREATE TABLE env_vars (
  id                  uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  environment_id      uuid REFERENCES environments(id) ON DELETE CASCADE,
  application_id      uuid REFERENCES applications(id) ON DELETE CASCADE,
  key                 text NOT NULL CHECK (key ~ '^[A-Z_][A-Z0-9_]*$'),
  value_encrypted     bytea NOT NULL,
  is_secret           boolean NOT NULL DEFAULT true,
  available_at_build  boolean NOT NULL DEFAULT false,
  CHECK ((environment_id IS NULL) <> (application_id IS NULL))   -- shared by the environment, or for one app
);
CREATE UNIQUE INDEX env_vars_env_key ON env_vars (environment_id, key) WHERE environment_id IS NOT NULL;
CREATE UNIQUE INDEX env_vars_app_key ON env_vars (application_id, key) WHERE application_id IS NOT NULL;

CREATE TABLE services (
  id              uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  environment_id  uuid NOT NULL REFERENCES environments(id) ON DELETE CASCADE,
  server_id       uuid NOT NULL REFERENCES servers(id) ON DELETE RESTRICT,
  template        text NOT NULL,                     -- postgresql-16, redis-7, n8n…
  name            text NOT NULL,
  compose         text NOT NULL,
  status          text NOT NULL DEFAULT 'stopped' CHECK (status IN ('stopped','starting','running','error'))
);

CREATE TABLE backup_schedules (
  id           uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  service_id   uuid NOT NULL REFERENCES services(id) ON DELETE CASCADE,
  cron         text NOT NULL,
  retention    int NOT NULL DEFAULT 7 CHECK (retention BETWEEN 1 AND 365),
  s3_target    jsonb NOT NULL                        -- bucket, prefix, endpoint; credentials referenced, encrypted elsewhere
);

CREATE TABLE backups (
  id           uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  schedule_id  uuid REFERENCES backup_schedules(id) ON DELETE SET NULL,
  service_id   uuid NOT NULL REFERENCES services(id) ON DELETE CASCADE,
  status       text NOT NULL CHECK (status IN ('running','succeeded','failed')),
  object_key   text,
  size_bytes   bigint,
  sha256       char(64),
  error        text,
  started_at   timestamptz NOT NULL DEFAULT now(),
  finished_at  timestamptz,
  CHECK (status <> 'succeeded' OR (object_key IS NOT NULL AND size_bytes > 0 AND sha256 IS NOT NULL))
);

CREATE TABLE audit_log (
  id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  team_id    uuid NOT NULL REFERENCES teams(id) ON DELETE CASCADE,
  actor      text NOT NULL,
  action     text NOT NULL,                          -- server.command, secret.reveal, deploy.start…
  target     text,
  details    jsonb NOT NULL DEFAULT '{}',
  at         timestamptz NOT NULL DEFAULT now()
);
