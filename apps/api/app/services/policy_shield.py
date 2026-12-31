"""Step 10 Policy Shield (P1-15) and Zero-AI Face Lock pre-export checker.

Checks:
1. Music licence against active `music_tracks` rows.
2. Risky claims in captions/transcript (configurable rules file, LLM-free regex/keyword first pass).
3. Customer-blame language (matches product copy rule).
4. Face Lock: flags AI-generated visual assets, voice cloning, and TTS narration.

`warn` does NOT block export; `block` stops `POST /projects/{id}/generate` with 409.
Every run inserts a new `policy_checks` row so users can fix and re-check cleanly.
"""
from __future__ import annotations

import json
import re
import uuid
from dataclasses import dataclass
from datetime import UTC, datetime
from functools import lru_cache
from pathlib import Path
from typing import Any, Literal

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.errors import AppError
from app.db.compat import new_uuid7
from app.db.models.jobs import PolicyCheck
from app.db.models.media import MusicTrack, Project
from app.schemas.edl import EdlDocument

PolicyResult = Literal["clear", "warn", "block"]
FindingSeverity = Literal["warn", "block"]
FindingCategory = Literal["music_licence", "risky_claim", "customer_blame", "face_lock"]

DEFAULT_RULES_PATH = Path(__file__).resolve().parents[1] / "policy" / "rules.json"


@dataclass(frozen=True)
class CompiledPolicyRule:
    id: str
    category: FindingCategory
    severity: FindingSeverity
    title: str
    message: str
    suggestion: str
    requires_proof_flag: str | None
    patterns: tuple[re.Pattern[str], ...]


@lru_cache(maxsize=4)
def load_policy_rules(rules_path: str | None = None) -> tuple[CompiledPolicyRule, ...]:
    target = Path(rules_path) if rules_path else DEFAULT_RULES_PATH
    data = json.loads(target.read_text(encoding="utf-8"))
    compiled: list[CompiledPolicyRule] = []
    for raw in data.get("rules", []):
        pats = tuple(re.compile(p, re.IGNORECASE | re.UNICODE) for p in raw.get("patterns", []))
        compiled.append(
            CompiledPolicyRule(
                id=str(raw["id"]),
                category=raw["category"],
                severity=raw["severity"],
                title=str(raw["title"]),
                message=str(raw["message"]),
                suggestion=str(raw["suggestion"]),
                requires_proof_flag=raw.get("requires_proof_flag"),
                patterns=pats,
            )
        )
    return tuple(compiled)


def _extract_caption_text(edl: EdlDocument) -> str:
    return " ".join(w.text.strip() for w in edl.captions.words if w.text.strip())


def evaluate_text_rules(
    text: str,
    *,
    has_organic_proof: bool = False,
    rules: tuple[CompiledPolicyRule, ...] | None = None,
) -> list[dict[str, Any]]:
    """Run LLM-free keyword/regex rules over captions and transcript text."""
    cleaned = text.strip()
    if not cleaned:
        return []
    active_rules = rules if rules is not None else load_policy_rules()
    findings: list[dict[str, Any]] = []
    proof_flags = {"has_organic_proof": has_organic_proof}

    for rule in active_rules:
        if rule.requires_proof_flag and proof_flags.get(rule.requires_proof_flag, False):
            continue
        matched_snippet: str | None = None
        for pat in rule.patterns:
            m = pat.search(cleaned)
            if m is not None:
                matched_snippet = m.group(0)
                break
        if matched_snippet is not None:
            findings.append(
                {
                    "code": rule.id,
                    "category": rule.category,
                    "severity": rule.severity,
                    "title": rule.title,
                    "message": rule.message,
                    "suggestion": rule.suggestion,
                    "matched_text": matched_snippet,
                }
            )
    return findings


def evaluate_face_lock(edl: EdlDocument) -> list[dict[str, Any]]:
    """Verify no AI-generated faces, cloned voices, or unconfirmed TTS narration enter export."""
    findings: list[dict[str, Any]] = []

    for clip in edl.video_clips:
        if clip.ai_generated or clip.source_origin == "ai_generated":
            findings.append(
                {
                    "code": "face_lock_ai_visual",
                    "category": "face_lock",
                    "severity": "block",
                    "title": "AI-generated visual detected",
                    "message": "Only real footage you recorded or imported is allowed. Remove AI-generated clips to export.",
                    "suggestion": f"Replace clip '{clip.id}' with original camera footage.",
                    "matched_text": clip.id,
                }
            )

    if edl.audio.voice_clone_detected:
        findings.append(
            {
                "code": "face_lock_voice_clone",
                "category": "face_lock",
                "severity": "block",
                "title": "Cloned voice is not allowed",
                "message": "Zero-AI Face Lock never allows cloned voices in exports.",
                "suggestion": "Switch back to your recorded audio or remove the voiceover track.",
                "matched_text": "voice_clone_detected",
            }
        )

    if edl.audio.voiceover_source == "tts":
        if edl.audio.tts_user_confirmed:
            findings.append(
                {
                    "code": "face_lock_tts_narration",
                    "category": "face_lock",
                    "severity": "warn",
                    "title": "AI narration voiceover enabled",
                    "message": "Narration TTS is allowed because you confirmed it. It is labeled as narration, never a cloned voice.",
                    "suggestion": "Optional: record your own voice for stronger customer trust.",
                    "matched_text": "tts",
                }
            )
        else:
            findings.append(
                {
                    "code": "face_lock_tts_unconfirmed",
                    "category": "face_lock",
                    "severity": "block",
                    "title": "Confirm TTS narration before export",
                    "message": "Text-to-speech narration needs your explicit confirmation under Zero-AI Face Lock.",
                    "suggestion": "Confirm narration use or replace it with your recorded voiceover.",
                    "matched_text": "tts",
                }
            )
    return findings


async def evaluate_music_licence(
    db: AsyncSession,
    *,
    edl: EdlDocument,
    music_licence_id: str | None = None,
) -> list[dict[str, Any]]:
    """Check selected music against the active licensed `music_tracks` table."""
    if edl.audio.music_asset_id is None and not music_licence_id:
        return []

    if music_licence_id:
        by_licence = (
            await db.scalars(
                select(MusicTrack).where(
                    MusicTrack.licence_id == music_licence_id.strip(),
                    MusicTrack.active.is_(True),
                )
            )
        ).first()
        if by_licence is not None:
            return []

    if edl.audio.music_asset_id is not None:
        by_id = (
            await db.scalars(
                select(MusicTrack).where(
                    MusicTrack.id == edl.audio.music_asset_id,
                    MusicTrack.active.is_(True),
                )
            )
        ).first()
        if by_id is not None and by_id.licence_id.strip():
            return []

    return [
        {
            "code": "music_licence_missing",
            "category": "music_licence",
            "severity": "warn",
            "title": "Music track is not verified",
            "message": "This background music was not found in the licensed library. Export can continue, or you can switch to a licensed track.",
            "suggestion": "Pick a track from GET /music-tracks so your reel stays safe from copyright mutes.",
            "matched_text": str(edl.audio.music_asset_id or music_licence_id),
        }
    ]


def compute_overall_result(findings: list[dict[str, Any]]) -> PolicyResult:
    if any(f.get("severity") == "block" for f in findings):
        return "block"
    if any(f.get("severity") == "warn" for f in findings):
        return "warn"
    return "clear"


async def run_and_store_policy_check(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    project_id: uuid.UUID,
    transcript_text: str | None = None,
    has_organic_proof: bool = False,
    music_licence_id: str | None = None,
    rules_path: str | None = None,
    now: datetime | None = None,
) -> PolicyCheck:
    """Run all Policy Shield checks on a project's EDL and persist a `policy_checks` row."""
    ts = now or datetime.now(UTC)
    project = (
        await db.scalars(
            select(Project).where(
                Project.id == project_id,
                Project.business_id == business_id,
                Project.deleted_at.is_(None),
            )
        )
    ).first()
    if project is None:
        raise AppError(404, "project_not_found", "Project not found.")

    edl = EdlDocument.model_validate(project.edl_json or {})
    combined_text = " ".join(
        part for part in (_extract_caption_text(edl), (transcript_text or "").strip()) if part
    )
    rules = load_policy_rules(rules_path)

    findings: list[dict[str, Any]] = []
    findings.extend(await evaluate_music_licence(db, edl=edl, music_licence_id=music_licence_id))
    findings.extend(evaluate_text_rules(combined_text, has_organic_proof=has_organic_proof, rules=rules))
    findings.extend(evaluate_face_lock(edl))

    result = compute_overall_result(findings)
    row = PolicyCheck(
        id=new_uuid7(),
        business_id=business_id,
        project_id=project_id,
        result=result,
        findings_json=findings,
        created_at=ts,
        updated_at=ts,
    )
    db.add(row)
    await db.commit()
    return row


async def get_latest_policy_check(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    project_id: uuid.UUID,
) -> PolicyCheck:
    row = (
        await db.scalars(
            select(PolicyCheck)
            .where(
                PolicyCheck.business_id == business_id,
                PolicyCheck.project_id == project_id,
            )
            .order_by(PolicyCheck.created_at.desc())
            .limit(1)
        )
    ).first()
    if row is None:
        raise AppError(404, "policy_check_not_found", "No Policy Shield check has been run yet.")
    return row
