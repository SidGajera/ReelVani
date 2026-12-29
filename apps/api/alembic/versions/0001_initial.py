"""initial schema: tenants, users, brands, media_assets, jobs, audit_log, usage_events

Revision ID: 0001
Revises:
Generated from the models with the MySQL dialect, then frozen. Never edit after merge.
"""
from alembic import op

revision = "0001"
down_revision = None
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute("""CREATE TABLE audit_log (
	id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, 
	tenant_id BIGINT UNSIGNED, 
	actor_type VARCHAR(12) NOT NULL, 
	actor_id BIGINT UNSIGNED, 
	action VARCHAR(60) NOT NULL, 
	entity VARCHAR(40) NOT NULL, 
	entity_public_id VARCHAR(26), 
	meta JSON, 
	ip VARCHAR(45), 
	request_id VARCHAR(40), 
	created_at DATETIME NOT NULL DEFAULT (utc_timestamp()), 
	PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci""")
    op.execute("""CREATE INDEX ix_audit_created ON audit_log (created_at)""")
    op.execute("""CREATE INDEX ix_audit_tenant_created ON audit_log (tenant_id, created_at)""")
    op.execute("""CREATE TABLE tenants (
	name VARCHAR(120) NOT NULL, 
	plan ENUM('free','studio') NOT NULL DEFAULT 'free', 
	deleted_at DATETIME, 
	id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, 
	public_id CHAR(26) NOT NULL, 
	created_at DATETIME NOT NULL DEFAULT (utc_timestamp()), 
	PRIMARY KEY (id), 
	UNIQUE (public_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci""")
    op.execute("""CREATE TABLE usage_events (
	id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, 
	tenant_id BIGINT UNSIGNED NOT NULL, 
	kind VARCHAR(40) NOT NULL, 
	amount BIGINT UNSIGNED NOT NULL, 
	created_at DATETIME NOT NULL DEFAULT (utc_timestamp()), 
	PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci""")
    op.execute("""CREATE INDEX ix_usage_tenant_created ON usage_events (tenant_id, created_at)""")
    op.execute("""CREATE TABLE media_assets (
	tenant_id BIGINT UNSIGNED NOT NULL, 
	kind ENUM('source_video','logo','cover_jpg','reel_mp4','square_mp4','captions_srt','audio_mp3') NOT NULL, 
	storage_key VARCHAR(255) COLLATE ascii_bin NOT NULL, 
	mime VARCHAR(80) NOT NULL, 
	bytes BIGINT UNSIGNED NOT NULL, 
	width INTEGER, 
	height INTEGER, 
	duration_ms INTEGER, 
	checksum_sha256 CHAR(64), 
	status ENUM('pending','ready','quarantined','deleted') NOT NULL DEFAULT 'pending', 
	job_id BIGINT UNSIGNED, 
	id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, 
	public_id CHAR(26) NOT NULL, 
	created_at DATETIME NOT NULL DEFAULT (utc_timestamp()), 
	PRIMARY KEY (id), 
	FOREIGN KEY(tenant_id) REFERENCES tenants (id), 
	UNIQUE (storage_key), 
	UNIQUE (public_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci""")
    op.execute("""CREATE INDEX ix_media_job ON media_assets (job_id)""")
    op.execute("""CREATE INDEX ix_media_tenant_kind ON media_assets (tenant_id, kind)""")
    op.execute("""CREATE TABLE users (
	tenant_id BIGINT UNSIGNED NOT NULL, 
	email VARCHAR(254) NOT NULL, 
	email_verified_at DATETIME, 
	name VARCHAR(80), 
	password_hash VARCHAR(255), 
	`role` ENUM('owner','member') NOT NULL DEFAULT 'owner', 
	marketing_consent_at DATETIME, 
	consent_version VARCHAR(20), 
	deleted_at DATETIME, 
	id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, 
	public_id CHAR(26) NOT NULL, 
	created_at DATETIME NOT NULL DEFAULT (utc_timestamp()), 
	PRIMARY KEY (id), 
	FOREIGN KEY(tenant_id) REFERENCES tenants (id), 
	UNIQUE (email), 
	UNIQUE (public_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci""")
    op.execute("""CREATE INDEX ix_users_tenant_id ON users (tenant_id)""")
    op.execute("""CREATE TABLE brands (
	tenant_id BIGINT UNSIGNED NOT NULL, 
	business_name VARCHAR(80) NOT NULL, 
	language ENUM('gu','hi','mr','en') NOT NULL DEFAULT 'gu', 
	tone VARCHAR(40) NOT NULL DEFAULT 'warm', 
	brand_tint VARCHAR(7), 
	rules JSON NOT NULL, 
	logo_asset_id BIGINT UNSIGNED, 
	id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, 
	public_id CHAR(26) NOT NULL, 
	created_at DATETIME NOT NULL DEFAULT (utc_timestamp()), 
	PRIMARY KEY (id), 
	FOREIGN KEY(tenant_id) REFERENCES tenants (id), 
	FOREIGN KEY(logo_asset_id) REFERENCES media_assets (id), 
	UNIQUE (public_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci""")
    op.execute("""CREATE INDEX ix_brands_tenant_id ON brands (tenant_id)""")
    op.execute("""CREATE TABLE jobs (
	tenant_id BIGINT UNSIGNED NOT NULL, 
	brand_id BIGINT UNSIGNED NOT NULL, 
	source_asset_id BIGINT UNSIGNED NOT NULL, 
	status ENUM('queued','running','done','partial','failed','canceled') NOT NULL DEFAULT 'queued', 
	progress SMALLINT NOT NULL DEFAULT '0', 
	step VARCHAR(40), 
	error_code VARCHAR(60), 
	attempts SMALLINT NOT NULL DEFAULT '0', 
	params JSON NOT NULL, 
	cancel_requested BOOL NOT NULL DEFAULT '0', 
	locked_by VARCHAR(60), 
	locked_at DATETIME, 
	started_at DATETIME, 
	finished_at DATETIME, 
	id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, 
	public_id CHAR(26) NOT NULL, 
	created_at DATETIME NOT NULL DEFAULT (utc_timestamp()), 
	PRIMARY KEY (id), 
	FOREIGN KEY(tenant_id) REFERENCES tenants (id), 
	FOREIGN KEY(brand_id) REFERENCES brands (id), 
	FOREIGN KEY(source_asset_id) REFERENCES media_assets (id), 
	UNIQUE (public_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci""")
    op.execute("""CREATE INDEX ix_jobs_status_created ON jobs (status, created_at)""")
    op.execute("""CREATE INDEX ix_jobs_tenant_created ON jobs (tenant_id, created_at)""")


def downgrade() -> None:
    op.execute("DROP TABLE IF EXISTS jobs")
    op.execute("DROP TABLE IF EXISTS brands")
    op.execute("DROP TABLE IF EXISTS users")
    op.execute("DROP TABLE IF EXISTS media_assets")
    op.execute("DROP TABLE IF EXISTS usage_events")
    op.execute("DROP TABLE IF EXISTS tenants")
    op.execute("DROP TABLE IF EXISTS audit_log")
