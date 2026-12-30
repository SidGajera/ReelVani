"""Eval harness for the AI Gateway (50 gu/hi/mr/en fixture cases).

Prints accuracy, cost (micro-USD), and average latency per provider so provider choice
is decided by measured numbers instead of guesses.

Usage:
  apps/api/.venv/Scripts/python.exe scripts/ai_eval/run_eval.py
"""
from __future__ import annotations

import json
import sys
import time
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "apps" / "api"))

from app.ai.fallbacks import fallback_claim_check, fallback_clean_captions  # noqa: E402

FIXTURES_PATH = Path(__file__).resolve().parent / "fixtures.json"


def load_fixtures() -> list[dict[str, Any]]:
    data = json.loads(FIXTURES_PATH.read_text(encoding="utf-8"))
    if not isinstance(data, list):
        raise ValueError("fixtures.json must contain a JSON array")
    return data


def eval_rule_fallback(fixtures: list[dict[str, Any]]) -> dict[str, Any]:
    passed = 0
    total_ms = 0.0
    for case in fixtures:
        start = time.perf_counter()
        if case["task"] == "claim_check":
            res = fallback_claim_check(str(case["input"]))
            ok = res.result == case["expected"]
        else:
            res_clean = fallback_clean_captions(str(case["input"]))
            ok = str(case["expected_contains"]) in res_clean.cleaned_text
        total_ms += (time.perf_counter() - start) * 1000
        if ok:
            passed += 1
    total = len(fixtures)
    return {
        "provider": "rule_fallback",
        "cases": total,
        "accuracy_pct": round((passed / total) * 100.0, 1) if total else 0.0,
        "total_cost_micro": 0,
        "avg_latency_ms": round(total_ms / total, 3) if total else 0.0,
    }


def main() -> None:
    fixtures = load_fixtures()
    results = [eval_rule_fallback(fixtures)]
    print(f"{'provider':<16} {'cases':>6} {'accuracy%':>10} {'cost_micro':>12} {'avg_ms':>8}")
    print("-" * 58)
    for row in results:
        print(
            f"{row['provider']:<16} {row['cases']:>6} {row['accuracy_pct']:>10.1f} "
            f"{row['total_cost_micro']:>12} {row['avg_latency_ms']:>8.3f}"
        )


if __name__ == "__main__":
    main()
