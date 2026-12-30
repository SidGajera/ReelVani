"""WCAG AA brand tint helper and category-based default brand memory seeds."""
from __future__ import annotations

import re
from typing import Any

_HEX_RE = re.compile(r"^#[0-9a-fA-F]{6}$")
DEFAULT_SAFE_TINT = "#059669"  # green accent fallback with strong contrast on light surfaces

# Category chip labels matching onboarding P1-01 / W1-01.
CATEGORY_PRESETS: dict[str, dict[str, Any]] = {
    "Farm fresh": {
        "tone": {"value": "warm", "description": "Fresh, trustworthy, direct from farm to kitchen"},
        "caption_style": {"preset": "clean_bottom", "weight": "semibold", "highlight": "brand_tint"},
    },
    "Home kitchen": {
        "tone": {"value": "friendly", "description": "Homely, welcoming, speaks like family"},
        "caption_style": {"preset": "warm_pill", "weight": "semibold", "highlight": "brand_tint"},
    },
    "Flour mill": {
        "tone": {"value": "professional", "description": "Pure, honest, highlights freshly milled quality"},
        "caption_style": {"preset": "crisp_card", "weight": "bold", "highlight": "brand_tint"},
    },
    "Cold-pressed oil": {
        "tone": {"value": "warm", "description": "Calm, purity-focused, highlights wood-pressed process"},
        "caption_style": {"preset": "clean_bottom", "weight": "semibold", "highlight": "brand_tint"},
    },
    "Wholesale grain": {
        "tone": {"value": "professional", "description": "Clear, dependable, crisp pricing and bulk clarity"},
        "caption_style": {"preset": "crisp_card", "weight": "bold", "highlight": "brand_tint"},
    },
}

DEFAULT_LOCKED_RULES: tuple[tuple[str, dict[str, Any], bool], ...] = (
    ("rule_never_blame_customers", {"text": "Never blame customers"}, True),
)


def _channel_to_linear(c: int) -> float:
    s = c / 255.0
    return s / 12.92 if s <= 0.03928 else ((s + 0.055) / 1.055) ** 2.4


def relative_luminance(hex_color: str) -> float:
    if not _HEX_RE.match(hex_color):
        raise ValueError(f"Invalid hex color: {hex_color}")
    r = int(hex_color[1:3], 16)
    g = int(hex_color[3:5], 16)
    b = int(hex_color[5:7], 16)
    return 0.2126 * _channel_to_linear(r) + 0.7152 * _channel_to_linear(g) + 0.0722 * _channel_to_linear(b)


def contrast_ratio(hex_a: str, hex_b: str) -> float:
    lum_a = relative_luminance(hex_a)
    lum_b = relative_luminance(hex_b)
    lighter = max(lum_a, lum_b)
    darker = min(lum_a, lum_b)
    return (lighter + 0.05) / (darker + 0.05)


def pick_wcag_aa_brand_tint(dominant_hex: str, *, background_hex: str = "#FFFFFF", min_ratio: float = 4.5) -> str:
    """Return dominant_hex darkened if needed so contrast against background meets WCAG AA (4.5:1)."""
    candidate = dominant_hex.strip()
    if not _HEX_RE.match(candidate):
        return DEFAULT_SAFE_TINT
    candidate = candidate.upper()
    if contrast_ratio(candidate, background_hex) >= min_ratio:
        return candidate

    r = int(candidate[1:3], 16)
    g = int(candidate[3:5], 16)
    b = int(candidate[5:7], 16)
    # Iteratively darken in small steps until contrast passes WCAG AA.
    for step in range(1, 20):
        factor = 1.0 - (step * 0.05)
        adj = f"#{max(0, int(r * factor)):02X}{max(0, int(g * factor)):02X}{max(0, int(b * factor)):02X}"
        if contrast_ratio(adj, background_hex) >= min_ratio:
            return adj
    return DEFAULT_SAFE_TINT


def default_brand_memory_rows(category: str | None) -> list[tuple[str, dict[str, Any], bool]]:
    """Build default (key, value_json, locked) rows seeded on business creation."""
    preset = CATEGORY_PRESETS.get(category or "") or {
        "tone": {"value": "warm", "description": "Welcoming, clear, and respectful"},
        "caption_style": {"preset": "clean_bottom", "weight": "semibold", "highlight": "brand_tint"},
    }
    rows: list[tuple[str, dict[str, Any], bool]] = [
        ("tone", preset["tone"], False),
        ("caption_style", preset["caption_style"], False),
    ]
    rows.extend(DEFAULT_LOCKED_RULES)
    return rows
