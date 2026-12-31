# Cost Plan and Move-Out Triggers (Phase 1)

> **Pricing disclaimer**: Figures below are approximate planning ranges as of late 2026 in USD/INR (exact checkout prices, GST, and exchange rates vary). Verify current provider pricing before committing annual billing.

## Monthly Cost Now (Single Hostinger KVM VPS Stage)

| Component | Service / Setup | Intro / Pilot Estimate (Monthly) | Renewal / Ongoing Estimate (Monthly) | Notes |
|---|---|---|---|---|
| **Compute (VPS)** | Hostinger KVM 2 or KVM 4 (Ubuntu LTS, no Docker; 2 to 4 vCPU, 8 to 16 GB RAM, NVMe) | ~\$7 to \$13 (~Rs 600 to Rs 1,100) | ~\$15 to \$26 (~Rs 1,250 to Rs 2,200) | Intro discount requires multi-month prepay; **budget at renewal price**, not intro price. |
| **Domain + DNS** | 1 `.com` or `.in` domain (Cloudflare free DNS) | ~\$1 to \$1.50 (~Rs 85 to Rs 130) amortized | ~\$1 to \$1.50 (~Rs 85 to Rs 130) amortized | Renewed yearly (~\$10 to \$18/yr). |
| **TLS Certificates** | Let's Encrypt (`certbot --nginx`) | \$0 | \$0 | Auto-renewed by systemd timer. |
| **SMS / OTP (India)** | MSG91 (DLT entity + sender ID + transactional OTP) | Pilot: ~\$2 to \$5 (~Rs 170 to Rs 420) | Scales with OTP volume (~Rs 0.15 to Rs 0.25 per SMS + one-time DLT fee) | DLT registration fee is paid separately to telecom portal. |
| **AI APIs (text only)** | OpenAI / Gemini / Claude via AI Gateway (cached, redacted transcript only, per-business budgets) | ~\$2 to \$15 (~Rs 170 to Rs 1,250) | Capped by `AI_GLOBAL_MONTHLY_CAP_MICRO` (alert at 80%) | Self-hosted Whisper handles ASR; rule fallback handles budget exhaustion. |
| **Offsite Backups** | Cloudflare R2 / Backblaze B2 (encrypted `pg_dump` + media mirror) | ~\$0 to \$3 (~Rs 0 to Rs 250) | ~\$3 to \$15 (~Rs 250 to Rs 1,250) | R2 free tier covers early pilot; egress is \$0. |
| **Monitoring / Uptime** | UptimeRobot free tier + `node_exporter` + `check_vps_alerts.sh` | \$0 | \$0 | Upgrade only when SLA/on-call needs paging. |
| **Error Tracking** | Sentry free developer tier | \$0 | \$0 to \$26 | Env-gated via `SENTRY_DSN` with `send_default_pii=False`. |
| **Total (pilot)** | | **~\$12 to \$38 / month** (~Rs 1,000 to Rs 3,200) | **~\$22 to \$65+ / month** (~Rs 1,850 to Rs 5,400+) | Excludes payment gateway fees (% per paid subscription) and GST. |

## When Each Part Moves Out (Concrete Triggers)

Move one piece at a time. Because every service uses env vars (`DATABASE_URL`, `REDIS_URL`, `S3_*`), moving a component requires **zero application code rewrites**.

| Component | Trigger to Move Out | Where It Moves | Estimated Monthly Cost After Move |
|---|---|---|---|
| **Object Storage (`Garage`)** | Disk regularly `> 60%`, media library `> 50 to 80 GB`, or egress saturates VPS bandwidth | **Cloudflare R2** (change `S3_ENDPOINT_URL`, `S3_BUCKET`, `S3_REGION`, keys; copy bucket) | ~\$0.015/GB stored, \$0 egress |
| **Render Workers (`FFmpeg` / `Whisper`)** | Render queue wait `> 2 min` sustained, 15m load `> CPU count` for `> 10 min`, or CPU steals API latency `> 500 ms` | Dedicated **CPU worker VPS** (same `systemd` units + `WORKER_DATABASE_URL` + `REDIS_URL` over private network / WireGuard) | +\$15 to \$40 per worker box |
| **Staging Environment** | First paying customers live (risk of noisy staging jobs affecting prod RAM/disk) | Separate small VPS (KVM 1) | +\$5 to \$10 / month |
| **PostgreSQL 16+** | DB `> 20 GB`, RAM contention with API/workers, or uptime SLA requires automated failover / PITR | Dedicated PostgreSQL VPS or managed PG 16+ (RDS / Neon / Supabase / DigitalOcean Managed PG) | +\$15 to \$50+ / month |
| **Redis** | Queue + cache RAM `> 1 GB` or HA required | Dedicated Redis host or managed Redis (Upstash / Managed Redis) | +\$10 to \$30 / month |
| **API + Web** | Single box exceeds ~70% sustained RAM/CPU after workers & storage are split off | 2nd app VPS behind load balancer / Cloudflare | +\$15 to \$30 / month |
