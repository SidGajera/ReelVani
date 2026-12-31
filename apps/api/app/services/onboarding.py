"""Onboarding data service: personal profile, multi-business CRUD, and brand memory."""
from __future__ import annotations

import uuid
from datetime import UTC, datetime

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.errors import AppError
from app.db.compat import new_uuid7
from app.db.models.business import BrandMemory, Business, BusinessMember
from app.db.models.jobs import OutboxEvent
from app.db.models.user import User
from app.db.tenant_scope import set_business_context
from app.schemas.onboarding import (
    BrandMemoryItem,
    BusinessCreateBody,
    BusinessUpdateBody,
    ProfileUpdateBody,
)
from app.services.brand_tint import default_brand_memory_rows, pick_wcag_aa_brand_tint


def _utcnow() -> datetime:
    return datetime.now(UTC)


async def update_profile(
    db: AsyncSession,
    *,
    user: User,
    body: ProfileUpdateBody,
    request_id: str,
    now: datetime | None = None,
) -> User:
    ts = now or _utcnow()
    new_email = str(body.email).strip().lower() if body.email else None

    if new_email and new_email != (user.email or "").lower():
        existing = (
            await db.scalars(
                select(User).where(func.lower(User.email) == new_email, User.id != user.id)
            )
        ).first()
        if existing is not None:
            raise AppError(409, "email_already_used", "That email is already linked to another account.")
        user.email = new_email
        user.email_verified_at = None
        db.add(
            OutboxEvent(
                id=new_uuid7(),
                business_id=None,
                topic="auth.email.verify",
                payload_json={
                    "user_id": str(user.id),
                    "email": new_email,
                    "request_id": request_id,
                },
                status="pending",
                created_at=ts,
                updated_at=ts,
            )
        )
    elif new_email is None and body.email is None:
        user.email = None
        user.email_verified_at = None

    user.first_name = body.first_name
    user.last_name = body.last_name or None
    if body.language is not None:
        user.language = body.language
    user.updated_at = ts
    await db.commit()
    return user


async def list_businesses_for_user(
    db: AsyncSession,
    *,
    user_id: uuid.UUID,
) -> list[tuple[Business, str]]:
    stmt = (
        select(Business, BusinessMember.role)
        .join(BusinessMember, BusinessMember.business_id == Business.id)
        .where(BusinessMember.user_id == user_id, Business.deleted_at.is_(None))
        .order_by(Business.created_at.asc())
        .limit(50)
    )
    rows = (await db.execute(stmt)).all()
    return [(row[0], str(row[1])) for row in rows]


async def create_business(
    db: AsyncSession,
    *,
    user: User,
    body: BusinessCreateBody,
    now: datetime | None = None,
) -> Business:
    ts = now or _utcnow()
    biz_id = new_uuid7()
    await set_business_context(db, biz_id)

    tint = (
        pick_wcag_aa_brand_tint(body.brand_tint_hex)
        if body.brand_tint_hex
        else None
    )
    business = Business(
        id=biz_id,
        owner_user_id=user.id,
        name=body.name,
        category=body.category,
        language_default=body.language_default,
        address_line1=body.address_line1,
        address_line2=body.address_line2,
        city=body.city,
        state=body.state,
        pincode=body.pincode,
        country=body.country.upper(),
        phone_e164=body.phone_e164,
        description=body.description,
        brand_tint_hex=tint,
        ai_assist_enabled=body.ai_assist_enabled,
        created_at=ts,
        updated_at=ts,
    )
    db.add(business)
    await db.flush()
    db.add(
        BusinessMember(
            business_id=biz_id,
            user_id=user.id,
            role="owner",
            created_at=ts,
            updated_at=ts,
        )
    )
    for key, value_json, locked in default_brand_memory_rows(body.category):
        db.add(
            BrandMemory(
                id=new_uuid7(),
                business_id=biz_id,
                key=key,
                value_json=value_json,
                locked=locked,
                source="user",
                created_at=ts,
                updated_at=ts,
            )
        )
    await db.commit()
    return business


async def get_owned_business(
    db: AsyncSession,
    *,
    user_id: uuid.UUID,
    business_id: uuid.UUID,
) -> tuple[Business, str]:
    member = (
        await db.scalars(
            select(BusinessMember).where(
                BusinessMember.business_id == business_id,
                BusinessMember.user_id == user_id,
            )
        )
    ).first()
    if member is None:
        raise AppError(404, "business_not_found", "Business not found.")
    await set_business_context(db, business_id)
    business = (
        await db.scalars(
            select(Business).where(Business.id == business_id, Business.deleted_at.is_(None))
        )
    ).first()
    if business is None:
        raise AppError(404, "business_not_found", "Business not found.")
    return business, member.role


async def update_business(
    db: AsyncSession,
    *,
    user_id: uuid.UUID,
    business_id: uuid.UUID,
    body: BusinessUpdateBody,
    now: datetime | None = None,
) -> tuple[Business, str]:
    ts = now or _utcnow()
    business, role = await get_owned_business(db, user_id=user_id, business_id=business_id)
    data = body.model_dump(exclude_unset=True)
    if "brand_tint_hex" in data and data["brand_tint_hex"] is not None:
        data["brand_tint_hex"] = pick_wcag_aa_brand_tint(data["brand_tint_hex"])
    if "country" in data and data["country"] is not None:
        data["country"] = str(data["country"]).upper()
    for field_name, val in data.items():
        setattr(business, field_name, val)
    business.updated_at = ts
    await db.commit()
    return business, role


async def archive_business(
    db: AsyncSession,
    *,
    user_id: uuid.UUID,
    business_id: uuid.UUID,
    now: datetime | None = None,
) -> None:
    ts = now or _utcnow()
    business, _role = await get_owned_business(db, user_id=user_id, business_id=business_id)
    business.deleted_at = ts
    business.updated_at = ts
    await db.commit()


async def list_brand_memory(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
) -> list[BrandMemory]:
    stmt = (
        select(BrandMemory)
        .where(BrandMemory.business_id == business_id)
        .order_by(BrandMemory.key.asc())
        .limit(50)
    )
    return list((await db.scalars(stmt)).all())


async def upsert_brand_memory(
    db: AsyncSession,
    *,
    business_id: uuid.UUID,
    items: list[BrandMemoryItem],
    now: datetime | None = None,
) -> list[BrandMemory]:
    ts = now or _utcnow()
    existing_rows = await list_brand_memory(db, business_id=business_id)
    by_key = {row.key: row for row in existing_rows}

    for item in items:
        row = by_key.get(item.key)
        if row is None:
            row = BrandMemory(
                id=new_uuid7(),
                business_id=business_id,
                key=item.key,
                value_json=item.value_json,
                locked=item.locked,
                source=item.source,
                created_at=ts,
                updated_at=ts,
            )
            db.add(row)
            by_key[item.key] = row
        else:
            row.value_json = item.value_json
            row.locked = item.locked
            row.source = item.source
            row.updated_at = ts

    await db.commit()
    return sorted(by_key.values(), key=lambda r: r.key)
