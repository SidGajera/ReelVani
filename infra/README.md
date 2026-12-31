# infra: Hostinger KVM VPS deployment (Ubuntu LTS, no Docker)

Everything runs directly under `systemd` behind `nginx` with TLS (Let's Encrypt). PostgreSQL, PgBouncer, Redis, Garage admin API, and `node_exporter` bind strictly to `localhost`. Only ports `22`, `80`, and `443` are open in `ufw`.

## Layout
- `scripts/server_bootstrap.sh`: idempotent Ubuntu LTS setup (hardening, PG 16+ RAM-tuned, PgBouncer, Redis, nginx, Node LTS, Python venv, FFmpeg, Garage, canonical roles, **no `dev_readonly`**).
- `scripts/deploy.sh`: atomic releases under `/opt/reelvani/releases/<ts>` (keeps last 3), pre-migration `pg_dump`, `alembic upgrade head` as `reelvani_owner`, rolling restart, auto-rollback if `/ready` fails.
- `scripts/check_vps_alerts.sh`: checks disk `> 70%`, RAM `> 85%`, load `> CPU count`, failed systemd units, DLQ `> 0`, backup age `> 26h`, and `/health`.
- `infra/systemd/`: `reelvani-api`, `reelvani-web`, `reelvani-admin`, `reelvani-worker-media`, `reelvani-worker-asr`, `reelvani-worker-render`, `reelvani-outbox`, `reelvani-storage`, plus `reelvani-backup.{service,timer}` and `reelvani-alerts.{service,timer}`.
- `infra/nginx/reelvani.conf`: HTTP->HTTPS redirect, gzip (+ optional brotli), immutable static caching, security headers, `/auth` rate limit, SSE `proxy_buffering off`, presigned S3 proxy, blocked internal endpoints.
- `infra/pgbouncer/pgbouncer.ini`: transaction pooling on `127.0.0.1:6432`.
- `infra/storage/garage.toml.example`: Garage S3-compatible daemon template (AGPL-3.0, single binary, low RAM).
- `infra/env/{production,staging}.env.example`: separate root-owned `600` env files (including the 3 AI provider keys).
- `infra/prometheus/alerts.yml`: Phase 1 API/worker + VPS host/backup/DLQ alerts.
- `infra/logrotate/reelvani`: daily rotation with 14-day retention.

## Environments (while on one VPS)
| Env | DB | Redis DB | Bucket | Ports (API / Web / Admin) | Env file (`root:root 600`) |
|---|---|---|---|---|---|
| `production` | `reelvani` | `/0` | `reelvani-prod` | `8000 / 3000 / 3001` | `/etc/reelvani/production.env` |
| `staging` | `reelvani_staging` | `/1` | `reelvani-staging` | `18000 / 13000 / 13001` | `/etc/reelvani/staging.env` |
| `local` | `reelvani` (local PG) | local `/0` | local disk | `8000 / 3000 / 3001` | repo `.env` (gitignored) |

To create staging `systemd` units on the same VPS while small, copy the production units to `reelvani-staging-*.service`, point `EnvironmentFile` to `/etc/reelvani/staging.env`, `WorkingDirectory` to `/opt/reelvani/staging/current/...`, and update the `--bind` / `--port` flags to `18000`, `13000`, and `13001`, with tighter `MemoryMax` and `CPUQuota`.

## External uptime check
Configure an external uptime monitor (e.g. UptimeRobot free tier or Better Stack) to poll `https://api.<domain>/health` every 60 seconds with HTTPS TLS expiry alerts (14 days before expiry). Alert email/Telegram goes to the founder directly.

## Related docs
- `docs/DBEAVER.md`: SSH tunnel and audited read-only RLS browsing
- `docs/RUNBOOK.md`: deploy, rollback, restore, resize, drain, stuck queue, full disk, secret rotation
- `docs/COST.md`: current monthly costs (intro vs renewal) and move-out triggers
