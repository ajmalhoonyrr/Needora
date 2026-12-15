import uuid

from sqlalchemy import JSON, Boolean, ForeignKey, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base, IdMixin, TimeMixin


class ServiceCategory(IdMixin, TimeMixin, Base):
    __tablename__ = "service_categories"

    slug: Mapped[str] = mapped_column(String(60), unique=True)
    name: Mapped[str] = mapped_column(String(80))
    name_ur: Mapped[str | None] = mapped_column(String(80))
    description: Mapped[str] = mapped_column(Text, default="")
    icon_key: Mapped[str] = mapped_column(String(40), default="")
    synonyms: Mapped[list] = mapped_column(JSON, default=list)
    risk_tags: Mapped[list] = mapped_column(JSON, default=list)
    safety_note: Mapped[str | None] = mapped_column(Text)
    visit_fee: Mapped[int] = mapped_column(Integer, default=500)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)
    sort_order: Mapped[int] = mapped_column(Integer, default=0)
    # admin catalogue extras (intake questions, safety rules, document checklist, price guide)
    questions: Mapped[list] = mapped_column(JSON, default=list)
    safety_rules: Mapped[list] = mapped_column(JSON, default=list)
    checklist: Mapped[list] = mapped_column(JSON, default=list)
    min_price: Mapped[int | None] = mapped_column(Integer)
    max_price: Mapped[int | None] = mapped_column(Integer)
    price_unit: Mapped[str | None] = mapped_column(String(30))

    subcategories: Mapped[list["ServiceSubcategory"]] = relationship(
        back_populates="category", order_by="ServiceSubcategory.sort_order", lazy="selectin"
    )


class ServiceSubcategory(IdMixin, Base):
    __tablename__ = "service_subcategories"

    category_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("service_categories.id"), index=True)
    slug: Mapped[str] = mapped_column(String(80))
    name: Mapped[str] = mapped_column(String(100))
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)
    sort_order: Mapped[int] = mapped_column(Integer, default=0)

    category: Mapped[ServiceCategory] = relationship(back_populates="subcategories")


class ServiceZone(IdMixin, Base):
    """City areas the platform currently serves (admin catalogue > areas)."""

    __tablename__ = "service_zones"

    city: Mapped[str] = mapped_column(String(60))
    name: Mapped[str] = mapped_column(String(80))
    latitude: Mapped[float | None] = mapped_column()
    longitude: Mapped[float | None] = mapped_column()
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)
