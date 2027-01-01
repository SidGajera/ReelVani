"""Step 6b AI Gateway & admin panel tests using fake providers and fakeredis."""
from __future__ import annotations

import json
import uuid
from datetime import UTC, datetime
from pathlib import Path
from typing import Any

import fakeredis.aioredis
import pytest
from fastapi.testclient import TestClient

from app.ai.circuit_breaker import CircuitBreaker
from app.ai.fallbacks import fallback_claim_check, fallback_clean_captions
from app.ai.gateway import AiGateway, AiUsageRecord
from app.ai.providers import RawLlmResponse, mask_api_key
from app.ai.redaction import assert_no_media_bytes_to_llm, assert_zero_ai_face_lock, redact_pii_text
from app.ai.schemas import BusinessAiContext, ClaimCheckOutput, CleanCaptionsOutput
from app.core.config import Settings
from app.db.models.billing_ai_audit import AiProviderSetting, AiRoute, AuditLog
from app.db.models.user import AdminUser
from app.db.session import get_admin_async_db, get_async_db
from app.main import app


class _FakeProvider:
    def __init__(self, name: str, responses: list[RawLlmResponse | Exception]) -> None:
        self.name = name
        self._responses = list(responses)
        self.prompts: list[str] = []

    async def complete_json(
        self,
        *,
        system_prompt: str,
        user_prompt: str,
        timeout_seconds: float,
    ) -> RawLlmResponse:
        _ = (system_prompt, timeout_seconds)
        self.prompts.append(user_prompt)
        nxt = self._responses.pop(0)
        if isinstance(nxt, Exception):
            raise nxt
        return nxt


def _ctx(*, ai_assist_enabled: bool = True) -> BusinessAiContext:
    return BusinessAiContext(
        business_id="biz-1",
        description="Fresh stone-ground flour mill",
        category="Flour mill",
        language="gu",
        tone="warm",
        locked_rules=["Never blame customers"],
        ai_assist_enabled=ai_assist_enabled,
    )


def _settings(**overrides: Any) -> Settings:
    base = {
        "app_env": "test",
        "database_url": "postgresql+asyncpg://reelvani_app@127.0.0.1:5432/reelvani_test",
        "jwt_secret": "test-secret-key-at-least-32-chars-long-0001",
        "csrf_secret": "test-csrf-secret-at-least-32-chars-long-0001",
        "openai_api_key": "sk-test-secret-value-1234",
        "gemini_api_key": "",
        "anthropic_api_key": "sk-ant-test-9876",
    }
    base.update(overrides)
    return Settings(**base)


def test_pii_redaction_face_lock_and_key_masking() -> None:
    redacted = redact_pii_text("Call +91 98765 43210 or email shop@example.com today")
    assert "98765" not in redacted
    assert "shop@example.com" not in redacted
    assert "[PHONE]" in redacted and "[EMAIL]" in redacted

    with pytest.raises(ValueError, match="forbidden"):
        assert_no_media_bytes_to_llm(b"mp4-binary")
    with pytest.raises(ValueError, match="Zero-AI Face Lock"):
        assert_zero_ai_face_lock(voice_clone_requested=True)

    assert mask_api_key("sk-test-secret-value-1234") == (True, "1234")
    assert mask_api_key("") == (False, None)


def test_circuit_breaker_opens_after_5_failures_and_recovers() -> None:
    cb = CircuitBreaker(failure_threshold=5, window_seconds=60.0, recovery_seconds=60.0)
    for i in range(4):
        assert cb.record_failure("openai", now=100.0 + i) is False
        assert cb.is_open("openai", now=100.0 + i) is False
    assert cb.record_failure("openai", now=105.0) is True
    assert cb.is_open("openai", now=120.0) is True
    # Half-open retry allowed after 60 s recovery window.
    assert cb.is_open("openai", now=166.0) is False


@pytest.mark.asyncio
async def test_fallback_order_invalid_json_retry_and_cache_hit() -> None:
    fake_redis = fakeredis.aioredis.FakeRedis(decode_responses=True)
    usage: list[AiUsageRecord] = []

    async def _sink(rec: AiUsageRecord) -> None:
        usage.append(rec)

    p1 = _FakeProvider("openai", [RuntimeError("boom")])
    p2 = _FakeProvider(
        "gemini",
        [
            RawLlmResponse(text="not-valid-json"),
            RawLlmResponse(
                text=json.dumps({"cleaned_text": "Fresh flour daily", "removed_fillers": 1}),
                tokens_in=50,
                tokens_out=20,
                cost_micro=100,
            ),
        ],
    )
    gw = AiGateway(
        providers={"openai": p1, "gemini": p2},
        redis_client=fake_redis,
        usage_sink=_sink,
        settings=_settings(),
        route_order={"clean_captions": ["openai", "gemini"]},
    )

    res1 = await gw.run_text_task(
        task="clean_captions",
        raw_text="um fresh flour daily call +919876543210",
        context=_ctx(),
        output_schema=CleanCaptionsOutput,
        fallback_factory=lambda: fallback_clean_captions("um fresh flour daily"),
    )
    assert res1.provider == "gemini"
    assert res1.output.cleaned_text == "Fresh flour daily"
    assert res1.cache_hit is False
    # Redacted PII before calling LLM and retried once with validation error.
    assert "9876543210" not in p2.prompts[0]
    assert "Previous output failed validation" in p2.prompts[1]

    # Second identical call hits Redis cache at zero cost.
    res2 = await gw.run_text_task(
        task="clean_captions",
        raw_text="um fresh flour daily call +919876543210",
        context=_ctx(),
        output_schema=CleanCaptionsOutput,
        fallback_factory=lambda: fallback_clean_captions("um fresh flour daily"),
    )
    assert res2.provider == "cache"
    assert res2.cache_hit is True
    assert res2.cost_micro == 0
    await fake_redis.aclose()


@pytest.mark.asyncio
async def test_budget_exceeded_alert_ai_assist_off_and_kill_switch() -> None:
    p = _FakeProvider("openai", [])
    gw_budget = AiGateway(
        providers={"openai": p},
        settings=_settings(ai_global_monthly_cap_micro=1000, ai_business_daily_budget_micro=500),
        global_monthly_spent_micro=850,
        business_daily_spent_micro=600,
    )
    r_budget = await gw_budget.run_text_task(
        task="claim_check",
        raw_text="This oil is a 100% cure.",
        context=_ctx(),
        output_schema=ClaimCheckOutput,
        fallback_factory=lambda: fallback_claim_check("This oil is a 100% cure."),
    )
    assert r_budget.degraded is True
    assert r_budget.provider == "rule_fallback"
    assert r_budget.output.result == "block"
    assert any("80pct" in a for a in gw_budget.alerts)

    gw_off = AiGateway(providers={"openai": p}, settings=_settings())
    r_off = await gw_off.run_text_task(
        task="claim_check",
        raw_text="Fresh flour.",
        context=_ctx(ai_assist_enabled=False),
        output_schema=ClaimCheckOutput,
        fallback_factory=lambda: fallback_claim_check("Fresh flour."),
    )
    assert r_off.degraded_reason == "ai_assist_disabled"

    gw_kill = AiGateway(providers={"openai": p}, settings=_settings(ai_global_enabled=False))
    r_kill = await gw_kill.run_text_task(
        task="claim_check",
        raw_text="Fresh flour.",
        context=_ctx(),
        output_schema=ClaimCheckOutput,
        fallback_factory=lambda: fallback_claim_check("Fresh flour."),
    )
    assert r_kill.degraded_reason == "global_kill_switch"


def test_admin_ai_panel_masks_keys_enforces_csrf_and_audits() -> None:
    class _Scalars:
        def __init__(self, items: list[Any]) -> None:
            self._items = items

        def first(self) -> Any:
            return self._items[0] if self._items else None

        def all(self) -> list[Any]:
            return list(self._items)

    class _FakeAdminDb:
        def __init__(self, admin: AdminUser) -> None:
            self.admins = [admin]
            self.providers: list[AiProviderSetting] = []
            self.routes: list[AiRoute] = []
            self.audits: list[AuditLog] = []

        def add(self, obj: Any) -> None:
            if isinstance(obj, AiProviderSetting):
                self.providers.append(obj)
            elif isinstance(obj, AiRoute):
                self.routes.append(obj)
            elif isinstance(obj, AuditLog):
                self.audits.append(obj)

        async def commit(self) -> None:
            pass

        async def scalars(self, stmt: Any) -> _Scalars:
            entity = stmt.column_descriptions[0]["entity"]
            if entity is AdminUser:
                return _Scalars(self.admins)
            if entity is AiProviderSetting:
                return _Scalars(self.providers)
            if entity is AiRoute:
                return _Scalars(self.routes)
            return _Scalars([])

    now = datetime.now(UTC)
    admin = AdminUser(
        id=uuid.uuid4(),
        user_id=uuid.uuid4(),
        role="owner",
        mfa_enabled=True,
        created_at=now,
        updated_at=now,
    )
    db = _FakeAdminDb(admin)

    async def _override_db():
        yield db

    app.dependency_overrides[get_async_db] = _override_db
    app.dependency_overrides[get_admin_async_db] = _override_db
    try:
        client = TestClient(app)
        base_headers = {"X-Admin-User-Id": str(admin.user_id)}

        # Missing CSRF rejected on admin writes
        bad_csrf = client.put("/admin/ai/providers/openai", headers=base_headers, json={"enabled": True})
        assert bad_csrf.status_code == 403

        # Valid CSRF updates provider and writes audit_log
        client.cookies.set("admin_csrf", "tok-123")
        ok = client.put(
            "/admin/ai/providers/openai",
            headers={**base_headers, "X-CSRF-Token": "tok-123"},
            json={"enabled": True},
        )
        assert ok.status_code == 200
        assert ok.json()["key_set"] is False or len(str(ok.json()["key_last4"])) == 4
        assert "sk-test-secret" not in ok.text
        assert len(db.audits) == 1

        # Route with no enabled provider shows rule-based fallback warning
        rt = client.put(
            "/admin/ai/routes/hook_suggest",
            headers={**base_headers, "X-CSRF-Token": "tok-123"},
            json={"provider_order": ["gemini"], "enabled": True, "max_cost_micro_per_call": 500},
        )
        assert rt.status_code == 200
        assert rt.json()["warning"] == "rule-based fallback will be used"
    finally:
        app.dependency_overrides.clear()


def test_eval_harness_has_50_fixtures() -> None:
    fixtures_path = Path(__file__).resolve().parents[3] / "scripts" / "ai_eval" / "fixtures.json"
    data = json.loads(fixtures_path.read_text(encoding="utf-8"))
    assert len(data) == 50
    langs = {c["language"] for c in data}
    assert langs == {"gu", "hi", "mr", "en"}
