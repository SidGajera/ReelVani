from sqlalchemy import JSON, Enum, ForeignKey, String
from sqlalchemy.orm import Mapped, mapped_column

from .base import PK, Base, IdMixin


class Brand(IdMixin, Base):
    __tablename__ = "brands"
    tenant_id: Mapped[int] = mapped_column(PK, ForeignKey("tenants.id"), index=True, nullable=False)
    business_name: Mapped[str] = mapped_column(String(80), nullable=False)
    language: Mapped[str] = mapped_column(Enum("gu", "hi", "mr", "en", name="lang"), default="gu", server_default="gu", nullable=False)
    tone: Mapped[str] = mapped_column(String(40), default="warm", server_default="warm", nullable=False)
    brand_tint: Mapped[str | None] = mapped_column(String(7), nullable=True)
    rules: Mapped[list] = mapped_column(JSON, default=list, nullable=False)  # e.g. ["Never blame customers"]
    logo_asset_id: Mapped[int | None] = mapped_column(PK, ForeignKey("media_assets.id"), nullable=True)
