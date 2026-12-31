"""Step 10 tests: Policy Shield (P1-15) and Face Lock across Gujarati, Hindi, and English."""
from __future__ import annotations

import json
import uuid
from datetime import UTC, datetime, timedelta
from pathlib import Path
from typing import Any

import pytest
from fastapi.testclient import TestClient

from app.core.security import create_access_token
from app.db.models.billing_ai_audit import AuditLog, Plan, Subscription, UsageEvent
from app.db.models.business import Business, BusinessMember
from app.db.models.jobs import OutboxEvent, PolicyCheck, RenderJob, RenderOutput
from app.db.models.media import MusicTrack, Project
from app.db.models.user import User
from app.db.session import get_async_db
from app.main import app
from app.schemas.edl import AudioTrack, CaptionWord, EdlDocument, VideoClipItem
from app.services.policy_shield import (
    evaluate_face_lock,
    evaluate_text_rules,
    load_policy_rules,
)


def test_rules_have_zero_em_dashes_and_are_configurable(tmp_path: Path) -> None:
    rules = load_policy_rules()
    assert len(rules) >= 5
    for rule in rules:
        assert "\u2014" not in rule.title
        assert "\u2014" not in rule.message
        assert "\u2014" not in rule.suggestion

    custom_file = tmp_path / "custom_rules.json"
    custom_file.write_text(
        json.dumps(
            {
                "version": "1.0",
                "rules": [
                    {
                        "id": "custom_claim",
                        "category": "risky_claim",
                        "severity": "warn",
                        "title": "Custom rule hit",
                        "message": "Review this phrase.",
                        "suggestion": "Rephrase plainly.",
                        "patterns": ["magic\\s+powder"],
                    }
                ],
            }
        ),
        encoding="utf-8",
    )
    custom_rules = load_policy_rules(str(custom_file))
    hits = evaluate_text_rules("Try our magic powder today", rules=custom_rules)
    assert len(hits) == 1 and hits[0]["code"] == "custom_claim"


@pytest.mark.parametrize(
    ("text", "expected_code", "expected_severity"),
    [
        # Severe disease cure claims -> block (EN / HI / GU)
        ("This oil cures cancer fast", "health_cure_severe", "block"),
        ("यह तेल कैंसर ठीक करता है", "health_cure_severe", "block"),
        ("આ તેલ કેન્સર મટાડે છે", "health_cure_severe", "block"),
        # General cure claims -> warn (EN / HI / GU)
        ("It is a miracle cure for tired mornings", "health_cure_general", "warn"),
        ("यह चमत्कारी इलाज है", "health_cure_general", "warn"),
        ("આ ચમત્કારી ઈલાજ છે", "health_cure_general", "warn"),
        # Guaranteed results -> warn (EN / HI / GU)
        ("Enjoy 100% guaranteed results in one week", "guaranteed_result", "warn"),
        ("100% गारंटी के साथ पक्का नतीजा", "guaranteed_result", "warn"),
        ("100% ગેરંટી સાથે પાક્કું પરિણામ", "guaranteed_result", "warn"),
        # Unproven organic claims -> warn (EN / HI / GU)
        ("Fresh 100% organic wheat flour", "unproven_organic_claim", "warn"),
        ("ताजा 100% ऑर्गेनिक आटा", "unproven_organic_claim", "warn"),
        ("તાજો 100% ઓર્ગેનિક લોટ", "unproven_organic_claim", "warn"),
        # Customer-blame copy -> warn (EN / HI / GU)
        ("It broke because it was your fault", "customer_blame", "warn"),
        ("यह आपकी गलती है हमारी गलती नहीं", "customer_blame", "warn"),
        ("આ તમારી ભૂલ છે તમે બગાડ્યું", "customer_blame", "warn"),
    ],
)
def test_text_rules_multilingual_gu_hi_en(
    text: str,
    expected_code: str,
    expected_severity: str,
) -> None:
    findings = evaluate_text_rules(text, has_organic_proof=False)
    matched = [f for f in findings if f["code"] == expected_code]
    assert matched, f"Expected {expected_code} for text={text!r}, got {findings}"
    assert matched[0]["severity"] == expected_severity


def test_organic_proof_clears_unproven_organic_warning() -> None:
    assert evaluate_text_rules("100% organic wheat", has_organic_proof=True) == []
    assert evaluate_text_rules("Fresh stone-ground flour", has_organic_proof=False) == []


def test_face_lock_flags_ai_visuals_cloning_and_tts() -> None:
    aid = uuid.uuid4()
    edl_ai = EdlDocument(
        video_clips=[VideoClipItem(id="c1", source_asset_id=aid, in_ms=0, out_ms=2000, ai_generated=True)]
    )
    f_ai = evaluate_face_lock(edl_ai)
    assert any(f["code"] == "face_lock_ai_visual" and f["severity"] == "block" for f in f_ai)

    edl_clone = EdlDocument(audio=AudioTrack(voice_clone_detected=True))
    f_clone = evaluate_face_lock(edl_clone)
    assert any(f["code"] == "face_lock_voice_clone" and f["severity"] == "block" for f in f_clone)

    edl_tts_unconfirmed = EdlDocument(audio=AudioTrack(voiceover_source="tts", tts_user_confirmed=False))
    f_unconf = evaluate_face_lock(edl_tts_unconfirmed)
    assert any(f["code"] == "face_lock_tts_unconfirmed" and f["severity"] == "block" for f in f_unconf)

    edl_tts_ok = EdlDocument(audio=AudioTrack(voiceover_source="tts", tts_user_confirmed=True))
    f_ok = evaluate_face_lock(edl_tts_ok)
    assert any(f["code"] == "face_lock_tts_narration" and f["severity"] == "warn" for f in f_ok)
    assert all(f["severity"] != "block" for f in f_ok)


class _Scalars:
    def __init__(self, items: list[Any]) -> None:
        self._items = items

    def first(self) -> Any:
        return self._items[0] if self._items else None

    def all(self) -> list[Any]:
        return list(self._items)


class _Result:
    def __init__(self, rows: list[tuple[Any, ...]]) -> None:
        self._rows = rows

    def first(self) -> tuple[Any, ...] | None:
        return self._rows[0] if self._rows else None


class _FakePolicyDb:
    def __init__(self) -> None:
        self.users: list[User] = []
        self.businesses: list[Business] = []
        self.members: list[BusinessMember] = []
        self.projects: list[Project] = []
        self.music_tracks: list[MusicTrack] = []
        self.policy_checks: list[PolicyCheck] = []
        self.plans: list[Plan] = []
        self.subscriptions: list[Subscription] = []
        self.usage_events: list[UsageEvent] = []
        self.jobs: list[RenderJob] = []
        self.outputs: list[RenderOutput] = []
        self.outbox: list[OutboxEvent] = []
        self.audit: list[AuditLog] = []

    def add(self, obj: Any) -> None:
        bucket_map = {
            User: self.users,
            Business: self.businesses,
            BusinessMember: self.members,
            Project: self.projects,
            MusicTrack: self.music_tracks,
            PolicyCheck: self.policy_checks,
            Plan: self.plans,
            Subscription: self.subscriptions,
            UsageEvent: self.usage_events,
            RenderJob: self.jobs,
            RenderOutput: self.outputs,
            OutboxEvent: self.outbox,
            AuditLog: self.audit,
        }
        for cls, bucket in bucket_map.items():
            if isinstance(obj, cls):
                bucket.append(obj)
                return

    async def flush(self) -> None:
        pass

    async def commit(self) -> None:
        pass

    async def execute(self, _stmt: Any, _params: dict[str, Any] | None = None) -> _Result:
        return _Result([])

    async def scalar(self, _stmt: Any) -> int:
        return 0

    async def scalars(self, stmt: Any) -> _Scalars:
        entity = stmt.column_descriptions[0]["entity"]
        table_map = {
            User: self.users,
            BusinessMember: self.members,
            Business: self.businesses,
            Project: self.projects,
            MusicTrack: self.music_tracks,
            PolicyCheck: self.policy_checks,
            RenderJob: self.jobs,
            RenderOutput: self.outputs,
        }
        if entity not in table_map:
            if getattr(entity, "key", None) == "id":
                return _Scalars([b.id for b in self.businesses])
            return _Scalars([])
        rows = list(table_map[entity])
        for crit in getattr(stmt, "_where_criteria", ()):
            op_name = getattr(getattr(crit, "operator", None), "__name__", "")
            left = getattr(crit, "left", None)
            right = getattr(crit, "right", None)
            col = getattr(left, "name", None)
            if not col:
                continue
            if op_name == "eq" and hasattr(right, "value"):
                rows = [r for r in rows if getattr(r, col) == right.value]
            elif op_name == "is_" and "IS NULL" in str(crit).upper():
                rows = [r for r in rows if getattr(r, col) is None]
            elif op_name == "is_" and "IS TRUE" in str(crit).upper():
                rows = [r for r in rows if getattr(r, col) is True]
        if entity is PolicyCheck:
            rows.sort(key=lambda r: r.created_at, reverse=True)
        return _Scalars(rows)


def test_policy_check_music_licence_warn_vs_block_and_recheck_unblocks_generate() -> None:
    db = _FakePolicyDb()
    t0 = datetime.now(UTC) - timedelta(minutes=2)
    user = User(id=uuid.uuid4(), phone_e164="+919800004444", language="gu", status="active", created_at=t0, updated_at=t0)
    biz_id = uuid.uuid4()
    biz = Business(id=biz_id, owner_user_id=user.id, name="Kesar Kitchen", category="home_kitchen", language_default="gu", created_at=t0, updated_at=t0)
    licensed_track = MusicTrack(
        id=uuid.uuid4(),
        title="Morning Flute",
        mood="calm",
        duration_ms=60_000,
        bpm=92,
        licence_id="LIC-2026-FLUTE",
        storage_key="music/flute.mp3",
        active=True,
        created_at=t0,
        updated_at=t0,
    )
    proj = Project(
        id=uuid.uuid4(),
        business_id=biz_id,
        title="Oil Reel",
        status="draft",
        edl_json=EdlDocument(
            captions={"language": "en", "words": [CaptionWord(text="Cures", start_ms=0, end_ms=500), CaptionWord(text="cancer", start_ms=500, end_ms=1000)]},  # type: ignore[arg-type]
            audio=AudioTrack(music_asset_id=uuid.uuid4()),  # unknown music ID -> warn
        ).model_dump(mode="json"),
        edl_version=1,
        created_at=t0,
        updated_at=t0,
    )
    db.users.append(user)
    db.businesses.append(biz)
    db.members.append(BusinessMember(business_id=biz_id, user_id=user.id, role="owner", created_at=t0, updated_at=t0))
    db.music_tracks.append(licensed_track)
    db.projects.append(proj)

    token = create_access_token(str(user.id))
    headers = {"Authorization": f"Bearer {token}", "X-Business-Id": str(biz_id)}

    async def _override_db() -> Any:
        yield db

    app.dependency_overrides[get_async_db] = _override_db
    try:
        client = TestClient(app)

        # 1. Severe cure claim -> block, music missing -> warn.
        r1 = client.post(f"/projects/{proj.id}/policy-check", headers=headers, json={})
        assert r1.status_code == 200, r1.text
        b1 = r1.json()
        assert b1["result"] == "block" and b1["blocks_export"] is True
        codes1 = {f["code"] for f in b1["findings"]}
        assert "health_cure_severe" in codes1
        assert "music_licence_missing" in codes1
        assert len(db.policy_checks) == 1

        # Generate is blocked (409).
        g_blocked = client.post(f"/projects/{proj.id}/generate", headers=headers, json={"idempotency_key": "ps-block-001"})
        assert g_blocked.status_code == 409
        assert g_blocked.json()["code"] == "policy_shield_blocked"

        # 2. User fixes caption, keeps unknown music -> warn (does NOT block Generate!).
        proj.edl_json = EdlDocument(
            captions={"language": "gu", "words": [CaptionWord(text="તાજું", start_ms=0, end_ms=500)]},  # type: ignore[arg-type]
            audio=AudioTrack(music_asset_id=uuid.uuid4()),
        ).model_dump(mode="json")
        r2 = client.post(f"/projects/{proj.id}/policy-check", headers=headers, json={})
        assert r2.status_code == 200
        b2 = r2.json()
        assert b2["result"] == "warn" and b2["blocks_export"] is False
        assert len(db.policy_checks) == 2

        g_warn = client.post(f"/projects/{proj.id}/generate", headers=headers, json={"idempotency_key": "ps-warn-002"})
        assert g_warn.status_code == 202

        # 3. User picks licensed music track -> clear!
        proj.edl_json = EdlDocument(
            captions={"language": "gu", "words": [CaptionWord(text="તાજું", start_ms=0, end_ms=500)]},  # type: ignore[arg-type]
            audio=AudioTrack(music_asset_id=licensed_track.id),
        ).model_dump(mode="json")
        r3 = client.post(f"/projects/{proj.id}/policy-check", headers=headers, json={})
        assert r3.status_code == 200
        assert r3.json()["result"] == "clear" and r3.json()["findings"] == []

        # GET returns latest saved row.
        rg = client.get(f"/projects/{proj.id}/policy-check", headers=headers)
        assert rg.status_code == 200
        assert rg.json()["id"] == r3.json()["id"]
    finally:
        app.dependency_overrides.clear()
