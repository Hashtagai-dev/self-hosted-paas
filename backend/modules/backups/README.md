# backups module

**Owns:** `backup_schedules`, `backups`.

- **Run:**
  1. The dump command per template (`pg_dump -Fc`, `mysqldump --single-transaction`, `redis-cli --rdb`).
  2. Stream through `gzip` and `sha256sum` to S3 (multipart) without temporary files.
  3. Record the size + checksum.
- **Retention:** delete the backups beyond `retention`.
- **Restore:** download → verify the checksum → restore into the target service (a new one by default; in-place needs a confirmation).
- **Alerts:** a failed backup, or no successful backup in 2 × the interval.
