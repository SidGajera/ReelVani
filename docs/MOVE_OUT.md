# Move-Out Plan (Leaving the Single Hostinger VPS in Order)

Every ReelVani component is stateless or configured strictly through environment variables. Move **one piece at a time** only when its trigger is hit, in the order below (`a -> b -> c -> d`).

---

## Summary Triggers
| Order | Component | Concrete Trigger(s) | Destination |
|---|---|---|---|
| **(a)** | Media storage (`Garage`) | **Disk usage over 60%**, or egress bandwidth nearing VPS cap | **Cloudflare R2** |
| **(b)** | Render and ASR workers (`FFmpeg`, `Whisper`) | **Render queue wait over 5 minutes** at normal load, or **CPU over 70% for an hour** | **Second VPS** (CPU worker node) |
| **(c)** | PostgreSQL 16+ | **First paying customers needing uptime guarantees**, DB size > 20 GB, or RAM contention | **Managed PostgreSQL 16+** (RDS, Cloud SQL, Neon, Supabase-style) |
| **(d)** | API instances (`FastAPI`) | **CPU over 70% for an hour** after (a)-(c), or HA/zero-downtime deploy requirement | **Second API instance behind a load balancer** |

---

## (a) Media Storage -> Cloudflare R2
**Trigger**: Root disk `> 60%` sustained (new uploads stop at `85%`), or media egress slows down API responses.

**Steps**:
1. Create a private Cloudflare R2 bucket (`reelvani-prod`) with **30-day object lifecycle / delete protection** and no public listing.
2. Run a dry-run copy with SHA-256 verification:
   ```bash
   SRC_S3_ENDPOINT_URL=http://127.0.0.1:3900 \
   DST_S3_ENDPOINT_URL=https://<account>.r2.cloudflarestorage.com \
   python3 scripts/migrate_storage.py --src-bucket reelvani-prod --dst-bucket reelvani-prod --dry-run
   ```
3. Run the live copy (remove `--dry-run`) during low traffic; repeat one final delta pass right before cutover. Confirm `failed: []`.
4. Update `/etc/reelvani/production.env` (`chmod 600`): `S3_ENDPOINT_URL`, `S3_BUCKET`, `S3_REGION=auto`, `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `MEDIA_BASE_URL` (R2 custom domain or signed endpoint).
5. Restart `reelvani-api`, `reelvani-worker-media`, `reelvani-worker-asr`, and `reelvani-worker-render`.
6. Run `scripts/smoke_full_flow.py --stop-after 7` and `python3 scripts/verify_media.py`.
7. Keep local Garage data read-only for 7 days, then stop `reelvani-storage` and reclaim disk space.

---

## (b) Render and ASR Workers -> Second VPS
**Trigger**: **Render queue wait over 5 minutes** at normal load (`GET /metrics/autoscale`), or **CPU over 70% for an hour** caused by FFmpeg/Whisper competing with web/API traffic.

**Steps**:
1. Provision a second Ubuntu LTS CPU VPS and run `scripts/server_bootstrap.sh` (skip local DB/nginx services or disable them).
2. Connect the worker VPS privately to PostgreSQL (`6432` PgBouncer) and Redis (`6379`) via **WireGuard** or private VPC network only (never expose `5432`/`6432`/`6379` to the public internet).
3. Copy `/etc/reelvani/production.env` (`chmod 600`) with `DATABASE_URL` omitted (workers only need `WORKER_DATABASE_URL`, `REDIS_URL`, `S3_*`, and AI keys).
4. Start `reelvani-worker-asr` and `reelvani-worker-render` on the new VPS (with higher `RENDER_WORKER_MAX_JOBS` / `CPUQuota`).
5. Verify jobs are processed end to end on the new node via `journalctl -u reelvani-worker-render -f`.
6. Drain and stop `reelvani-worker-render` and `reelvani-worker-asr` on the primary VPS (`docs/RUNBOOK.md` **Drain Workers**). Keep `reelvani-outbox` and fast `reelvani-worker-media` on the primary VPS until further growth.

---

## (c) PostgreSQL -> Managed Service
**Trigger**: **First paying customers needing uptime guarantees** (automated failover, PITR, managed backups), DB approaching `> 20 GB`, or RAM contention.

**Steps**:
1. Provision managed PostgreSQL 16+ (AWS RDS, Google Cloud SQL, Neon, or Supabase-style) in the same region as your VPS (`UTF8`, TLS required, transaction pooler enabled).
2. Follow `docs/PORTABILITY.md` Section 2: create canonical roles (`reelvani_owner`, `reelvani_app`, `reelvani_worker`, `reelvani_outbox`, `reelvani_admin_ro`, `reelvani_support_ro`).
3. Put API in brief read-only maintenance, drain workers, take final `scripts/db_backup.sh --plain`.
4. Restore and verify with `scripts/db_restore.sh` (`mismatches=0`, `fk_violations=0`).
5. Update `DATABASE_URL`, `WORKER_DATABASE_URL`, `OUTBOX_DATABASE_URL`, `MIGRATION_DATABASE_URL`, and `DB_SSL_REQUIRED=true` in `/etc/reelvani/production.env` (and on worker VPS).
6. Restart API, outbox, and workers; verify `/ready` returns `200` and run `scripts/smoke_full_flow.py --stop-after 7`.
7. Keep the old VPS PostgreSQL read-only for 7 days as rollback safety net.

---

## (d) Second API Instance Behind a Load Balancer
**Trigger**: **CPU over 70% for an hour** on the primary VPS after (a)-(c) are moved out, or need for zero-downtime rolling deploys / HA.

**Steps**:
1. Confirm Redis, PostgreSQL, and S3 storage are already externalized (zero local state on API nodes).
2. Provision API VPS #2 with `scripts/server_bootstrap.sh`, run `scripts/deploy.sh`, and start `reelvani-api` (and `reelvani-web` if scaling web too).
3. Place a TLS-terminating load balancer (Cloudflare Load Balancing, HAProxy VPS, or managed LB) in front of API VPS #1 and #2 with health check `GET /health` (failover) and `GET /ready` (readiness).
4. Ensure `proxy_buffering off` is preserved on `/(v1/)?jobs/*/events` for SSE progress streams.
5. Verify rolling deploy: remove node #2 from pool, deploy + check `/ready`, re-add, then repeat on node #1.
6. Confirm rate limits and caches behave identically across both nodes (shared Redis).
