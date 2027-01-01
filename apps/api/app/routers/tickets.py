"""Customer Help and Support endpoints (/v1/tickets and /tickets alias).

Rules:
- Ticket context carries metadata only (app version, device, last job id), NEVER media.
- Customers strictly see only their own tickets (404 on others).
- `is_internal=True` admin notes are NEVER returned to customers.
- New ticket computes `first_reply_due_at` from section SLA goal.
- Customer reply moves `waiting_on_user` back to `open`.
- Resolve asks for a 1 to 5 rating.
"""
from __future__ import annotations

import uuid
from datetime import UTC, datetime, timedelta
from typing import Literal

from fastapi import APIRouter, Depends, Query, Request, Response
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.errors import AppError
from app.db.compat import new_uuid7
from app.db.models.admin_support import Ticket, TicketMessage, TicketSection
from app.db.models.user import User
from app.db.session import get_async_db
from app.deps.auth import get_current_user
from app.services.idempotency import (
    build_scope_key,
    check_idempotency,
    hash_request_body,
    store_idempotency,
)

router = APIRouter(prefix="/tickets", tags=["tickets"])


class TicketSectionResponse(BaseModel):
    code: str
    label: str
    first_reply_goal_minutes: int


class TicketSectionsListResponse(BaseModel):
    items: list[TicketSectionResponse]


class TicketContextMeta(BaseModel):
    model_config = ConfigDict(extra="forbid")

    app_version: str | None = Field(default=None, max_length=32)
    device: str | None = Field(default=None, max_length=120)
    last_job_id: str | None = Field(default=None, max_length=64)


class TicketCreateBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    section_code: str = Field(..., min_length=1, max_length=32)
    subject: str = Field(..., min_length=3, max_length=160)
    message: str = Field(..., min_length=3, max_length=4000)
    priority: Literal["low", "normal", "high", "urgent"] = "normal"
    business_id: uuid.UUID | None = None
    whatsapp_notify_allowed: bool = False
    context: TicketContextMeta = Field(default_factory=TicketContextMeta)


class TicketReplyBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    body: str = Field(..., min_length=1, max_length=4000)


class TicketRateBody(BaseModel):
    model_config = ConfigDict(extra="forbid")

    rating: int = Field(..., ge=1, le=5)
    comment: str | None = Field(default=None, max_length=400)


class TicketMessagePublic(BaseModel):
    id: uuid.UUID
    sender_type: str
    body: str
    created_at: datetime


class TicketSummaryResponse(BaseModel):
    id: uuid.UUID
    section_code: str
    subject: str
    status: str
    priority: str
    first_reply_due_at: datetime
    customer_unread: bool
    rating: int | None = None
    created_at: datetime
    updated_at: datetime


class TicketDetailResponse(TicketSummaryResponse):
    context: dict[str, object]
    messages: list[TicketMessagePublic]


class TicketListResponse(BaseModel):
    items: list[TicketSummaryResponse]


def _utcnow() -> datetime:
    return datetime.now(UTC)


@router.get("/sections", response_model=TicketSectionsListResponse)
async def list_ticket_sections(
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> TicketSectionsListResponse:
    rows = list(
        (
            await db.scalars(
                select(TicketSection).where(TicketSection.active.is_(True)).order_by(TicketSection.code.asc())
            )
        ).all()
    )
    return TicketSectionsListResponse(
        items=[
            TicketSectionResponse(
                code=r.code,
                label=r.label,
                first_reply_goal_minutes=r.first_reply_goal_minutes,
            )
            for r in rows
        ]
    )


@router.post("", response_model=TicketSummaryResponse, status_code=201)
async def create_ticket(
    body: TicketCreateBody,
    request: Request,
    response: Response,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> TicketSummaryResponse:
    idem_header = request.headers.get("Idempotency-Key", "").strip()
    scope_key = ""
    req_hash = ""
    if idem_header:
        scope_key = build_scope_key(str(user.id), "POST", "/tickets", idem_header)
        req_hash = hash_request_body(body.model_dump(mode="json"))
        cached = await check_idempotency(db, scope_key=scope_key, request_hash=req_hash)
        if cached is not None:
            response.status_code = cached[0]
            return TicketSummaryResponse.model_validate(cached[1])

    section = (
        await db.scalars(
            select(TicketSection).where(TicketSection.code == body.section_code.strip())
        )
    ).first()
    goal_minutes = section.first_reply_goal_minutes if section is not None else 240
    ts = _utcnow()
    ctx_payload = body.context.model_dump(mode="json", exclude_none=True)
    ctx_payload["request_id"] = getattr(request.state, "request_id", "-")
    ticket = Ticket(
        id=new_uuid7(),
        user_id=user.id,
        target_business_id=body.business_id,
        section_code=body.section_code.strip(),
        subject=body.subject.strip(),
        status="open",
        priority=body.priority,
        context_json=ctx_payload,
        first_reply_due_at=ts + timedelta(minutes=goal_minutes),
        customer_unread=False,
        whatsapp_notify_allowed=body.whatsapp_notify_allowed,
        created_at=ts,
        updated_at=ts,
    )
    msg = TicketMessage(
        id=new_uuid7(),
        ticket_id=ticket.id,
        sender_type="customer",
        sender_id=user.id,
        body=body.message.strip(),
        is_internal=False,
        created_at=ts,
        updated_at=ts,
    )
    db.add(ticket)
    await db.flush()
    db.add(msg)
    await db.commit()

    out = TicketSummaryResponse(
        id=ticket.id,
        section_code=ticket.section_code,
        subject=ticket.subject,
        status=ticket.status,
        priority=ticket.priority,
        first_reply_due_at=ticket.first_reply_due_at,
        customer_unread=ticket.customer_unread,
        rating=ticket.rating,
        created_at=ticket.created_at,
        updated_at=ticket.updated_at,
    )
    if idem_header:
        await store_idempotency(
            db,
            scope_key=scope_key,
            request_hash=req_hash,
            status_code=201,
            response_json=out.model_dump(mode="json"),
        )
    return out


@router.get("", response_model=TicketListResponse)
async def list_my_tickets(
    limit: int = Query(default=20, ge=1, le=50),
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> TicketListResponse:
    rows = list(
        (
            await db.scalars(
                select(Ticket)
                .where(Ticket.user_id == user.id)
                .order_by(Ticket.updated_at.desc())
                .limit(limit)
            )
        ).all()
    )
    return TicketListResponse(
        items=[
            TicketSummaryResponse(
                id=t.id,
                section_code=t.section_code,
                subject=t.subject,
                status=t.status,
                priority=t.priority,
                first_reply_due_at=t.first_reply_due_at,
                customer_unread=t.customer_unread,
                rating=t.rating,
                created_at=t.created_at,
                updated_at=t.updated_at,
            )
            for t in rows
        ]
    )


@router.get("/{ticket_id}", response_model=TicketDetailResponse)
async def get_my_ticket(
    ticket_id: uuid.UUID,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> TicketDetailResponse:
    ticket = (
        await db.scalars(select(Ticket).where(Ticket.id == ticket_id, Ticket.user_id == user.id))
    ).first()
    if ticket is None:
        raise AppError(404, "ticket_not_found", "Ticket not found.")
    # Strictly exclude is_internal=True notes from customer responses.
    msgs = list(
        (
            await db.scalars(
                select(TicketMessage)
                .where(
                    TicketMessage.ticket_id == ticket.id,
                    TicketMessage.is_internal.is_(False),
                )
                .order_by(TicketMessage.created_at.asc())
            )
        ).all()
    )
    if ticket.customer_unread:
        ticket.customer_unread = False
        await db.commit()
    return TicketDetailResponse(
        id=ticket.id,
        section_code=ticket.section_code,
        subject=ticket.subject,
        status=ticket.status,
        priority=ticket.priority,
        first_reply_due_at=ticket.first_reply_due_at,
        customer_unread=ticket.customer_unread,
        rating=ticket.rating,
        created_at=ticket.created_at,
        updated_at=ticket.updated_at,
        context=ticket.context_json or {},
        messages=[
            TicketMessagePublic(
                id=m.id,
                sender_type=m.sender_type,
                body=m.body,
                created_at=m.created_at,
            )
            for m in msgs
        ],
    )


@router.post("/{ticket_id}/replies", response_model=TicketMessagePublic, status_code=201)
async def reply_to_my_ticket(
    ticket_id: uuid.UUID,
    body: TicketReplyBody,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> TicketMessagePublic:
    ticket = (
        await db.scalars(select(Ticket).where(Ticket.id == ticket_id, Ticket.user_id == user.id))
    ).first()
    if ticket is None:
        raise AppError(404, "ticket_not_found", "Ticket not found.")
    ts = _utcnow()
    msg = TicketMessage(
        id=new_uuid7(),
        ticket_id=ticket.id,
        sender_type="customer",
        sender_id=user.id,
        body=body.body.strip(),
        is_internal=False,
        created_at=ts,
        updated_at=ts,
    )
    # Customer reply moves waiting_on_user back to open.
    if ticket.status == "waiting_on_user":
        ticket.status = "open"
    ticket.updated_at = ts
    db.add(msg)
    await db.commit()
    return TicketMessagePublic(
        id=msg.id,
        sender_type=msg.sender_type,
        body=msg.body,
        created_at=msg.created_at,
    )


@router.post("/{ticket_id}/rate", response_model=TicketSummaryResponse)
async def rate_resolved_ticket(
    ticket_id: uuid.UUID,
    body: TicketRateBody,
    user: User = Depends(get_current_user),  # noqa: B008
    db: AsyncSession = Depends(get_async_db),  # noqa: B008
) -> TicketSummaryResponse:
    ticket = (
        await db.scalars(select(Ticket).where(Ticket.id == ticket_id, Ticket.user_id == user.id))
    ).first()
    if ticket is None:
        raise AppError(404, "ticket_not_found", "Ticket not found.")
    if ticket.status not in ("resolved", "closed"):
        raise AppError(409, "ticket_not_resolved", "You can rate a ticket once it is resolved.")
    ticket.rating = body.rating
    ticket.rating_comment = body.comment
    ticket.updated_at = _utcnow()
    await db.commit()
    return TicketSummaryResponse(
        id=ticket.id,
        section_code=ticket.section_code,
        subject=ticket.subject,
        status=ticket.status,
        priority=ticket.priority,
        first_reply_due_at=ticket.first_reply_due_at,
        customer_unread=ticket.customer_unread,
        rating=ticket.rating,
        created_at=ticket.created_at,
        updated_at=ticket.updated_at,
    )
