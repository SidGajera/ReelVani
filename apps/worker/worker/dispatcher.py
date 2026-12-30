"""Runnable transactional outbox dispatcher: `python -m worker.dispatcher`.

Uses OUTBOX_DATABASE_URL (low-privilege `reelvani_outbox`, NO BYPASSRLS, NO DDL),
claims pending outbox_events with FOR UPDATE SKIP LOCKED, and enqueues directly via arq.
"""
from __future__ import annotations

import argparse
import asyncio
import json
import logging
import os
import signal
from typing import Any
from urllib.parse import urlparse

import asyncpg
from arq import create_pool
from arq.connections import RedisSettings
from redis.asyncio import Redis

from worker.env import load_worker_env, to_asyncpg_dsn
from worker.outbox_dispatcher import (
    CLAIM_PENDING_OUTBOX_ASYNCPG_SQL,
    MARK_DISPATCHED_ASYNCPG_SQL,
    MARK_FAILED_ASYNCPG_SQL,
    ArqEnqueuer,
    OutboxRow,
    dispatch_outbox_batch,
)

log = logging.getLogger("reelvani.worker.dispatcher")

_FORBIDDEN_ROLES = frozenset({"postgres", "reelvani_owner", "dev_readonly"})


def _validate_outbox_dsn(raw_url: str) -> str:
    if not raw_url:
        raise RuntimeError(
            "OUTBOX_DATABASE_URL is not set. Run scripts/dev_db.ps1 to create reelvani_outbox "
            "and set OUTBOX_DATABASE_URL in .env."
        )
    dsn = to_asyncpg_dsn(raw_url)
    user = (urlparse(dsn).username or "").strip().lower()
    if user in _FORBIDDEN_ROLES:
        raise RuntimeError(
            f"Refusing to run outbox dispatcher as privileged role '{user}'. "
            "Use low-privilege role reelvani_outbox."
        )
    return dsn


def _parse_payload(raw: Any) -> dict[str, Any]:
    if isinstance(raw, dict):
        return raw
    if isinstance(raw, str):
        parsed = json.loads(raw)
        return parsed if isinstance(parsed, dict) else {}
    return {}


async def dispatch_once(
    pool: asyncpg.Pool,
    *,
    arq_pool: ArqEnqueuer,
    redis_client: Redis,
    batch_size: int = 50,
) -> tuple[int, int]:
    """Claim one batch of pending outbox rows with SKIP LOCKED and enqueue to arq."""
    async with pool.acquire() as conn, conn.transaction():
        db_rows = await conn.fetch(CLAIM_PENDING_OUTBOX_ASYNCPG_SQL, batch_size)
        if not db_rows:
            return 0, 0
        outbox_rows = [
            OutboxRow(
                id=str(r["id"]),
                business_id=str(r["business_id"]) if r["business_id"] is not None else None,
                topic=str(r["topic"]),
                payload_json=_parse_payload(r["payload_json"]),
            )
            for r in db_rows
        ]

        async def _mark_dispatched(event_id: str) -> None:
            await conn.execute(MARK_DISPATCHED_ASYNCPG_SQL, event_id)

        async def _mark_failed(event_id: str) -> None:
            await conn.execute(MARK_FAILED_ASYNCPG_SQL, event_id)

        return await dispatch_outbox_batch(
            outbox_rows,
            redis_client=redis_client,
            mark_dispatched=_mark_dispatched,
            mark_failed=_mark_failed,
            arq_pool=arq_pool,
        )


async def run_dispatcher(*, once: bool = False, poll_interval: float = 0.5, batch_size: int = 50) -> None:
    load_worker_env()
    outbox_dsn = _validate_outbox_dsn(os.environ.get("OUTBOX_DATABASE_URL", ""))
    redis_url = os.environ.get("REDIS_URL", "redis://127.0.0.1:6379/0")

    pg_pool = await asyncpg.create_pool(dsn=outbox_dsn, min_size=1, max_size=4)
    arq_pool = await create_pool(RedisSettings.from_dsn(redis_url))
    redis_client: Redis = Redis.from_url(redis_url)
    stop_event = asyncio.Event()

    def _request_stop() -> None:
        stop_event.set()

    loop = asyncio.get_running_loop()
    for sig in (signal.SIGINT, signal.SIGTERM):
        try:
            loop.add_signal_handler(sig, _request_stop)
        except NotImplementedError:
            pass

    log.info("outbox dispatcher started", extra={"once": once, "batch_size": batch_size})
    try:
        while not stop_event.is_set():
            ok_count, fail_count = await dispatch_once(
                pg_pool,
                arq_pool=arq_pool,
                redis_client=redis_client,
                batch_size=batch_size,
            )
            if ok_count or fail_count:
                log.info(
                    "outbox batch processed",
                    extra={"dispatched": ok_count, "failed": fail_count},
                )
            if once:
                return
            await asyncio.sleep(poll_interval)
    finally:
        await redis_client.aclose()
        await arq_pool.aclose()
        await pg_pool.close()


def main() -> None:
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s %(message)s")
    parser = argparse.ArgumentParser(description="ReelVani transactional outbox dispatcher")
    parser.add_argument("--once", action="store_true", help="Claim and dispatch one batch, then exit")
    parser.add_argument("--poll-interval", type=float, default=0.5, help="Seconds between poll cycles")
    parser.add_argument("--batch-size", type=int, default=50, help="Max pending rows claimed per cycle")
    args = parser.parse_args()
    asyncio.run(
        run_dispatcher(
            once=args.once,
            poll_interval=max(0.1, args.poll_interval),
            batch_size=max(1, min(500, args.batch_size)),
        )
    )


if __name__ == "__main__":
    main()
