import uuid
from datetime import date, datetime

from sqlalchemy import JSON, Boolean, Date, DateTime, Float, ForeignKey, Integer, String, Text, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base, IdMixin, TimeMixin, utcnow
from app.db.models.users import Profile


class ProfessionalProfile(IdMixin, TimeMixin, Base):
    __tablename__ = "professional_profiles"

    user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("profiles.id"), unique=True)
    public_name: Mapped[str] = mapped_column(String(120))
    bio: Mapped[str] = mapped_column(Text, default="")
    experience_years: Mapped[int] = mapped_column(Integer, default=0)
    city: Mapped[str | None] = mapped_column(String(60))
    vehicle: Mapped[str | None] = mapped_column(String(60))
    verification_status: Mapped[str] = mapped_column(String(20), default="DRAFT", index=True)
    review_reason: Mapped[str | None] = mapped_column(String(300))
    reviewed_by: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("profiles.id"))
    submitted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    approved_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    is_online: Mapped[bool] = mapped_column(Boolean, default=False)
    working_hours: Mapped[dict] = mapped_column(JSON, default=dict)
    max_concurrent_jobs: Mapped[int] = mapped_column(Integer, default=2)
    base_latitude: Mapped[float | None] = mapped_column(Float)
    base_longitude: Mapped[float | None] = mapped_column(Float)
    live_latitude: Mapped[float | None] = mapped_column(Float)
    live_longitude: Mapped[float | None] = mapped_column(Float)
    live_updated_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    payout_method: Mapped[dict] = mapped_column(JSON, default=dict)
    sub_skills: Mapped[list] = mapped_column(JSON, default=list)
    equipment: Mapped[list] = mapped_column(JSON, default=list)
    # checked against the CNIC photo, only staff and the pro himself see them
    cnic_number: Mapped[str | None] = mapped_column(String(15))
    date_of_birth: Mapped[date | None] = mapped_column(Date)
    asked_visit_fee: Mapped[int | None] = mapped_column(Integer)
    hourly_rate: Mapped[int | None] = mapped_column(Integer)

    rating_avg: Mapped[float] = mapped_column(Float, default=0)
    rating_count: Mapped[int] = mapped_column(Integer, default=0)
    jobs_completed: Mapped[int] = mapped_column(Integer, default=0)
    jobs_cancelled: Mapped[int] = mapped_column(Integer, default=0)
    leads_received: Mapped[int] = mapped_column(Integer, default=0)
    leads_answered: Mapped[int] = mapped_column(Integer, default=0)
    trust_score: Mapped[int] = mapped_column(Integer, default=50)

    user: Mapped[Profile] = relationship(foreign_keys=[user_id], lazy="joined")
    skills: Mapped[list["ProfessionalSkill"]] = relationship(back_populates="professional", lazy="selectin")
    areas: Mapped[list["ProfessionalServiceArea"]] = relationship(back_populates="professional", lazy="selectin")


class ProfessionalSkill(IdMixin, Base):
    __tablename__ = "professional_skills"
    __table_args__ = (UniqueConstraint("professional_id", "category_id"),)

    professional_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("professional_profiles.id"), index=True)
    category_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("service_categories.id"), index=True)
    subcategory_ids: Mapped[list] = mapped_column(JSON, default=list)
    skill_status: Mapped[str] = mapped_column(String(20), default="PENDING")

    professional: Mapped[ProfessionalProfile] = relationship(back_populates="skills")


class ProfessionalServiceArea(IdMixin, Base):
    __tablename__ = "professional_service_areas"

    professional_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("professional_profiles.id"), index=True)
    city: Mapped[str] = mapped_column(String(60))
    area_name: Mapped[str] = mapped_column(String(80))
    latitude: Mapped[float | None] = mapped_column(Float)
    longitude: Mapped[float | None] = mapped_column(Float)
    radius_km: Mapped[float] = mapped_column(Float, default=10)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)

    professional: Mapped[ProfessionalProfile] = relationship(back_populates="areas")


class ProfessionalDocument(IdMixin, Base):
    __tablename__ = "professional_documents"

    professional_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("professional_profiles.id"), index=True)
    document_type: Mapped[str] = mapped_column(String(30))
    storage_path: Mapped[str] = mapped_column(String(300))
    review_status: Mapped[str] = mapped_column(String(20), default="PENDING")
    review_note: Mapped[str | None] = mapped_column(String(300))
    expires_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow)


class PortfolioItem(IdMixin, Base):
    __tablename__ = "portfolio_items"

    professional_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("professional_profiles.id"), index=True)
    storage_path: Mapped[str] = mapped_column(String(300))
    caption: Mapped[str | None] = mapped_column(String(120))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow)
