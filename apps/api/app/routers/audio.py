"""Step 8 audio, captions SRT, licensed music library, and TTS endpoints."""
from __future__ import annotations

import uuid

from fastapi import APIRouter, Depends, Response
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.ai.schemas import LanguageCode
from app.ai.tts_provider import generate_narration_tts
from app.core.errors import AppError
from app.db.models.media import MusicTrack
from app.db.session import get_async_db
from app.deps.auth import BusinessContext, get_current_business
from app.services.audio import (
    check_music_upload_policy,
    export_captions_to_srt,
    font_family_for_burn_in,
)
from app.services.editor import get_project_edl

router = APIRouter(tags=["audio"])


class MusicTrackItem(BaseModel):
    id: uuid.UUID
    title: str
    mood: str
    duration_ms: int
    bpm: int | None = None
    licence_id: str
    storage_key: str


class MusicPolicyCheckBody(BaseModel):
    model_config = ConfigDict(extra="forbid")
    licence_id: str | None = Field(default=None, max_length=120)


class MusicPolicyCheckResponse(BaseModel):
    result: str
    allowed: bool
    code: str
    message: str


class TtsRequestBody(BaseModel):
    model_config = ConfigDict(extra="forbid")
    text: str = Field(..., min_length=1, max_length=2000)
    language: LanguageCode = "gu"
    user_confirmed_narration: bool = False
    voice_clone_requested: bool = False


class TtsResponseBody(BaseModel):
    label: str
    audio_storage_key: str
    duration_ms: int
    provider: str


@router.get(
    "/projects/{project_id}/captions.srt",
    response_class=Response,
    summary="Export timed EDL captions as UTF-8 SubRip (.srt)",
)
async def get_captions_srt(
    project_id: uuid.UUID,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> Response:
    _proj, edl = await get_project_edl(ctx.db, business_id=ctx.business_id, project_id=project_id)
    srt_text = export_captions_to_srt(edl.captions.words)
    burn_font = font_family_for_burn_in(edl.captions.language)
    return Response(
        content=srt_text,
        media_type="text/plain; charset=utf-8",
        headers={
            "Content-Disposition": f'attachment; filename="captions-{project_id}.srt"',
            "X-Caption-Font": burn_font,
        },
    )


@router.get(
    "/music-tracks",
    response_model=list[MusicTrackItem],
    summary="List licensed background music tracks (only verified licence_id rows)",
)
async def list_music_tracks(
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> list[MusicTrackItem]:
    rows = (
        await db.scalars(
            select(MusicTrack)
            .where(MusicTrack.active.is_(True))
            .order_by(MusicTrack.title.asc())
            .limit(50)
        )
    ).all()
    return [
        MusicTrackItem(
            id=r.id,
            title=r.title,
            mood=r.mood,
            duration_ms=r.duration_ms,
            bpm=r.bpm,
            licence_id=r.licence_id,
            storage_key=r.storage_key,
        )
        for r in rows
    ]


@router.post(
    "/music/policy-check",
    response_model=MusicPolicyCheckResponse,
    summary="Policy Shield check warning when uploaded music lacks a licence ID",
)
async def post_music_policy_check(body: MusicPolicyCheckBody) -> MusicPolicyCheckResponse:
    res = check_music_upload_policy(body.licence_id)
    return MusicPolicyCheckResponse(**res)


@router.post(
    "/projects/{project_id}/voiceover/tts",
    response_model=TtsResponseBody,
    summary="Generate standard AI narration (explicit opt-in; Zero-AI Face Lock blocks cloning)",
)
async def post_voiceover_tts(
    project_id: uuid.UUID,
    body: TtsRequestBody,
    _ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> TtsResponseBody:
    _ = project_id
    try:
        out = await generate_narration_tts(
            text=body.text,
            language=body.language,
            user_confirmed_narration=body.user_confirmed_narration,
            voice_clone_requested=body.voice_clone_requested,
        )
    except ValueError as exc:
        raise AppError(422, "face_lock_blocked", str(exc)) from exc
    return TtsResponseBody(
        label=out.label,
        audio_storage_key=out.audio_storage_key,
        duration_ms=out.duration_ms,
        provider=out.provider,
    )
