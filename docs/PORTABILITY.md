# Data Portability and Database Migration Guide

ReelVani follows the portability rules in `AGENTS.md` (`p1` to `p9`): UTF8, UTC `TIMESTAMPTZ`, UUIDv7 generated in application code, `VARCHAR` + `CHECK` (zero Postgres `ENUM` types), no media blobs in the database, and S3-compatible object storage with relative keys only.

---

## 1. Per-Business Export and Import

- **Export a business**: `POST /v1/businesses/{id}/export` (or `/businesses/{id}/export`) queues worker task `business.export` (`QUEUE_MEDIA`). It streams originals and exports from storage plus JSON files (`business.json`, `business_members.json`, `brand_memory.json`, `projects.json`, `project_assets.json`, `assets.json`, `usage.json`, `render_jobs.json`, `render_outputs.json`, `policy_checks.json`, `manifest.json`, `README.txt`) into `{business_id}/exports/{export_id}.zip` and returns a 7-day signed download URL (`GET /share/{token}` -> fresh `<= 15 min` signed URL).
- **Export personal data (DPDP)**: `GET /v1/me/export` (or `/me/export`) returns user profile, sessions metadata, and push token count as a JSON download (no secrets, tokens, or passwords).
- **Import a business**:
  ```bash
  python3 scripts/import_business.py \
    --zip path/to/export.zip \
    --target-db-url "postgresql://reelvani_owner:<pw>@127.0.0.1:5432/reelvani" \
    --target-storage-dir /path/to/media-storage \
    --dry-run
  ```
  Remove `--dry-run` to restore. Supports `--target-s3-bucket` + `--target-s3-endpoint-url` and `--owner-user-id` override for staging copies.

---

## 2. Moving to Another Managed PostgreSQL (RDS, Cloud SQL, Neon, Supabase-style)

Moving between PostgreSQL 16+ providers requires **zero application code changes**.

1. **Provision target database**: PostgreSQL 16+, UTF8 encoding, TLS enabled (`DB_SSL_REQUIRED=true`).
2. **Create canonical roles** on target: `reelvani_owner`, `reelvani_app`, `reelvani_worker`, `reelvani_outbox`, `reelvani_admin_ro`, and `reelvani_support_ro` (all `NOSUPERUSER`, `NOBYPASSRLS` for runtime roles). *(Note: on Neon/Supabase/RDS where superuser is restricted, assign the provider's admin role to `reelvani_owner` for Alembic migrations only.)*
3. **Take a verified dump**:
   ```bash
   bash scripts/db_backup.sh --plain --tier daily
   ```
4. **Restore into empty target database and verify**:
   ```bash
   bash scripts/db_restore.sh \
     --file /var/backups/reelvani/daily/reelvani-<ts>.dump \
     --target-url "postgresql://reelvani_owner:<pw>@<new-host>:5432/reelvani?sslmode=require" \
     --counts /var/backups/reelvani/daily/reelvani-<ts>.counts.json
   ```
5. **Re-apply RLS grants** if target roles differed, and verify `alembic current` matches head.
6. **Update env vars only** (`DATABASE_URL`, `WORKER_DATABASE_URL`, `OUTBOX_DATABASE_URL`, `MIGRATION_DATABASE_URL`, `DB_SSL_REQUIRED=true`).
7. **PgBouncer note**: Neon/Supabase transaction poolers work directly with `set_config('app.business_id', ..., true)`. Disable prepared statement caching in `asyncpg` (`statement_cache_size=0`) if your pooler requires it.

---

## 3. Moving to MySQL 8.4 or MariaDB (What Exactly Must Change)

Because business logic lives in Python (no stored procedures, triggers, or Postgres-only functions in app code), moving engines is bounded to the migration/DDL layer and tenant scope module:

| PostgreSQL 16+ Feature | Change Required for MySQL 8.4 / MariaDB |
|---|---|
| **`UUID` primary/foreign keys** | Change `UUID` column type to `CHAR(36)` (ASCII binary) or `BINARY(16)` with app-side UUIDv7 serialization. |
| **`TIMESTAMPTZ` (UTC)** | Change to `DATETIME(6)` and enforce `time_zone = '+00:00'` on every connection plus UTC conversion in Python. |
| **`JSONB`** | Change to `JSON` (MySQL 8.4) or `LONGTEXT CHECK (JSON_VALID(col))` (MariaDB). Replace any GIN index with virtual generated columns + B-tree indexes. |
| **Row-Level Security (`RLS`)** | MySQL/MariaDB have **no native RLS**. Remove `ENABLE`/`FORCE ROW LEVEL SECURITY` and `CREATE POLICY` statements from migrations, and rely strictly on app-level `business_id` scoping (`TenantRepo` + mandatory isolation tests). |
| **`CHECK` constraints** | MySQL 8.0.16+ and MariaDB 10.2.1+ enforce `CHECK (...)`. Audit any Postgres casts (`::text`, `::uuid`) and remove them. |
| **Functional unique index (`lower(email)`)** | Replace `CREATE UNIQUE INDEX ... ON users (lower(email))` with a case-insensitive collation (`utf8mb4_0900_ai_ci`) or a stored generated column `email_lower`. |
| **Partial unique indexes (`WHERE ...`)** | MySQL/MariaDB do not support partial indexes. Use a nullable generated column (returning `NULL` when inactive) or enforce uniqueness in application code inside a transaction. |
| **Driver & SQLAlchemy URL** | Switch `asyncpg` / `psycopg` to `aiomysql` / `pymysql` in `requirements.txt` and `DATABASE_URL` / `MIGRATION_DATABASE_URL`. |
| **Queue `SKIP LOCKED`** | MySQL 8.0.1+ supports `FOR UPDATE SKIP LOCKED`; verify syntax on older MariaDB releases (`10.6+`). |

---

## 4. Storage Migration (Garage -> Cloudflare R2 / AWS S3 / Backblaze B2)

1. Run dry-run first:
   ```bash
   SRC_S3_ENDPOINT_URL=http://127.0.0.1:3900 SRC_AWS_ACCESS_KEY_ID=... SRC_AWS_SECRET_ACCESS_KEY=... \
   DST_S3_ENDPOINT_URL=https://<account>.r2.cloudflarestorage.com DST_AWS_ACCESS_KEY_ID=... DST_AWS_SECRET_ACCESS_KEY=... \
   python3 scripts/migrate_storage.py --src-bucket reelvani-prod --dst-bucket reelvani-r2 --dry-run
   ```
2. Run real copy (verifies SHA-256 of every object after upload): remove `--dry-run`.
3. Update `S3_ENDPOINT_URL`, `S3_BUCKET`, `S3_REGION`, `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `MEDIA_BASE_URL` in `/etc/reelvani/production.env` (`chmod 600`).
4. Restart API and workers, run `python3 scripts/verify_media.py`.

---

## 5. Migration Verification Checklist
- [ ] Pre-migration `pg_dump` + `.counts.json` manifest created and checksummed
- [ ] `scripts/db_restore.sh` passes on an empty scratch database (`mismatches=0`, `fk_violations=0`)
- [ ] `alembic current` matches expected head revision
- [ ] `apps/api` tenant isolation test suite passes (`0 skipped`) on target PostgreSQL
- [ ] `scripts/migrate_storage.py` reports `failed: []` and matching `verified` count
- [ ] `scripts/smoke_full_flow.py` passes against the migrated environment before switching DNS
- [ ] Old database kept read-only for 7 days as rollback safety net
