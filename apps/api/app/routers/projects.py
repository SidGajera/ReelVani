"""Step 7 non-destructive EDL editor and analysis endpoints."""
from __future__ import annotations

import uuid

from fastapi import APIRouter, Depends, Query, Request, Response

from app.ai.gateway import AiGateway
from app.ai.schemas import BusinessAiContext
from app.deps.auth import BusinessContext, get_current_business
from app.schemas.edl import (
    AnalyzeRequestBody,
    AnalyzeResponse,
    EdlStateResponse,
    EdlUpdateBody,
    InstructionPreviewResponse,
    ProjectCreateBody,
    ProjectListItem,
    ProjectListResponse,
    ProjectResponse,
    SuggestionsResponse,
    TypedInstructionBody,
)
from app.services.editor import (
    apply_project_suggestion,
    create_project,
    enqueue_project_analysis,
    get_project_edl,
    get_project_suggestions,
    list_projects,
    preview_typed_instruction,
    save_project_edl,
)

router = APIRouter(prefix="/projects", tags=["editor"])


def get_ai_gateway() -> AiGateway:
    return AiGateway()


@router.get(
    "",
    response_model=ProjectListResponse,
    summary="List recent projects for the active business (Your Studio P1-23, ETag supported)",
)
async def get_projects(
    request: Request,
    response: Response,
    limit: int = Query(default=20, ge=1, le=50),
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> ProjectListResponse | Response:
    from app.core.http_cache import compute_etag, etag_matches

    rows = await list_projects(ctx.db, business_id=ctx.business_id, limit=limit)
    payload = ProjectListResponse(
        items=[
            ProjectListItem(
                project_id=r.id,
                title=r.title,
                status=r.status,
                edl_version=r.edl_version,
                updated_at=r.updated_at.isoformat(),
            )
            for r in rows
        ]
    )
    etag = compute_etag(payload.model_dump_json().encode("utf-8"))
    if etag_matches(request.headers.get("If-None-Match"), etag):
        return Response(status_code=304, headers={"ETag": etag, "Cache-Control": "no-store"})
    response.headers["ETag"] = etag
    return payload


@router.post(
    "",
    response_model=ProjectResponse,
    status_code=201,
    summary="Create a draft video project with optional initial EDL JSON",
)
async def post_create_project(
    body: ProjectCreateBody,
    request: Request,
    response: Response,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> ProjectResponse:
    from app.services.idempotency import (
        build_scope_key,
        check_idempotency,
        hash_request_body,
        store_idempotency,
    )

    idem_header = request.headers.get("Idempotency-Key", "").strip()
    if idem_header:
        scope_key = build_scope_key(str(ctx.business_id), "POST", "/projects", idem_header)
        req_hash = hash_request_body(body.model_dump(mode="json"))
        cached = await check_idempotency(ctx.db, scope_key=scope_key, request_hash=req_hash)
        if cached is not None:
            response.status_code = cached[0]
            return ProjectResponse.model_validate(cached[1])
    proj, edl = await create_project(
        ctx.db,
        business_id=ctx.business_id,
        title=body.title,
        edl=body.edl,
    )
    out = ProjectResponse(
        project_id=proj.id,
        business_id=proj.business_id,
        title=proj.title,
        status=proj.status,
        edl_version=proj.edl_version,
        edl=edl,
    )
    if idem_header:
        await store_idempotency(
            ctx.db,
            scope_key=scope_key,
            request_hash=req_hash,
            status_code=201,
            response_json=out.model_dump(mode="json"),
        )
    return out


@router.get("/{project_id}/edl", response_model=EdlStateResponse, summary="Get project EDL JSON")
async def get_edl(
    project_id: uuid.UUID,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> EdlStateResponse:
    proj, edl = await get_project_edl(ctx.db, business_id=ctx.business_id, project_id=project_id)
    return EdlStateResponse(project_id=proj.id, edl_version=proj.edl_version, edl=edl)


@router.put(
    "/{project_id}/edl",
    response_model=EdlStateResponse,
    summary="Save non-destructive EDL JSON with optimistic locking (edl_version)",
)
async def put_edl(
    project_id: uuid.UUID,
    body: EdlUpdateBody,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> EdlStateResponse:
    proj, edl = await save_project_edl(
        ctx.db,
        business_id=ctx.business_id,
        project_id=project_id,
        expected_version=body.expected_edl_version,
        edl=body.edl,
    )
    return EdlStateResponse(project_id=proj.id, edl_version=proj.edl_version, edl=edl)


@router.post(
    "/{project_id}/analyze",
    response_model=AnalyzeResponse,
    status_code=202,
    summary="Queue Whisper transcription + dead-air/jump-cut/punch-in/hook analysis",
)
async def post_analyze(
    project_id: uuid.UUID,
    body: AnalyzeRequestBody,
    request: Request,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> AnalyzeResponse:
    rid = getattr(request.state, "request_id", "-")
    job = await enqueue_project_analysis(
        ctx.db,
        business_id=ctx.business_id,
        project_id=project_id,
        language=body.language,
        include_hook_check=body.include_hook_check,
        request_id=rid,
    )
    return AnalyzeResponse(project_id=project_id, job_id=job.id, status="queued")


@router.get(
    "/{project_id}/suggestions",
    response_model=SuggestionsResponse,
    summary="Get analysis suggestions and P1-16 hook check result",
)
async def get_suggestions(
    project_id: uuid.UUID,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> SuggestionsResponse:
    hook_score, hook_fix, items = await get_project_suggestions(
        ctx.db,
        business_id=ctx.business_id,
        project_id=project_id,
    )
    return SuggestionsResponse(
        project_id=project_id,
        hook_score=hook_score,
        hook_fix=hook_fix,
        items=items,
    )


@router.post(
    "/{project_id}/instructions/preview",
    response_model=InstructionPreviewResponse,
    summary="Convert typed edit instruction to a previewable suggestion (approve before apply)",
)
async def post_instruction_preview(
    project_id: uuid.UUID,
    body: TypedInstructionBody,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
    gateway: AiGateway = Depends(get_ai_gateway),  # noqa: B008
) -> InstructionPreviewResponse:
    ai_ctx = BusinessAiContext(business_id=str(ctx.business_id), locked_rules=["Never blame customers"])
    suggestion, degraded, reason = await preview_typed_instruction(
        ctx.db,
        business_id=ctx.business_id,
        project_id=project_id,
        instruction=body.instruction,
        context=ai_ctx,
        gateway=gateway,
    )
    return InstructionPreviewResponse(
        suggestion=suggestion,
        degraded=degraded,
        degraded_reason=reason,
    )


@router.post(
    "/{project_id}/suggestions/{suggestion_id}/apply",
    response_model=EdlStateResponse,
    summary="Apply an approved suggestion onto the EDL without touching source media",
)
async def post_apply_suggestion(
    project_id: uuid.UUID,
    suggestion_id: str,
    ctx: BusinessContext = Depends(get_current_business),  # noqa: B008
) -> EdlStateResponse:
    proj, edl = await apply_project_suggestion(
        ctx.db,
        business_id=ctx.business_id,
        project_id=project_id,
        suggestion_id=suggestion_id,
    )
    return EdlStateResponse(project_id=proj.id, edl_version=proj.edl_version, edl=edl)
