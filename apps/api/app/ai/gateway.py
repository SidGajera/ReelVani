"""Unified AI Gateway: routing, fallback, circuit breaker, schema retry, cache, budgets, redaction."""
from __future__ import annotations

import asyncio
import hashlib
import json
import logging
import time
from collections.abc import Awaitable, Callable
from dataclasses import dataclass
from typing import Any, TypeVar

from pydantic import BaseModel, ValidationError
from redis.asyncio import Redis

from app.ai.circuit_breaker import CircuitBreaker
from app.ai.providers import LLMProvider, build_default_llm_adapters
from app.ai.redaction import redact_pii_text
from app.ai.schemas import AiTaskName, BusinessAiContext, GatewayResult
from app.core.config import Settings, get_settings

log = logging.getLogger("reelvani.ai")

OutputT = TypeVar("OutputT", bound=BaseModel)


@dataclass(frozen=True)
class AiUsageRecord:
    business_id: str
    task: AiTaskName
    provider: str
    model: str
    prompt_version: int
    tokens_in: int
    tokens_out: int
    cost_micro: int
    latency_ms: int
    cache_hit: bool
    status: str
    request_id: str = "-"


UsageSink = Callable[[AiUsageRecord], Awaitable[None]]


def cache_key_for_call(task: str, prompt_version: int, normalized_input: str) -> str:
    digest = hashlib.sha256(f"{task}:v{prompt_version}:{normalized_input}".encode()).hexdigest()
    return f"ai:cache:{task}:v{prompt_version}:{digest[:32]}"


class AiGateway:
    """Single gateway for all AI text calls across API and workers."""

    def __init__(
        self,
        *,
        providers: dict[str, LLMProvider] | None = None,
        circuit_breaker: CircuitBreaker | None = None,
        redis_client: Redis | None = None,
        usage_sink: UsageSink | None = None,
        settings: Settings | None = None,
        db_global_enabled: bool = True,
        enabled_providers: set[str] | None = None,
        route_order: dict[str, list[str]] | None = None,
        prompt_versions: dict[str, int] | None = None,
        prompt_bodies: dict[str, str] | None = None,
        business_daily_spent_micro: int = 0,
        business_monthly_spent_micro: int = 0,
        global_monthly_spent_micro: int = 0,
    ) -> None:
        self._s = settings or get_settings()
        self._providers = providers if providers is not None else build_default_llm_adapters(self._s)
        self._cb = circuit_breaker or CircuitBreaker()
        self._redis = redis_client
        self._usage_sink = usage_sink
        self._db_global_enabled = db_global_enabled
        self._enabled_providers = (
            enabled_providers if enabled_providers is not None else set(self._providers.keys())
        )
        self._route_order = route_order or {}
        self._prompt_versions = prompt_versions or {}
        self._prompt_bodies = prompt_bodies or {}
        self._biz_daily_spent = business_daily_spent_micro
        self._biz_monthly_spent = business_monthly_spent_micro
        self._global_monthly_spent = global_monthly_spent_micro
        self.alerts: list[str] = []

    async def _log_usage(self, rec: AiUsageRecord) -> None:
        log.info(
            "ai_call task=%s provider=%s status=%s cache_hit=%s latency_ms=%d",
            rec.task,
            rec.provider,
            rec.status,
            rec.cache_hit,
            rec.latency_ms,
            extra={"request_id": rec.request_id},
        )
        if self._usage_sink is not None:
            await self._usage_sink(rec)

    def _check_budget_and_alert(self) -> tuple[bool, str | None]:
        cap = self._s.ai_global_monthly_cap_micro
        if cap > 0 and self._global_monthly_spent >= int(cap * 0.8):
            msg = f"global_ai_cap_80pct:{self._global_monthly_spent}/{cap}"
            if msg not in self.alerts:
                self.alerts.append(msg)
                log.warning("ALERT global AI spend reached 80 percent of monthly cap", extra={"event": "ai.cap.alert80"})
        if cap > 0 and self._global_monthly_spent >= cap:
            return False, "global_budget_exceeded"
        if self._s.ai_business_daily_budget_micro > 0 and self._biz_daily_spent >= self._s.ai_business_daily_budget_micro:
            return False, "business_daily_budget_exceeded"
        if self._s.ai_business_monthly_budget_micro > 0 and self._biz_monthly_spent >= self._s.ai_business_monthly_budget_micro:
            return False, "business_monthly_budget_exceeded"
        return True, None

    async def run_text_task(
        self,
        *,
        task: AiTaskName,
        raw_text: str,
        context: BusinessAiContext,
        output_schema: type[OutputT],
        fallback_factory: Callable[[], OutputT],
        request_id: str | None = None,
    ) -> GatewayResult[OutputT]:
        from app.core.logging import get_request_id

        eff_rid = request_id or get_request_id()
        version = self._prompt_versions.get(task, 1)

        # 1. Global kill switch (env OR DB flag)
        if not self._s.ai_global_enabled or not self._db_global_enabled:
            out = fallback_factory()
            await self._log_usage(
                AiUsageRecord(
                    business_id=context.business_id, task=task, provider="rule_fallback", model="rules",
                    prompt_version=version, tokens_in=0, tokens_out=0, cost_micro=0, latency_ms=0,
                    cache_hit=False, status="kill_switch", request_id=eff_rid,
                )
            )
            return GatewayResult(
                task=task, output=out, provider="rule_fallback", prompt_version=version,
                degraded=True, degraded_reason="global_kill_switch",
            )

        # 2. Per-business AI toggle
        if not context.ai_assist_enabled:
            out = fallback_factory()
            await self._log_usage(
                AiUsageRecord(
                    business_id=context.business_id, task=task, provider="rule_fallback", model="rules",
                    prompt_version=version, tokens_in=0, tokens_out=0, cost_micro=0, latency_ms=0,
                    cache_hit=False, status="business_ai_off",
                )
            )
            return GatewayResult(
                task=task, output=out, provider="rule_fallback", prompt_version=version,
                degraded=True, degraded_reason="ai_assist_disabled",
            )

        # 3. Redact PII (phone numbers and emails) BEFORE caching or calling any LLM
        redacted_text = redact_pii_text(raw_text).strip()
        normalized = json.dumps(
            {"t": redacted_text, "ctx": context.model_dump(exclude={"ai_assist_enabled"})},
            sort_keys=True,
        )
        ckey = cache_key_for_call(task, version, normalized)

        # 4. Cache check
        if self._redis is not None:
            cached = await self._redis.get(ckey)
            if cached:
                parsed_raw = cached.decode("utf-8") if isinstance(cached, bytes) else str(cached)
                cached_out = output_schema.model_validate_json(parsed_raw)
                await self._log_usage(
                    AiUsageRecord(
                        business_id=context.business_id, task=task, provider="cache", model="redis",
                        prompt_version=version, tokens_in=0, tokens_out=0, cost_micro=0, latency_ms=0,
                        cache_hit=True, status="ok",
                    )
                )
                return GatewayResult(
                    task=task, output=cached_out, provider="cache", prompt_version=version, cache_hit=True,
                )

        # 5. Budget check + 80% global cap alert
        budget_ok, budget_reason = self._check_budget_and_alert()
        if not budget_ok:
            out = fallback_factory()
            await self._log_usage(
                AiUsageRecord(
                    business_id=context.business_id, task=task, provider="rule_fallback", model="rules",
                    prompt_version=version, tokens_in=0, tokens_out=0, cost_micro=0, latency_ms=0,
                    cache_hit=False, status=budget_reason or "budget_exceeded",
                )
            )
            return GatewayResult(
                task=task, output=out, provider="rule_fallback", prompt_version=version,
                degraded=True, degraded_reason=budget_reason,
            )

        order = self._route_order.get(task) or ["openai", "gemini", "claude"]
        schema_json = json.dumps(output_schema.model_json_schema())
        system_prompt = (
            f"{self._prompt_bodies.get(task, f'Perform task {task}.')} "
            f"{context.prompt_header()} "
            f"Respond ONLY with valid JSON matching this schema: {schema_json}"
        )

        # 6. Ordered routing with circuit breaker, 20 s timeout, and 1 JSON validation retry
        for provider_name in order:
            if provider_name not in self._enabled_providers:
                continue
            adapter = self._providers.get(provider_name)
            if adapter is None or self._cb.is_open(provider_name):
                continue

            prompt = redacted_text
            for attempt in range(2):
                start = time.perf_counter()
                try:
                    raw = await asyncio.wait_for(
                        adapter.complete_json(
                            system_prompt=system_prompt,
                            user_prompt=prompt,
                            timeout_seconds=self._s.ai_call_timeout_seconds,
                        ),
                        timeout=self._s.ai_call_timeout_seconds,
                    )
                    validated = output_schema.model_validate_json(raw.text)
                    latency_ms = int((time.perf_counter() - start) * 1000)
                    self._cb.record_success(provider_name)
                    if self._redis is not None:
                        await self._redis.set(ckey, validated.model_dump_json(), ex=self._s.ai_cache_ttl_seconds)
                    await self._log_usage(
                        AiUsageRecord(
                            business_id=context.business_id, task=task, provider=provider_name,
                            model=provider_name, prompt_version=version,
                            tokens_in=raw.tokens_in, tokens_out=raw.tokens_out,
                            cost_micro=raw.cost_micro, latency_ms=latency_ms,
                            cache_hit=False, status="ok",
                        )
                    )
                    return GatewayResult(
                        task=task, output=validated, provider=provider_name, prompt_version=version,
                        tokens_in=raw.tokens_in, tokens_out=raw.tokens_out,
                        cost_micro=raw.cost_micro, latency_ms=latency_ms,
                    )
                except (ValidationError, json.JSONDecodeError, ValueError) as exc:
                    latency_ms = int((time.perf_counter() - start) * 1000)
                    if attempt == 0:
                        prompt = f"{redacted_text}\nPrevious output failed validation: {exc}. Return valid JSON only."
                        continue
                    self._cb.record_failure(provider_name)
                    await self._log_usage(
                        AiUsageRecord(
                            business_id=context.business_id, task=task, provider=provider_name,
                            model=provider_name, prompt_version=version, tokens_in=0, tokens_out=0,
                            cost_micro=0, latency_ms=latency_ms, cache_hit=False, status="invalid_output",
                        )
                    )
                    break
                except Exception:  # noqa: BLE001
                    latency_ms = int((time.perf_counter() - start) * 1000)
                    self._cb.record_failure(provider_name)
                    await self._log_usage(
                        AiUsageRecord(
                            business_id=context.business_id, task=task, provider=provider_name,
                            model=provider_name, prompt_version=version, tokens_in=0, tokens_out=0,
                            cost_micro=0, latency_ms=latency_ms, cache_hit=False, status="provider_error",
                        )
                    )
                    break

        # 7. Safe rule-based fallback when no provider succeeds
        out = fallback_factory()
        await self._log_usage(
            AiUsageRecord(
                business_id=context.business_id, task=task, provider="rule_fallback", model="rules",
                prompt_version=version, tokens_in=0, tokens_out=0, cost_micro=0, latency_ms=0,
                cache_hit=False, status="fallback",
            )
        )
        return GatewayResult(
            task=task, output=out, provider="rule_fallback", prompt_version=version,
            degraded=True, degraded_reason="no_provider_available",
        )


def compute_provider_dashboard_stats(rows: list[dict[str, Any]]) -> dict[str, Any]:
    """Aggregate cost/day, failure rate, and avg latency per provider (zero PII)."""
    by_provider: dict[str, dict[str, Any]] = {}
    cost_by_task_day: dict[str, int] = {}
    total_cost = 0
    for r in rows:
        prov = str(r.get("provider", "unknown"))
        entry = by_provider.setdefault(prov, {"calls": 0, "errors": 0, "latency_sum": 0, "cost_micro": 0})
        entry["calls"] += 1
        if r.get("status") not in ("ok", "cache"):
            entry["errors"] += 1
        entry["latency_sum"] += int(r.get("latency_ms", 0))
        cost = int(r.get("cost_micro", 0))
        entry["cost_micro"] += cost
        total_cost += cost
        key = f"{r.get('day', 'today')}:{r.get('task', 'unknown')}"
        cost_by_task_day[key] = cost_by_task_day.get(key, 0) + cost

    providers_out = {
        p: {
            "calls": v["calls"],
            "failure_rate": round(v["errors"] / v["calls"], 4) if v["calls"] else 0.0,
            "avg_latency_ms": round(v["latency_sum"] / v["calls"], 1) if v["calls"] else 0.0,
            "cost_micro": v["cost_micro"],
        }
        for p, v in by_provider.items()
    }
    return {
        "total_cost_micro": total_cost,
        "by_provider": providers_out,
        "cost_by_task_day": cost_by_task_day,
    }
