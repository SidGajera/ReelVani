#!/usr/bin/env python3
"""Verify a restored PostgreSQL database: per-table row counts and foreign key integrity.

Usage:
  python scripts/verify_db_restore.py --target-url postgresql://... [--expected-counts counts.json]

Exits non-zero on any row-count mismatch or foreign-key violation.
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any


def _clean_psycopg_url(url: str) -> str:
    for prefix in ("postgresql+psycopg://", "postgresql+asyncpg://", "postgres://"):
        if url.startswith(prefix):
            return "postgresql://" + url[len(prefix) :]
    return url


def verify_database(target_url: str, expected_counts: dict[str, int] | None = None) -> dict[str, Any]:
    import psycopg

    dsn = _clean_psycopg_url(target_url)
    mismatches: list[str] = []
    fk_violations: list[str] = []
    actual_counts: dict[str, int] = {}

    with psycopg.connect(dsn, autocommit=True) as conn, conn.cursor() as cur:
        cur.execute(
            "SELECT schemaname, tablename FROM pg_tables "
            "WHERE schemaname = 'public' ORDER BY tablename"
        )
        tables = [(str(r[0]), str(r[1])) for r in cur.fetchall()]
        if not tables:
            raise RuntimeError("No tables found in public schema.")

        for schema, table in tables:
            qualified = f"{schema}.{table}"
            cur.execute(f'SELECT count(*) FROM "{schema}"."{table}"')
            row = cur.fetchone()
            cnt = int(row[0]) if row else 0
            actual_counts[qualified] = cnt

        if expected_counts is not None:
            all_keys = sorted(set(expected_counts) | set(actual_counts))
            for key in all_keys:
                exp = expected_counts.get(key)
                act = actual_counts.get(key)
                if exp != act:
                    mismatches.append(f"{key}: expected={exp} actual={act}")

        # Check every foreign key constraint for orphaned child rows.
        cur.execute(
            """
            SELECT
                con.conname,
                src_ns.nspname AS src_schema,
                src_tbl.relname AS src_table,
                array_agg(src_att.attname ORDER BY u.ord) AS src_cols,
                dst_ns.nspname AS dst_schema,
                dst_tbl.relname AS dst_table,
                array_agg(dst_att.attname ORDER BY u.ord) AS dst_cols
            FROM pg_constraint con
            JOIN pg_class src_tbl ON src_tbl.oid = con.conrelid
            JOIN pg_namespace src_ns ON src_ns.oid = src_tbl.relnamespace
            JOIN pg_class dst_tbl ON dst_tbl.oid = con.confrelid
            JOIN pg_namespace dst_ns ON dst_ns.oid = dst_tbl.relnamespace
            CROSS JOIN LATERAL unnest(con.conkey, con.confkey) WITH ORDINALITY AS u(sc, dc, ord)
            JOIN pg_attribute src_att ON src_att.attrelid = src_tbl.oid AND src_att.attnum = u.sc
            JOIN pg_attribute dst_att ON dst_att.attrelid = dst_tbl.oid AND dst_att.attnum = u.dc
            WHERE con.contype = 'f' AND src_ns.nspname = 'public'
            GROUP BY con.conname, src_ns.nspname, src_tbl.relname, dst_ns.nspname, dst_tbl.relname
            ORDER BY src_tbl.relname, con.conname
            """
        )
        fks = cur.fetchall()
        for conname, s_sch, s_tbl, s_cols, d_sch, d_tbl, d_cols in fks:
            non_null = " AND ".join(f'c."{c}" IS NOT NULL' for c in s_cols)
            join_cond = " AND ".join(
                f'p."{dc}" = c."{sc}"' for sc, dc in zip(s_cols, d_cols, strict=True)
            )
            check_sql = (
                f'SELECT count(*) FROM "{s_sch}"."{s_tbl}" c '
                f'WHERE {non_null} AND NOT EXISTS ('
                f'SELECT 1 FROM "{d_sch}"."{d_tbl}" p WHERE {join_cond})'
            )
            cur.execute(check_sql)
            bad_row = cur.fetchone()
            bad = int(bad_row[0]) if bad_row else 0
            if bad > 0:
                fk_violations.append(f"{s_tbl}.{conname}: {bad} orphaned rows")

    return {
        "tables_checked": len(actual_counts),
        "actual_counts": actual_counts,
        "mismatches": mismatches,
        "fk_checked": len(fks),
        "fk_violations": fk_violations,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Verify restored PostgreSQL DB row counts and FKs")
    parser.add_argument("--target-url", required=True, help="Target PostgreSQL connection URL")
    parser.add_argument("--expected-counts", default="", help="Optional JSON file from db_backup.sh")
    args = parser.parse_args(argv)

    expected: dict[str, int] | None = None
    if args.expected_counts:
        expected = json.loads(Path(args.expected_counts).read_text(encoding="utf-8"))
        if not isinstance(expected, dict):
            print("ERROR: expected-counts JSON must be an object mapping table->count.", file=sys.stderr)
            return 2

    report = verify_database(args.target_url, expected)
    print(
        f"verify_db_restore: tables={report['tables_checked']} "
        f"fks={report['fk_checked']} "
        f"mismatches={len(report['mismatches'])} "
        f"fk_violations={len(report['fk_violations'])}"
    )
    if report["mismatches"]:
        for m in report["mismatches"]:
            print(f"MISMATCH: {m}", file=sys.stderr)
    if report["fk_violations"]:
        for v in report["fk_violations"]:
            print(f"FK_VIOLATION: {v}", file=sys.stderr)
    return 1 if (report["mismatches"] or report["fk_violations"]) else 0


if __name__ == "__main__":
    raise SystemExit(main())
