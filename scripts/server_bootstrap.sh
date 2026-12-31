#!/usr/bin/env bash
# Idempotent bootstrap for ONE Hostinger KVM VPS (Ubuntu LTS).
# NO Docker. Configures hardening, PostgreSQL 16+, PgBouncer, Redis, nginx,
# Node LTS, Python venv, FFmpeg, Garage (S3-compatible storage), node_exporter,
# canonical DB roles (NEVER dev_readonly), and staging/production env skeletons.
#
# Run as root on a fresh Ubuntu 22.04/24.04 LTS VPS:
#   DEPLOY_SSH_PUBKEY="ssh-ed25519 ..." bash scripts/server_bootstrap.sh
#
# Optional env overrides:
#   DEPLOY_USER=deploy
#   APP_ROOT=/opt/reelvani
#   SWAP_SIZE_GB=4
#   PG_VERSION=16
#   GARAGE_VERSION=v1.0.1
#   NODE_MAJOR=22
#   BACKUP_DIR=/var/backups/reelvani
#   REELVANI_ENV=production
#
# Never prints passwords or secret values.
set -euo pipefail

DEPLOY_USER="${DEPLOY_USER:-deploy}"
APP_ROOT="${APP_ROOT:-/opt/reelvani}"
BACKUP_DIR="${BACKUP_DIR:-/var/backups/reelvani}"
SWAP_SIZE_GB="${SWAP_SIZE_GB:-4}"
PG_VERSION="${PG_VERSION:-16}"
NODE_MAJOR="${NODE_MAJOR:-22}"
GARAGE_VERSION="${GARAGE_VERSION:-v1.0.1}"
REELVANI_ENV="${REELVANI_ENV:-production}"
ENV_DIR="/etc/reelvani"
STORAGE_ROOT="/var/lib/reelvani/garage"

log() { echo "[bootstrap] $*"; }
die() { echo "[bootstrap] ERROR: $*" >&2; exit 1; }

if [ "$(id -u)" -ne 0 ]; then
  die "Run as root (sudo bash scripts/server_bootstrap.sh)."
fi

if [ "$REELVANI_ENV" = "local" ] || [ "$REELVANI_ENV" = "development" ]; then
  die "Refusing to bootstrap a VPS with REELVANI_ENV='$REELVANI_ENV'. Use staging or production."
fi

export DEBIAN_FRONTEND=noninteractive

log "1. Updating base packages and installing system tools..."
apt-get update -y
apt-get install -y --no-install-recommends \
  ca-certificates curl gnupg lsb-release git ufw fail2ban \
  unattended-upgrades apt-listchanges chrony logrotate \
  build-essential pkg-config libpq-dev libssl-dev libffi-dev \
  ffmpeg python3 python3-venv python3-pip \
  nginx certbot python3-certbot-nginx \
  redis-server pgbouncer \
  jq rsync openssl acl prometheus-node-exporter

# ---------------------------------------------------------------------------
# 2. Non-root deploy user & SSH hardening (key login only)
# ---------------------------------------------------------------------------
log "2. Configuring deploy user ($DEPLOY_USER) and SSH hardening..."
if ! id "$DEPLOY_USER" >/dev/null 2>&1; then
  adduser --disabled-password --gecos "" "$DEPLOY_USER"
fi
install -d -m 700 -o "$DEPLOY_USER" -g "$DEPLOY_USER" "/home/$DEPLOY_USER/.ssh"
AUTH_KEYS="/home/$DEPLOY_USER/.ssh/authorized_keys"
touch "$AUTH_KEYS"
chown "$DEPLOY_USER:$DEPLOY_USER" "$AUTH_KEYS"
chmod 600 "$AUTH_KEYS"

if [ -n "${DEPLOY_SSH_PUBKEY:-}" ]; then
  if ! grep -qxF "$DEPLOY_SSH_PUBKEY" "$AUTH_KEYS"; then
    echo "$DEPLOY_SSH_PUBKEY" >> "$AUTH_KEYS"
  fi
fi

if [ -s "$AUTH_KEYS" ]; then
  cat > /etc/ssh/sshd_config.d/99-reelvani-hardening.conf <<'EOF'
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
ChallengeResponseAuthentication no
PubkeyAuthentication yes
MaxAuthTries 3
X11Forwarding no
AllowTcpForwarding yes
EOF
  # AllowTcpForwarding yes is required for SSH tunnels (docs/DBEAVER.md).
  sshd -t && systemctl reload ssh || systemctl reload sshd
else
  log "WARNING: $AUTH_KEYS is empty. Skipping SSH lockout drop-in until DEPLOY_SSH_PUBKEY is added."
fi

# ---------------------------------------------------------------------------
# 3. Firewall (UFW): allow ONLY 22, 80, 443
# ---------------------------------------------------------------------------
log "3. Configuring UFW firewall (ports 22, 80, 443 only)..."
ufw --force default deny incoming
ufw --force default allow outgoing
ufw allow 22/tcp comment 'SSH'
ufw allow 80/tcp comment 'HTTP (redirect + ACME)'
ufw allow 443/tcp comment 'HTTPS'
ufw --force enable

# ---------------------------------------------------------------------------
# 4. fail2ban, unattended-upgrades, time sync (UTC)
# ---------------------------------------------------------------------------
log "4. Configuring fail2ban, unattended-upgrades, and UTC time sync..."
cat > /etc/fail2ban/jail.d/reelvani.local <<'EOF'
[DEFAULT]
bantime = 1h
findtime = 10m
maxretry = 5

[sshd]
enabled = true
port = ssh
backend = systemd

[nginx-limit-req]
enabled = true
filter = nginx-limit-req
logpath = /var/log/nginx/error.log
maxretry = 10
EOF
systemctl enable --now fail2ban

cat > /etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
EOF
systemctl enable --now unattended-upgrades

timedatectl set-timezone UTC || true
systemctl enable --now chrony

# ---------------------------------------------------------------------------
# 5. Swap file, journald size limit, logrotate
# ---------------------------------------------------------------------------
log "5. Configuring swap (${SWAP_SIZE_GB}G), journald limits, and logrotate..."
if [ ! -f /swapfile ] && [ "$SWAP_SIZE_GB" -gt 0 ]; then
  fallocate -l "${SWAP_SIZE_GB}G" /swapfile || dd if=/dev/zero of=/swapfile bs=1M count=$((SWAP_SIZE_GB * 1024))
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  grep -q '^/swapfile ' /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab
  sysctl -w vm.swappiness=10 >/dev/null
  echo 'vm.swappiness=10' > /etc/sysctl.d/99-reelvani-swap.conf
fi

install -d /etc/systemd/journald.conf.d
cat > /etc/systemd/journald.conf.d/99-reelvani.conf <<'EOF'
[Journal]
SystemMaxUse=500M
RuntimeMaxUse=100M
MaxRetentionSec=14day
Compress=yes
EOF
systemctl restart systemd-journald

cat > /etc/logrotate.d/reelvani <<'EOF'
/var/log/reelvani/*.log {
    daily
    missingok
    rotate 14
    compress
    delaycompress
    notifempty
    copytruncate
    create 0640 deploy deploy
}
EOF

# ---------------------------------------------------------------------------
# 6. Node LTS installation (NodeSource repo)
# ---------------------------------------------------------------------------
log "6. Installing Node.js ${NODE_MAJOR}.x LTS..."
if ! command -v node >/dev/null 2>&1 || [ "$(node -v | sed 's/^v//' | cut -d. -f1)" -lt "$NODE_MAJOR" ]; then
  install -d -m 0755 /etc/apt/keyrings
  curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
    | gpg --dearmor --yes -o /etc/apt/keyrings/nodesource.gpg
  echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_${NODE_MAJOR}.x nodistro main" \
    > /etc/apt/sources.list.d/nodesource.list
  apt-get update -y
  apt-get install -y nodejs
fi

# ---------------------------------------------------------------------------
# 7. PostgreSQL 16+ installation and RAM-tuned configuration
#    Formula documented in docs/RUNBOOK.md:
#      RAM_MB = MemTotal from /proc/meminfo
#      shared_buffers       = 25% of RAM (capped at 8192 MB)
#      effective_cache_size = 75% of RAM
#      maintenance_work_mem = 5% of RAM (capped at 1024 MB)
#      work_mem             = clamp(floor(RAM_MB * 0.25 / (max_conn * 2)), 4, 64) MB
#      wal_buffers          = 16MB (if shared_buffers >= 512MB) else 4MB
# ---------------------------------------------------------------------------
log "7. Installing and tuning PostgreSQL ${PG_VERSION}+..."
if ! dpkg -l "postgresql-${PG_VERSION}" >/dev/null 2>&1; then
  install -d -m 0755 /etc/apt/keyrings
  curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc \
    | gpg --dearmor --yes -o /etc/apt/keyrings/postgresql.gpg
  echo "deb [signed-by=/etc/apt/keyrings/postgresql.gpg] https://apt.postgresql.org/pub/repos/apt $(lsb_release -cs)-pgdg main" \
    > /etc/apt/sources.list.d/pgdg.list
  apt-get update -y
  apt-get install -y "postgresql-${PG_VERSION}" "postgresql-client-${PG_VERSION}"
fi

PG_CONF_DIR="/etc/postgresql/${PG_VERSION}/main"
RAM_KB="$(awk '/MemTotal/ {print $2}' /proc/meminfo)"
RAM_MB=$((RAM_KB / 1024))
MAX_CONN=100
SHARED_BUFFERS_MB=$((RAM_MB / 4))
[ "$SHARED_BUFFERS_MB" -gt 8192 ] && SHARED_BUFFERS_MB=8192
[ "$SHARED_BUFFERS_MB" -lt 256 ] && SHARED_BUFFERS_MB=256
EFFECTIVE_CACHE_MB=$((RAM_MB * 3 / 4))
MAINT_WORK_MEM_MB=$((RAM_MB / 20))
[ "$MAINT_WORK_MEM_MB" -gt 1024 ] && MAINT_WORK_MEM_MB=1024
[ "$MAINT_WORK_MEM_MB" -lt 64 ] && MAINT_WORK_MEM_MB=64
WORK_MEM_MB=$((SHARED_BUFFERS_MB / (MAX_CONN * 2)))
[ "$WORK_MEM_MB" -lt 4 ] && WORK_MEM_MB=4
[ "$WORK_MEM_MB" -gt 64 ] && WORK_MEM_MB=64
WAL_BUFFERS_MB=16
[ "$SHARED_BUFFERS_MB" -lt 512 ] && WAL_BUFFERS_MB=4

install -d "$PG_CONF_DIR/conf.d"
cat > "$PG_CONF_DIR/conf.d/99-reelvani.conf" <<EOF
# Auto-tuned by scripts/server_bootstrap.sh for RAM_MB=${RAM_MB}
listen_addresses = 'localhost'
port = 5432
password_encryption = 'scram-sha-256'
max_connections = ${MAX_CONN}
shared_buffers = ${SHARED_BUFFERS_MB}MB
effective_cache_size = ${EFFECTIVE_CACHE_MB}MB
maintenance_work_mem = ${MAINT_WORK_MEM_MB}MB
work_mem = ${WORK_MEM_MB}MB
wal_buffers = ${WAL_BUFFERS_MB}MB
checkpoint_completion_target = 0.9
random_page_cost = 1.1
effective_io_concurrency = 200
shared_preload_libraries = 'pg_stat_statements'
pg_stat_statements.track = all
pg_stat_statements.max = 5000
log_min_duration_statement = 200ms
log_line_prefix = '%m [%p] %u@%d '
log_checkpoints = on
log_lock_waits = on
EOF

# Ensure local TCP uses scram-sha-256 only (never trust/md5).
sed -i 's/^\(host\s\+all\s\+all\s\+127\.0\.0\.1\/32\s\+\).*/\1scram-sha-256/' "$PG_CONF_DIR/pg_hba.conf"
sed -i 's/^\(host\s\+all\s\+all\s\+::1\/128\s\+\).*/\1scram-sha-256/' "$PG_CONF_DIR/pg_hba.conf"
systemctl enable --now postgresql
systemctl restart postgresql

# ---------------------------------------------------------------------------
# 8. Canonical DB roles and databases (NO dev_readonly in staging/production!)
# ---------------------------------------------------------------------------
log "8. Creating canonical PostgreSQL roles and databases (no dev_readonly)..."
SECRETS_STATE="$ENV_DIR/.bootstrap-db-secrets"
install -d -m 700 -o root -g root "$ENV_DIR"

gen_pw() { openssl rand -base64 36 | tr -d '=+/\n' | cut -c1-32; }

if [ ! -f "$SECRETS_STATE" ]; then
  umask 077
  cat > "$SECRETS_STATE" <<EOF
OWNER_PW=$(gen_pw)
APP_PW=$(gen_pw)
WORKER_PW=$(gen_pw)
OUTBOX_PW=$(gen_pw)
ADMIN_RO_PW=$(gen_pw)
SUPPORT_RO_PW=$(gen_pw)
REDIS_PW=$(gen_pw)
EOF
  chown root:root "$SECRETS_STATE"
  chmod 600 "$SECRETS_STATE"
fi
# shellcheck source=/dev/null
source "$SECRETS_STATE"

su - postgres -c "psql -v ON_ERROR_STOP=1" <<SQL
SELECT format('CREATE ROLE reelvani_owner LOGIN NOSUPERUSER NOBYPASSRLS NOCREATEDB NOCREATEROLE PASSWORD %L', '${OWNER_PW}')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_owner') \gexec

SELECT format('CREATE ROLE reelvani_app LOGIN NOSUPERUSER NOBYPASSRLS NOCREATEDB NOCREATEROLE PASSWORD %L', '${APP_PW}')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_app') \gexec

SELECT format('CREATE ROLE reelvani_worker LOGIN NOSUPERUSER NOBYPASSRLS NOCREATEDB NOCREATEROLE PASSWORD %L', '${WORKER_PW}')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_worker') \gexec

SELECT format('CREATE ROLE reelvani_outbox LOGIN NOSUPERUSER NOBYPASSRLS NOCREATEDB NOCREATEROLE PASSWORD %L', '${OUTBOX_PW}')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_outbox') \gexec

SELECT format('CREATE ROLE reelvani_admin_ro LOGIN NOSUPERUSER NOBYPASSRLS NOCREATEDB NOCREATEROLE PASSWORD %L', '${ADMIN_RO_PW}')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_admin_ro') \gexec

-- Audited read-only support role subject to RLS (docs/DBEAVER.md).
-- Must set app.business_id per transaction; logs all statements.
SELECT format('CREATE ROLE reelvani_support_ro LOGIN NOSUPERUSER NOBYPASSRLS NOCREATEDB NOCREATEROLE PASSWORD %L', '${SUPPORT_RO_PW}')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'reelvani_support_ro') \gexec
ALTER ROLE reelvani_support_ro SET default_transaction_read_only = on;
ALTER ROLE reelvani_support_ro SET log_statement = 'all';
ALTER ROLE reelvani_support_ro SET statement_timeout = '30s';

-- Safety check: fail loudly if dev_readonly somehow exists on this server.
DO \$\$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'dev_readonly') THEN
    RAISE EXCEPTION 'dev_readonly role MUST NOT exist in staging or production!';
  END IF;
END \$\$;
SQL

for db in reelvani reelvani_staging; do
  su - postgres -c "psql -v ON_ERROR_STOP=1" <<SQL
SELECT format('CREATE DATABASE %I OWNER reelvani_owner ENCODING ''UTF8''', '${db}')
WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = '${db}') \gexec
SQL
  su - postgres -c "psql -v ON_ERROR_STOP=1 -d '${db}'" <<'SQL'
ALTER SCHEMA public OWNER TO reelvani_owner;
GRANT USAGE ON SCHEMA public TO reelvani_app, reelvani_worker, reelvani_outbox, reelvani_admin_ro, reelvani_support_ro;
ALTER DEFAULT PRIVILEGES FOR ROLE reelvani_owner IN SCHEMA public
  GRANT SELECT ON TABLES TO reelvani_support_ro;
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
SQL
done

# ---------------------------------------------------------------------------
# 9. PgBouncer (transaction mode on 127.0.0.1:6432)
# ---------------------------------------------------------------------------
log "9. Configuring PgBouncer (transaction mode on localhost:6432)..."
install -d -m 750 -o postgres -g postgres /etc/pgbouncer
if [ -f "$APP_ROOT/current/infra/pgbouncer/pgbouncer.ini" ]; then
  cp "$APP_ROOT/current/infra/pgbouncer/pgbouncer.ini" /etc/pgbouncer/pgbouncer.ini
else
  cat > /etc/pgbouncer/pgbouncer.ini <<'EOF'
[databases]
reelvani = host=127.0.0.1 port=5432 dbname=reelvani
reelvani_staging = host=127.0.0.1 port=5432 dbname=reelvani_staging

[pgbouncer]
listen_addr = 127.0.0.1
listen_port = 6432
auth_type = scram-sha-256
auth_file = /etc/pgbouncer/userlist.txt
pool_mode = transaction
max_client_conn = 500
default_pool_size = 20
reserve_pool_size = 5
ignore_startup_parameters = extra_float_digits,search_path
admin_users = postgres
EOF
fi
touch /etc/pgbouncer/userlist.txt
chown postgres:postgres /etc/pgbouncer/userlist.txt
chmod 600 /etc/pgbouncer/userlist.txt
log "Note: populate /etc/pgbouncer/userlist.txt with SCRAM hashes from pg_shadow (see docs/RUNBOOK.md)."
systemctl enable pgbouncer
systemctl restart pgbouncer || log "WARNING: PgBouncer restart deferred until userlist.txt is populated."

# ---------------------------------------------------------------------------
# 10. Redis (localhost only, password, AOF+RDB persistence)
# ---------------------------------------------------------------------------
log "10. Configuring Redis (localhost only, password, persistence)..."
REDIS_CONF="/etc/redis/redis.conf"
cp -n "$REDIS_CONF" "${REDIS_CONF}.bak" || true
cat > /etc/redis/reelvani.conf <<EOF
bind 127.0.0.1 ::1
protected-mode yes
port 6379
requirepass ${REDIS_PW}
appendonly yes
appendfsync everysec
save 900 1
save 300 10
save 60 10000
maxmemory-policy noeviction
EOF
chmod 640 /etc/redis/reelvani.conf
chown root:redis /etc/redis/reelvani.conf
grep -q 'include /etc/redis/reelvani.conf' "$REDIS_CONF" || echo 'include /etc/redis/reelvani.conf' >> "$REDIS_CONF"
systemctl enable --now redis-server
systemctl restart redis-server

# ---------------------------------------------------------------------------
# 11. S3-compatible object storage: Garage (AGPL-3.0, single binary, low RAM)
# ---------------------------------------------------------------------------
log "11. Installing Garage S3-compatible storage (${GARAGE_VERSION})..."
if [ ! -x /usr/local/bin/garage ]; then
  ARCH="$(uname -m)"
  case "$ARCH" in
    x86_64) GARAGE_ARCH="x86_64-unknown-linux-musl" ;;
    aarch64) GARAGE_ARCH="aarch64-unknown-linux-musl" ;;
    *) die "Unsupported arch for Garage binary: $ARCH" ;;
  esac
  curl -fsSL "https://garagehq.deuxfleurs.fr/_releases/${GARAGE_VERSION}/${GARAGE_ARCH}/garage" \
    -o /usr/local/bin/garage
  chmod 755 /usr/local/bin/garage
fi
install -d -m 750 -o "$DEPLOY_USER" -g "$DEPLOY_USER" "$STORAGE_ROOT/meta" "$STORAGE_ROOT/data"
install -d -m 750 -o root -g "$DEPLOY_USER" /etc/garage
if [ ! -f /etc/garage/garage.toml ]; then
  RPC_SECRET="$(openssl rand -hex 32)"
  ADMIN_TOKEN="$(openssl rand -hex 32)"
  cat > /etc/garage/garage.toml <<EOF
metadata_dir = "${STORAGE_ROOT}/meta"
data_dir = "${STORAGE_ROOT}/data"
db_engine = "lmdb"
replication_factor = 1

rpc_bind_addr = "127.0.0.1:3901"
rpc_public_addr = "127.0.0.1:3901"
rpc_secret = "${RPC_SECRET}"

[s3_api]
s3_region = "garage"
api_bind_addr = "127.0.0.1:3900"
root_domain = ".s3.garage.localhost"

[admin]
api_bind_addr = "127.0.0.1:3903"
admin_token = "${ADMIN_TOKEN}"
EOF
  chmod 640 /etc/garage/garage.toml
  chown root:"$DEPLOY_USER" /etc/garage/garage.toml
fi

# ---------------------------------------------------------------------------
# 12. Application directories, backup dirs, env skeletons (root:root 600)
# ---------------------------------------------------------------------------
log "12. Creating app directories, backup dirs, and root-owned 600 env files..."
install -d -m 755 -o "$DEPLOY_USER" -g "$DEPLOY_USER" "$APP_ROOT" "$APP_ROOT/releases" "$APP_ROOT/shared" /var/log/reelvani /var/lib/reelvani/scratch
install -d -m 700 -o root -g root "$BACKUP_DIR" "$BACKUP_DIR/pre-migrate" "$BACKUP_DIR/daily"

for target in production staging; do
  ENV_FILE="$ENV_DIR/${target}.env"
  if [ ! -f "$ENV_FILE" ]; then
    DB_NAME="reelvani"
    REDIS_DB="0"
    BUCKET="reelvani-prod"
    if [ "$target" = "staging" ]; then
      DB_NAME="reelvani_staging"
      REDIS_DB="1"
      BUCKET="reelvani-staging"
    fi
    umask 077
    cat > "$ENV_FILE" <<EOF
# Root-owned chmod 600. Fill HTTPS URLs, SMS, Razorpay, S3 keys, and AI provider keys.
# Never commit or print this file.
APP_ENV=${target}
LOG_LEVEL=INFO
SITE_URL=https://CHANGE_ME_DOMAIN
ADMIN_URL=https://admin.CHANGE_ME_DOMAIN
API_PUBLIC_URL=https://api.CHANGE_ME_DOMAIN
API_INTERNAL_URL=http://127.0.0.1:8000
MEDIA_BASE_URL=https://media.CHANGE_ME_DOMAIN
DATABASE_URL=postgresql+asyncpg://reelvani_app:${APP_PW}@127.0.0.1:6432/${DB_NAME}
WORKER_DATABASE_URL=postgresql+asyncpg://reelvani_worker:${WORKER_PW}@127.0.0.1:6432/${DB_NAME}
OUTBOX_DATABASE_URL=postgresql+asyncpg://reelvani_outbox:${OUTBOX_PW}@127.0.0.1:6432/${DB_NAME}
MIGRATION_DATABASE_URL=postgresql+psycopg://reelvani_owner:${OWNER_PW}@127.0.0.1:5432/${DB_NAME}
REDIS_URL=redis://:${REDIS_PW}@127.0.0.1:6379/${REDIS_DB}
STORAGE_DRIVER=s3
S3_BUCKET=${BUCKET}
S3_ENDPOINT_URL=http://127.0.0.1:3900
S3_REGION=garage
AWS_ACCESS_KEY_ID=CHANGE_ME
AWS_SECRET_ACCESS_KEY=CHANGE_ME
JWT_SECRET=$(openssl rand -hex 32)
CSRF_SECRET=$(openssl rand -hex 32)
OPENAI_API_KEY=
GEMINI_API_KEY=
ANTHROPIC_API_KEY=
RENDER_WORKER_MAX_JOBS=2
RENDER_FFMPEG_THREADS=2
RENDER_SCRATCH_ROOT=/var/lib/reelvani/scratch
EOF
    chown root:root "$ENV_FILE"
    chmod 600 "$ENV_FILE"
  fi
done

# ---------------------------------------------------------------------------
# 13. node_exporter bound to localhost only
# ---------------------------------------------------------------------------
log "13. Restricting prometheus-node-exporter to 127.0.0.1:9100..."
if [ -f /etc/default/prometheus-node-exporter ]; then
  echo 'ARGS="--web.listen-address=127.0.0.1:9100"' > /etc/default/prometheus-node-exporter
  systemctl enable --now prometheus-node-exporter
  systemctl restart prometheus-node-exporter
fi

log "Bootstrap complete."
log "Next steps:"
log "  1. Fill HTTPS domains, S3 keys, SMS, and AI provider keys in /etc/reelvani/production.env and staging.env (mode 600)."
log "  2. Populate /etc/pgbouncer/userlist.txt and restart pgbouncer."
log "  3. Initialize Garage layout/bucket/keys (see docs/RUNBOOK.md)."
log "  4. Install systemd units from infra/systemd/ and nginx config from infra/nginx/reelvani.conf."
log "  5. Obtain Let's Encrypt TLS certs with certbot --nginx."
