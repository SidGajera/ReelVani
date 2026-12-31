"""Dependency-free Prometheus metrics registry (text/plain; version=0.0.4).

Tracks:
- Request latency histogram & request count
- Queue depth per queue (also exposed at /metrics/autoscale for worker scaling)
- Job duration per stage
- Render failures by error_code
- Storage bytes per business
- AI cost (micro-USD) and failure rate per provider
- Cache hit/miss counters
"""
from __future__ import annotations

import threading
from collections import defaultdict

_LATENCY_BUCKETS: tuple[float, ...] = (0.05, 0.1, 0.25, 0.5, 0.8, 1.0, 2.5, 5.0, 10.0)


class MetricsRegistry:
    def __init__(self) -> None:
        self._lock = threading.Lock()
        self.http_requests: dict[tuple[str, str, str], int] = defaultdict(int)
        self.http_latency_sum: dict[tuple[str, str], float] = defaultdict(float)
        self.http_latency_count: dict[tuple[str, str], int] = defaultdict(int)
        self.http_latency_buckets: dict[tuple[str, str, float], int] = defaultdict(int)

        self.queue_depth: dict[str, int] = {"media": 0, "asr": 0, "render": 0}
        self.job_stage_sum: dict[str, float] = defaultdict(float)
        self.job_stage_count: dict[str, int] = defaultdict(int)
        self.render_failures: dict[str, int] = defaultdict(int)
        self.storage_bytes: dict[str, int] = {}

        self.ai_cost_micro: dict[str, int] = defaultdict(int)
        self.ai_requests: dict[tuple[str, str], int] = defaultdict(int)
        self.cache_events: dict[tuple[str, str], int] = defaultdict(int)

    def _group_path(self, path: str) -> str:
        norm = path.removeprefix("/v1")
        if norm.startswith("/projects/") and norm.endswith("/generate"):
            return "/projects/:id/generate"
        if norm.startswith("/projects/"):
            return "/projects/:id"
        if norm.startswith("/assets/"):
            return "/assets/:id"
        if norm.startswith("/jobs/"):
            return "/jobs/:id"
        if norm.startswith("/local-storage/"):
            return "/local-storage/:dir"
        if norm.startswith("/share/"):
            return "/share/:tok"
        if norm.startswith("/admin-api/users/"):
            return "/admin-api/users/:id"
        if norm.startswith("/admin-api/tickets/"):
            return "/admin-api/tickets/:id"
        if norm.startswith("/tickets/"):
            return "/tickets/:id"
        return norm or "/"

    def record_http_request(self, method: str, path: str, status_code: int, duration_seconds: float) -> None:
        m = method.upper()
        pg = self._group_path(path)
        sc = f"{status_code // 100}xx"
        dur = max(0.0, float(duration_seconds))
        with self._lock:
            self.http_requests[(m, pg, sc)] += 1
            self.http_latency_sum[(m, pg)] += dur
            self.http_latency_count[(m, pg)] += 1
            for b in _LATENCY_BUCKETS:
                if dur <= b:
                    self.http_latency_buckets[(m, pg, b)] += 1

    def set_queue_depth(self, queue: str, depth: int) -> None:
        with self._lock:
            self.queue_depth[queue] = max(0, int(depth))

    def get_queue_depths(self) -> dict[str, int]:
        with self._lock:
            return dict(self.queue_depth)

    def record_job_stage_duration(self, stage: str, duration_seconds: float) -> None:
        with self._lock:
            self.job_stage_sum[stage] += max(0.0, float(duration_seconds))
            self.job_stage_count[stage] += 1

    def record_render_failure(self, error_code: str) -> None:
        with self._lock:
            self.render_failures[error_code or "unknown"] += 1

    def set_business_storage_bytes(self, business_id: str, num_bytes: int) -> None:
        with self._lock:
            self.storage_bytes[business_id] = max(0, int(num_bytes))

    def record_ai_call(self, provider: str, *, cost_micro: int, ok: bool) -> None:
        status = "ok" if ok else "error"
        with self._lock:
            self.ai_cost_micro[provider] += max(0, int(cost_micro))
            self.ai_requests[(provider, status)] += 1

    def record_cache_event(self, cache_name: str, *, hit: bool) -> None:
        with self._lock:
            self.cache_events[(cache_name, "hit" if hit else "miss")] += 1

    def render_prometheus(self) -> str:
        lines: list[str] = []
        with self._lock:
            lines.append("# HELP reelvani_http_requests_total Total HTTP requests.")
            lines.append("# TYPE reelvani_http_requests_total counter")
            for (m, pg, sc), cnt in sorted(self.http_requests.items()):
                lines.append(f'reelvani_http_requests_total{{method="{m}",path="{pg}",status="{sc}"}} {cnt}')

            lines.append("# HELP reelvani_http_request_duration_seconds HTTP request latency histogram.")
            lines.append("# TYPE reelvani_http_request_duration_seconds histogram")
            for (m, pg), total_cnt in sorted(self.http_latency_count.items()):
                for b in _LATENCY_BUCKETS:
                    b_cnt = self.http_latency_buckets.get((m, pg, b), 0)
                    lines.append(
                        f'reelvani_http_request_duration_seconds_bucket{{method="{m}",path="{pg}",le="{b}"}} {b_cnt}'
                    )
                lines.append(
                    f'reelvani_http_request_duration_seconds_bucket{{method="{m}",path="{pg}",le="+Inf"}} {total_cnt}'
                )
                lines.append(
                    f'reelvani_http_request_duration_seconds_sum{{method="{m}",path="{pg}"}} {self.http_latency_sum[(m, pg)]:.6f}'
                )
                lines.append(
                    f'reelvani_http_request_duration_seconds_count{{method="{m}",path="{pg}"}} {total_cnt}'
                )

            lines.append("# HELP reelvani_queue_depth Current pending job depth per worker queue.")
            lines.append("# TYPE reelvani_queue_depth gauge")
            for q, depth in sorted(self.queue_depth.items()):
                lines.append(f'reelvani_queue_depth{{queue="{q}"}} {depth}')

            lines.append("# HELP reelvani_job_stage_duration_seconds Cumulative job duration per stage.")
            lines.append("# TYPE reelvani_job_stage_duration_seconds summary")
            for stage, cnt in sorted(self.job_stage_count.items()):
                lines.append(f'reelvani_job_stage_duration_seconds_sum{{stage="{stage}"}} {self.job_stage_sum[stage]:.6f}')
                lines.append(f'reelvani_job_stage_duration_seconds_count{{stage="{stage}"}} {cnt}')

            lines.append("# HELP reelvani_render_failures_total Render job failures by error code.")
            lines.append("# TYPE reelvani_render_failures_total counter")
            for code, cnt in sorted(self.render_failures.items()):
                lines.append(f'reelvani_render_failures_total{{error_code="{code}"}} {cnt}')

            lines.append("# HELP reelvani_storage_bytes_total Stored bytes per business.")
            lines.append("# TYPE reelvani_storage_bytes_total gauge")
            for bid, num_bytes in sorted(self.storage_bytes.items()):
                lines.append(f'reelvani_storage_bytes_total{{business_id="{bid}"}} {num_bytes}')

            lines.append("# HELP reelvani_ai_cost_micro_total AI spend in micro-USD per provider.")
            lines.append("# TYPE reelvani_ai_cost_micro_total counter")
            for prov, cost in sorted(self.ai_cost_micro.items()):
                lines.append(f'reelvani_ai_cost_micro_total{{provider="{prov}"}} {cost}')

            lines.append("# HELP reelvani_ai_requests_total AI Gateway calls per provider and outcome.")
            lines.append("# TYPE reelvani_ai_requests_total counter")
            for (prov, st), cnt in sorted(self.ai_requests.items()):
                lines.append(f'reelvani_ai_requests_total{{provider="{prov}",status="{st}"}} {cnt}')

            lines.append("# HELP reelvani_cache_events_total Redis cache hit and miss counts.")
            lines.append("# TYPE reelvani_cache_events_total counter")
            for (cname, res), cnt in sorted(self.cache_events.items()):
                lines.append(f'reelvani_cache_events_total{{cache="{cname}",result="{res}"}} {cnt}')

        return "\n".join(lines) + "\n"


registry = MetricsRegistry()
