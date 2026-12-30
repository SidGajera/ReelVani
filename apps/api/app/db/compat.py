"""PostgreSQL 16+ portability helpers (AGENTS.md rule p1).

All Postgres-specific types/helpers (UUID, TIMESTAMPTZ, JSONB, UUIDv7 generator,
and RLS policy DDL builders) live in this single module or in Alembic migrations.
"""
import os
import time
import uuid

from sqlalchemy import DateTime
from sqlalchemy.dialects.postgresql import JSONB, UUID

UUID_TYPE = UUID(as_uuid=True)
TS_TYPE = DateTime(timezone=True)
JSONB_TYPE = JSONB()

RLS_SETTING = "app.business_id"


def new_uuid7() -> uuid.UUID:
    """Generate a RFC 9562 UUIDv7 in Python (time-ordered, portable across any DB)."""
    timestamp_ms = time.time_ns() // 1_000_000
    rand_bytes = bytearray(os.urandom(10))
    # 48-bit big-endian Unix ms timestamp
    ts_bytes = timestamp_ms.to_bytes(6, byteorder="big", signed=False)
    # Set version 7 (0b0111) in high nibble of byte 6
    rand_bytes[0] = (rand_bytes[0] & 0x0F) | 0x70
    # Set RFC variant (0b10) in top two bits of byte 8
    rand_bytes[2] = (rand_bytes[2] & 0x3F) | 0x80
    return uuid.UUID(bytes=bytes(ts_bytes) + bytes(rand_bytes))


def rls_policy_sql(table_name: str, column_name: str = "business_id") -> list[str]:
    """Return SQL statements enabling and forcing strict tenant RLS on a table."""
    policy_name = f"{table_name}_tenant_isolation"
    expr = f"{column_name} = NULLIF(current_setting('{RLS_SETTING}', true), '')::uuid"
    return [
        f"ALTER TABLE {table_name} ENABLE ROW LEVEL SECURITY",
        f"ALTER TABLE {table_name} FORCE ROW LEVEL SECURITY",
        f"DROP POLICY IF EXISTS {policy_name} ON {table_name}",
        f"CREATE POLICY {policy_name} ON {table_name} USING ({expr}) WITH CHECK ({expr})",
    ]


def rls_drop_policy_sql(table_name: str) -> list[str]:
    policy_name = f"{table_name}_tenant_isolation"
    return [
        f"DROP POLICY IF EXISTS {policy_name} ON {table_name}",
        f"ALTER TABLE {table_name} NO FORCE ROW LEVEL SECURITY",
        f"ALTER TABLE {table_name} DISABLE ROW LEVEL SECURITY",
    ]
