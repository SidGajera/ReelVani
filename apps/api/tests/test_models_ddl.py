"""Compiles every model with the MySQL dialect. Catches typos without needing a database."""
from sqlalchemy.dialects import mysql
from sqlalchemy.schema import CreateTable

from app.db.models import Base


def test_all_tables_compile_for_mysql():
    names = set()
    for t in Base.metadata.sorted_tables:
        ddl = str(CreateTable(t).compile(dialect=mysql.dialect()))
        assert "BIGINT UNSIGNED" in ddl
        names.add(t.name)
    assert {"tenants", "users", "brands", "media_assets", "jobs", "audit_log", "usage_events"} <= names


def test_every_tenant_table_has_tenant_id():
    for t in Base.metadata.sorted_tables:
        if t.name in {"tenants", "audit_log"}:
            continue
        assert "tenant_id" in t.c, f"{t.name} is missing tenant_id"
