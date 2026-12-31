"""Step 10 Policy Shield (P1-15) and Face Lock pre-export endpoints."""
from __future__ import annotations

import uuid
from datetime import datetime
from typing import Literal

from fastapi import APIRouter, Depends
from pydantic import BaseModel, ConfigDict, Field

from app.deps.auth import BusinessContext, get_current_business
from app.services.policy_shield import get_latest_policy_check, run_and_store_policy_check

router = APIRouter(prefix="/projects", tags=["policy"])


class PolicyFindingResponse(BaseModel):
    code: str
    category: Literal["music_licence", "risky_claim", "customer_blame", "face_lock"]
    severity: Literal["warn", "block"]
    title: str
    message: str
    suggestion: str
    matched_text: str | None = None


class PolicyCheckRequestBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    transcript_text: str | None = Field(default=None, max_length=10_000)
    has_organic_proof: bool = False
    music_licence_id: str | None = Field(default=None, max_length=120)


class PolicyCheckResponse(BaseModel):
    id: uuid.UUID
    project_id: uuid.UUID
    result: Literal["clear", "warn", "block"]
    blocks_export: bool
    findings: list[PolicyFindingResponse]
    reassurance: str = "Nothing posts without your approval. Easy undo anytime."
    checked_at: datetime


def _to_response(row: object) -> PolicyCheckResponse:
    from app.db.models.jobs import PolicyCheck

    assert isinstance(row, PolicyCheck)
    findings = [PolicyFindingResponse(**f) for f in (row.findings_json or [])]
    return PolicyCheckResponse(
        id=row.id,
        project_id=row.project_id,
        result=row.result,  # type: ignore[arg-type]
        blocks_export=(row.result == "block"),
        findings=findings,
        checked_at=row.created_at,
    )


@router.post(
    "/{project_id}/policy-check",
    response_model=PolicyCheckResponse,
    summary="Run Policy Shield (music licence, risky claims, blame copy, Face Lock) and save row",
)
async def post_policy_check(
    project_id: uuid.UUID,
    body: PolicyCheckRequestBody,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> PolicyCheckResponse:
    row = await run_and_store_policy_check(
        ctx.db,
        business_id=ctx.business_id,
        project_id=project_id,
        transcript_text=body.transcript_text,
        has_organic_proof=body.has_organic_proof,
        music_licence_id=body.music_licence_id,
    )
    return _to_response(row)


@router.get(
    "/{project_id}/policy-check",
    response_model=PolicyCheckResponse,
    summary="Get the latest saved Policy Shield check for a project",
)
async def get_policy_check(
    project_id: uuid.UUID,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> PolicyCheckResponse:
    row = await get_latest_policy_check(
        ctx.db,
        business_id=ctx.business_id,
        project_id=project_id,
    )
    return _to_response(row)
