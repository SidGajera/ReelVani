# Operations Runbook (One Hostinger KVM VPS, Ubuntu LTS, No Docker)

Use this runbook for routine operations and incidents on the production VPS. Never paste or print contents of `/etc/reelvani/production.env` or `/etc/reelvani/staging.env`.

---

## 1. Initial Post-Bootstrap Setup (one time)
After running `sudo DEPLOY_SSH_PUBKEY="..." bash scripts/server_bootstrap.sh`:
1. Populate `/etc/pgbouncer/userlist.txt` with SCRAM verifiers from PostgreSQL (never plaintext):
   ```bash
   sudo su - postgres -c "psql -Atq -c \"SELECT '\\\"' || rolname || '\\\" \\\"' || rolpassword || '\\\"' FROM pg_shadow WHERE rolname IN ('reelvani_app','reelvani_worker','reelvani_outbox','reelvani_admin_ro');\"" \
     | sudo tee /etc/pgbouncer/userlist.txt >/dev/null
   sudo chown postgres:postgres /etc/pgbouncer/userlist.txt
   sudo chmod 600 /etc/pgbouncer/userlist.txt
   sudo systemctl restart pgbouncer
   ```
2. Initialize Garage storage (single node):
   ```bash
   sudo cp /opt/reelvani/current/infra/storage/garage.toml.example /etc/garage/garage.toml
   # Fill rpc_secret and admin_token with `openssl rand -hex 32`
   sudo cp /opt/reelvani/current/infra/systemd/reelvani-storage.service /etc/systemd/system/
   sudo systemctl daemon-reload && sudo systemctl enable --now reelvani-storage
   NODE_ID=$(garage -c /etc/garage/garage.toml status | awk 'NR==2 {print $1}')
   garage -c /etc/garage/garage.toml layout assign -z dc1 -c 50G "$NODE_ID"
   garage -c /etc/garage/garage.toml layout apply --version 1
   garage -c /etc/garage/garage.toml bucket create reelvani-prod
   garage -c /etc/garage/garage.toml bucket create reelvani-staging
   garage -c /etc/garage/garage.toml key create reelvani-prod-key
   garage -c /etc/garage/garage.toml bucket allow --read --write --owner reelvani-prod --key reelvani-prod-key
   ```
   Copy the generated key id and secret directly into `/etc/reelvani/production.env` (`chmod 600`).
3. Install `systemd` units, timers, and `nginx` config:
   ```bash
   sudo cp /opt/reelvani/current/infra/systemd/reelvani-*.service /opt/reelvani/current/infra/systemd/reelvani-*.timer /etc/systemd/system/
   sudo systemctl daemon-reload
   sudo systemctl enable --now reelvani-api reelvani-web reelvani-outbox reelvani-worker-media reelvani-worker-asr reelvani-worker-render reelvani-backup.timer reelvani-alerts.timer
   # Optional separate admin app:
   sudo systemctl enable --now reelvani-admin
   sudo cp /opt/reelvani/current/infra/nginx/reelvani.conf /etc/nginx/sites-available/reelvani.conf
   sudo ln -sfn /etc/nginx/sites-available/reelvani.conf /etc/nginx/sites-enabled/reelvani.conf
   sudo rm -f /etc/nginx/sites-enabled/default
   sudo nginx -t && sudo systemctl reload nginx
   ```
4. Issue Let's Encrypt TLS certs (auto-renew enabled via `certbot.timer`):
   ```bash
   sudo certbot --nginx -d app.example.com -d api.example.com -d admin.example.com -d media.example.com
   sudo certbot renew --dry-run
   ```

---

## 2. Deploy
Deploy **staging first**, run `scripts/smoke_full_flow.py`, then deploy **production**:
```bash
sudo REPO_URL=https://github.com/SidGajera/ReelVani.git bash /opt/reelvani/current/scripts/deploy.sh --env staging --ref main
SMOKE_BASE_URL=https://api-staging.example.com python3 /opt/reelvani/staging/current/scripts/smoke_full_flow.py --stop-after 7
sudo bash /opt/reelvani/current/scripts/deploy.sh --env production --ref main
```
`scripts/deploy.sh` takes a pre-migration `pg_dump` into `/var/backups/reelvani/pre-migrate/`, runs `alembic upgrade head` as `reelvani_owner`, switches `/opt/reelvani/current`, restarts services one by one, checks `/health` and `/ready`, and keeps the last 3 releases.

---

## 3. Rollback
`deploy.sh` auto-rolls back the code symlink if `/ready` fails. For a manual rollback:
```bash
ls -1dt /opt/reelvani/releases/*/
sudo ln -sfn /opt/reelvani/releases/<PREVIOUS_TIMESTAMP> /opt/reelvani/current
sudo systemctl restart reelvani-api reelvani-outbox reelvani-worker-media reelvani-worker-asr reelvani-worker-render reelvani-web
curl -fsS http://127.0.0.1:8000/ready
```
If the release also ran a destructive or incompatible migration, restore the matching pre-migration dump from `/var/backups/reelvani/pre-migrate/production-<TIMESTAMP>.dump` (always verify on a scratch DB first).

---

## 4. Restore a Backup on a Second Machine
Test this at least once before launch and once per quarter:
1. Provision a clean Ubuntu LTS VM and run `scripts/server_bootstrap.sh`.
2. Copy the latest encrypted dump (`reelvani-*.dump.gpg`) from offsite backup storage.
3. Decrypt and restore into a fresh `reelvani` database as `reelvani_owner`:
   ```bash
   gpg --decrypt reelvani-YYYYMMDDTHHMMSSZ.dump.gpg > /tmp/restore.dump
   sudo su - postgres -c "dropdb --if-exists reelvani && createdb -O reelvani_owner -E UTF8 reelvani"
   pg_restore --no-owner --no-acl --role=reelvani_owner --dbname="postgresql://reelvani_owner:<pw>@127.0.0.1:5432/reelvani" /tmp/restore.dump
   rm -f /tmp/restore.dump
   ```
4. Sync media objects from offsite backup (`scripts/backup-media.sh` or `rclone` copy) into Garage/R2.
5. Run `python3 scripts/verify_media.py` and verify row counts + RLS isolation + `/ready` returns `200`.

---

## 5. Resize the VPS (and Recalculate PostgreSQL RAM Tuning)
1. Stop workers cleanly (see **Drain Workers** below) and take a fresh `pg_dump`.
2. Resize the KVM plan in Hostinger hPanel (usually requires a brief reboot).
3. Verify new RAM and CPU: `free -m && nproc`.
4. Recalculate `/etc/postgresql/16/main/conf.d/99-reelvani.conf` using the documented formula:
   - `shared_buffers = min(8192MB, RAM_MB * 0.25)`
   - `effective_cache_size = RAM_MB * 0.75`
   - `maintenance_work_mem = min(1024MB, max(64MB, RAM_MB * 0.05))`
   - `work_mem = clamp(floor(shared_buffers_MB / (max_connections * 2)), 4MB, 64MB)`
   - `wal_buffers = 16MB` (if `shared_buffers >= 512MB`, else `4MB`)
5. Restart PostgreSQL (`sudo systemctl restart postgresql`), then tune `CPUQuota` / `MemoryMax` / `RENDER_WORKER_MAX_JOBS` in `reelvani-worker-render.service` and `/etc/reelvani/production.env`.

---

## 6. Drain Workers Safely
Before maintenance, reboots, or resizes:
1. Stop the outbox dispatcher first so no new jobs enter Redis:
   ```bash
   sudo systemctl stop reelvani-outbox
   ```
2. Let in-flight jobs finish (watch `curl -s http://127.0.0.1:8000/metrics/autoscale` and `journalctl -u reelvani-worker-render -f`).
3. Send graceful `SIGTERM` to workers (`TimeoutStopSec=180` lets active renders finish or requeue):
   ```bash
   sudo systemctl stop reelvani-worker-media reelvani-worker-asr reelvani-worker-render
   ```
4. After maintenance, start workers first, then `reelvani-outbox`:
   ```bash
   sudo systemctl start reelvani-worker-media reelvani-worker-asr reelvani-worker-render reelvani-outbox
   ```

---

## 7. Handle a Stuck Queue or Non-Empty DLQ
1. Check queue depths and autoscale signal:
   ```bash
   curl -fsS http://127.0.0.1:8000/metrics/autoscale | jq
   ```
2. Inspect dead-letter queues via the worker CLI:
   ```bash
   cd /opt/reelvani/current/apps/worker
   sudo env $(grep -v '^#' /etc/reelvani/production.env | xargs) /opt/reelvani/venv/bin/python -m worker.cli dlq-list
   ```
3. Check logs for the failing job/error code:
   ```bash
   sudo journalctl -u reelvani-worker-render -u reelvani-worker-media -u reelvani-worker-asr -n 200 --no-pager
   ```
4. After fixing the root cause (e.g. disk space, bad config, external API outage), requeue safely:
   ```bash
   sudo env $(grep -v '^#' /etc/reelvani/production.env | xargs) /opt/reelvani/venv/bin/python -m worker.cli dlq-requeue --queue render
   ```
5. Verify DLQ returns to `0` by running `sudo /opt/reelvani/current/scripts/check_vps_alerts.sh`.

---

## 8. Full-Disk Emergency Steps (Alert at 70%, Uploads Blocked at 85%)
1. Check top space consumers immediately:
   ```bash
   df -h
   sudo du -sh /var/lib/reelvani/* /var/backups/reelvani/* /var/log/* /opt/reelvani/releases/* 2>/dev/null | sort -hr
   ```
2. Free safe temporary files first (never delete Garage `data/` or latest DB backup):
   ```bash
   sudo find /var/lib/reelvani/scratch -mindepth 1 -mmin +60 -delete
   sudo journalctl --vacuum-size=200M
   sudo apt-get clean
   # Prune extra releases beyond last 2 if desperate
   ls -1dt /opt/reelvani/releases/*/ | tail -n +3 | xargs -r sudo rm -rf
   ```
3. Move older encrypted backups in `/var/backups/reelvani/daily/` ONLY after confirming they exist in offsite storage.
4. Check PostgreSQL bloat/wal size (`/var/lib/postgresql/16/main`) and Garage orphaned objects (`python3 scripts/verify_media.py`).

---

## 9. Disaster Recovery Targets (RPO and RTO)

| Phase | RPO (max data loss) | RTO (max recovery time) | Mechanism |
|---|---|---|---|
| **Pilot (single VPS)** | **24 hours** | **4 hours** | Nightly encrypted `pg_dump` + offsite R2/B2 media sync (`docs/BACKUP_LOG.md`) |
| **Paid launch / public** | **15 minutes** | **4 hours** | Enable continuous WAL archiving (`scripts/wal_archive.sh`) before paid billing |

Stopwatch restore drill protocol (record results in `docs/BACKUP_LOG.md`):
1. Start timer when `db_restore.sh` begins against an empty PostgreSQL 16+ database.
2. Record elapsed minutes for: download/decrypt, `pg_restore`, `verify_db_restore.py` row-count + FK checks, media sync spot-check, and `/ready` returning `200`.
3. Target: total elapsed time strictly under **4 hours** (RTO). If exceeded, split media/DB steps and document the bottleneck in `docs/BACKUP_LOG.md`.
5. Confirm disk is back below `70%` (`df -h /`).

---

## 9. Rotate Secrets (Including AI Provider Keys)
Always update `/etc/reelvani/production.env` (`root:root`, `chmod 600`) directly via `sudo nano` or `sudo vi`. Never paste secrets in chat, git, or shell history.

| Secret | Rotation steps |
|---|---|
| `OPENAI_API_KEY`, `GEMINI_API_KEY`, `ANTHROPIC_API_KEY` | Generate new key in provider console -> update `/etc/reelvani/production.env` -> `sudo systemctl restart reelvani-api reelvani-worker-asr reelvani-worker-media` -> click "Test connection" in Admin AI Control -> revoke old key in provider console. |
| `JWT_SECRET` / `CSRF_SECRET` | Generate `openssl rand -hex 32` -> update env file -> restart `reelvani-api`. *(Note: invalidates existing access tokens; users refresh or sign in again.)* |
| DB role passwords (`reelvani_app`, `reelvani_worker`, `reelvani_outbox`, `reelvani_owner`) | `ALTER ROLE <role> PASSWORD '<new>';` -> regenerate `/etc/pgbouncer/userlist.txt` -> `systemctl reload pgbouncer` -> update env file -> restart affected units one by one. |
| Redis password | Update `requirepass` in `/etc/redis/reelvani.conf` + `REDIS_URL` in env file -> restart `redis-server`, then `reelvani-api`, `reelvani-outbox`, and all workers. |
| S3 / Garage keys | `garage key create <new>` -> grant bucket access -> update `AWS_ACCESS_KEY_ID` & `AWS_SECRET_ACCESS_KEY` -> restart API & workers -> verify upload/download -> revoke old key. |
| `reelvani_support_ro` | `ALTER ROLE reelvani_support_ro PASSWORD '<new>';` immediately after any support incident session. |
