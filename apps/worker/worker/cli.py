"""Admin CLI to inspect and requeue dead-letter queue jobs."""
from __future__ import annotations

import argparse
import asyncio
import json

from arq import create_pool
from arq.connections import RedisSettings
from redis.asyncio import Redis

from worker.dlq import list_dead_letters, requeue_dead_letter
from worker.outbox_dispatcher import enqueue_to_arq
from worker.queues import ALL_QUEUES, load_worker_config


async def _run_list(queue: str) -> None:
    cfg = load_worker_config()
    client = Redis.from_url(cfg.redis_url)
    try:
        items = await list_dead_letters(client, queue=queue)
        print(json.dumps({"queue": queue, "count": len(items), "items": items}, indent=2))
    finally:
        await client.aclose()


async def _run_requeue(queue: str, job_id: str) -> None:
    cfg = load_worker_config()
    client = Redis.from_url(cfg.redis_url)
    arq_pool = await create_pool(RedisSettings.from_dsn(cfg.redis_url))
    try:
        ok = await requeue_dead_letter(
            client,
            queue=queue,
            job_id=job_id,
            enqueue_cb=lambda q, p: enqueue_to_arq(arq_pool, q, p),
        )
        print(json.dumps({"queue": queue, "job_id": job_id, "requeued": ok}))
    finally:
        await arq_pool.aclose()
        await client.aclose()


def main() -> None:
    parser = argparse.ArgumentParser(description="ReelVani worker admin CLI")
    sub = parser.add_subparsers(dest="command", required=True)

    list_p = sub.add_parser("dlq-list", help="List dead-letter entries for a queue")
    list_p.add_argument("--queue", choices=ALL_QUEUES, default="media")

    req_p = sub.add_parser("dlq-requeue", help="Requeue one job id from a queue DLQ")
    req_p.add_argument("--queue", choices=ALL_QUEUES, default="media")
    req_p.add_argument("--job-id", required=True)

    args = parser.parse_args()
    if args.command == "dlq-list":
        asyncio.run(_run_list(args.queue))
    elif args.command == "dlq-requeue":
        asyncio.run(_run_requeue(args.queue, args.job_id))


if __name__ == "__main__":
    main()
