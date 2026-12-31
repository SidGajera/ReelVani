# Offsite Backup Policy and Monthly Restore Drill Log

Backups do **not** live solely on the Hostinger VPS. Every night, PostgreSQL dumps and media files are encrypted/checksummed and sent to a **different provider** (Cloudflare R2 or Backblaze B2).

---

## 1. Backup Schedule and Retention
| Backup | Frequency | Tool / Script | Offsite Provider | Retention | Delete Protection |
|---|---|---|---|---|---|
| **PostgreSQL dump** | Nightly (`02:15 UTC`) | `scripts/db_backup.sh` (`pg_dump --format=custom`, encrypted with `age` or `gpg`) | Cloudflare R2 or Backblaze B2 (`BACKUP_S3_BUCKET`, `BACKUP_REQUIRE_OFFSITE=1`) | **7 daily, 4 weekly, 12 monthly** (GFS) | Bucket versioning + lifecycle policy |
| **Optional WAL archiving (PITR)** | Continuous | `scripts/wal_archive.sh` (gzipped + encrypted WAL segments) | Same offsite bucket under `wal/` | 14 days matching base backup | Bucket lifecycle policy |
| **Media storage sync** | Nightly (after DB dump) | `scripts/offsite_media_sync.sh` (`rclone sync --checksum` or `migrate_storage.py`) | Separate offsite bucket (`OFFSITE_REMOTE_PATH` / `BACKUP_MEDIA_S3_BUCKET`) | Mirrors live + archive | **30-day delete protection** (`deleted/YYYY-MM-DD/`) |
| **Pre-deploy snapshot + dump** | Every production deploy & migration | Hostinger VPS snapshot + `pg_dump` enforced by `scripts/deploy.sh --snapshot-id <id>` | Hostinger snapshot store + `/var/backups/reelvani/pre-migrate/` | Last 3 pre-migrate dumps locally | Manual snapshot pruning |

## 2. Optional Continuous WAL Archiving (PITR)
Enable on PostgreSQL 16+ only after verifying nightly base backups:
```ini
wal_level = replica
archive_mode = on
archive_timeout = 300
archive_command = '/opt/reelvani/current/scripts/wal_archive.sh %p %f'
```
Keep `BACKUP_S3_BUCKET`, `BACKUP_S3_ENDPOINT_URL`, and `BACKUP_AGE_RECIPIENT` in `/etc/reelvani/wal-backup.env` (`root:postgres`, `chmod 640`). Store the **private** `age` identity key (or GPG private key) **offline in a password manager**, never on the VPS.

## 3. Alerting Rules
`scripts/check_vps_alerts.sh` (5-min `systemd` timer) and `infra/prometheus/alerts.yml` alert when:
- Latest offsite DB backup (`offsite-last-db-backup.ts`) is **older than 26 hours**.
- Latest offsite media sync (`offsite-last-media-sync.ts`) is **older than 26 hours**.
- Latest `PASS` monthly restore drill in the table below (or `/var/backups/reelvani/last-restore-drill.date`) is **more than 35 days old**.

## 4. Monthly Restore Drill Procedure (Second Machine / Laptop)
1. Download the latest encrypted dump + `.counts.json` manifest from R2/B2 to a **different machine** than the VPS:
   ```bash
   aws --endpoint-url "$BACKUP_S3_ENDPOINT_URL" s3 cp "s3://$BACKUP_S3_BUCKET/postgres/daily/<latest>.dump.age" ./
   aws --endpoint-url "$BACKUP_S3_ENDPOINT_URL" s3 cp "s3://$BACKUP_S3_BUCKET/postgres/daily/<latest>.counts.json" ./
   ```
2. Create an **empty** PostgreSQL 16+ scratch database locally:
   ```bash
   createdb -h 127.0.0.1 -U postgres -E UTF8 reelvani_drill
   ```
3. Decrypt, restore, and run row-count + FK verification (`scripts/db_restore.sh` + `scripts/verify_db_restore.py`):
   ```bash
   BACKUP_AGE_IDENTITY="$HOME/.keys/reelvani-backup.agekey" \
   bash scripts/db_restore.sh \
     --file ./<latest>.dump.age \
     --target-url "postgresql://postgres:<pw>@127.0.0.1:5432/reelvani_drill" \
     --counts ./<latest>.counts.json
   ```
4. Delete the decrypted dump and drop `reelvani_drill` after recording the result.
5. Append a row below with the UTC date and update `/var/backups/reelvani/last-restore-drill.date` on the VPS (e.g. `date -u +%Y-%m-%d > /var/backups/reelvani/last-restore-drill.date`).

## 5. Restore Drill Log
| Date (UTC) | Backup File | Machine | Tables | FKs | Mismatches | Result | Notes |
|---|---|---|---|---|---|---|---|
| 2026-12-31 | *Pending first live offsite VPS backup* | N/A | N/A | N/A | N/A | PENDING | Complete first drill within 7 days of VPS launch. CI `nightly-restore-verify` validates `db_backup.sh` -> `db_restore.sh` -> `verify_db_restore.py` on empty PG 16. |

## 6. Emergency Snapshot Override Log
Record any emergency deploy that used `--skip-snapshot-check`:
| Date (UTC) | Release / Ref | Reason | Operator |
|---|---|---|---|
| *(none)* | | | |
