# Database

MySQL 8.4, InnoDB, utf8mb4. Migrations in apps/api/alembic/versions (0001 creates everything, generated from the models and frozen).

```mermaid
erDiagram
  tenants ||--o{ users : has
  tenants ||--o{ brands : has
  tenants ||--o{ media_assets : owns
  tenants ||--o{ jobs : owns
  brands ||--o{ jobs : used_by
  media_assets ||--o{ jobs : source
  brands }o--|| media_assets : logo
  tenants ||--o{ usage_events : metered
```

Rules: BIGINT UNSIGNED ids, ULID public_id, ENUM statuses, UTC timestamps, keyset pagination, no SELECT *.

Least privilege users (fill in the passwords from a secret manager; run in Step 2)
```sql
CREATE USER 'reelvani_app'@'%'    IDENTIFIED BY '...';
GRANT SELECT, INSERT, UPDATE, DELETE ON reelvani.* TO 'reelvani_app'@'%';
CREATE USER 'reelvani_worker'@'%' IDENTIFIED BY '...';
GRANT SELECT, UPDATE ON reelvani.jobs TO 'reelvani_worker'@'%';
GRANT SELECT, INSERT, UPDATE ON reelvani.media_assets TO 'reelvani_worker'@'%';
GRANT SELECT ON reelvani.brands TO 'reelvani_worker'@'%';
GRANT INSERT ON reelvani.usage_events TO 'reelvani_worker'@'%';
CREATE USER 'reelvani_backup'@'localhost' IDENTIFIED BY '...';
GRANT SELECT, LOCK TABLES, SHOW VIEW, TRIGGER, EVENT ON reelvani.* TO 'reelvani_backup'@'localhost';
```
Migrations run with a separate admin user, never the app user.
