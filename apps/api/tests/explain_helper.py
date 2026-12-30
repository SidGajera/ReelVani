"""PostgreSQL EXPLAIN helper for verifying hot queries use indexes (never Seq Scan)."""
from typing import Any

from sqlalchemy import text
from sqlalchemy.engine import Connection


def _collect_node_types(plan: dict[str, Any], out: list[tuple[str, str | None]]) -> None:
    node_type = str(plan.get("Node Type", ""))
    rel_name = plan.get("Relation Name")
    out.append((node_type, str(rel_name) if rel_name is not None else None))
    for child in plan.get("Plans", []) or []:
        if isinstance(child, dict):
            _collect_node_types(child, out)


def assert_no_seq_scan(
    conn: Connection,
    sql: str,
    params: dict[str, Any] | None = None,
    *,
    table_name: str,
    force_index_eval: bool = True,
) -> list[tuple[str, str | None]]:
    """Run EXPLAIN (FORMAT JSON) and fail if PostgreSQL plans a Seq Scan on table_name.

    On tiny test tables Postgres naturally prefers Seq Scan; force_index_eval=True runs
    SET LOCAL enable_seqscan = off inside the transaction to prove a usable index exists.
    """
    if force_index_eval:
        conn.execute(text("SET LOCAL enable_seqscan = off"))
    raw = conn.execute(text(f"EXPLAIN (FORMAT JSON) {sql}"), params or {}).scalar_one()
    plan_root = raw[0]["Plan"]
    nodes: list[tuple[str, str | None]] = []
    _collect_node_types(plan_root, nodes)
    seq_hits = [n for n in nodes if n[0] == "Seq Scan" and n[1] == table_name]
    assert not seq_hits, f"Unexpected Seq Scan on {table_name}: nodes={nodes} sql={sql}"
    return nodes
