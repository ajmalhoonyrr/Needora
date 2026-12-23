import uuid
from datetime import datetime

from sqlalchemy import JSON, Boolean, DateTime, Float, ForeignKey, Index, Integer, String, Text, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base, IdMixin, TimeMixin, utcnow
from app.db.models.catalog import ServiceCategory
from app.db.models.users import Profile


class Job(IdMixin, TimeMixin, Base):
    __tablename__ = "jobs"
    __table_args__ = (
        Index("ix_jobs_customer_created", "customer_id", "created_at"),
        Index("ix_jobs_status_created", "status", "created_at"),
    )

    code: Mapped[str] = mapped_column(String(20), unique=True)
    customer_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("profiles.id"))
    category_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("service_categories.id"))
    subcategory_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("service_subcategories.id"))
    category_name_snapshot: Mapped[str] = mapped_column(String(80))
    title: Mapped[str] = mapped_column(String(120))
    description: Mapped[str] = mapped_column(Text, default="")
    answers: Mapped[dict] = mapped_column(JSON, default=dict)
    urgency: Mapped[str] = mapped_column(String(20), default="NORMAL")
    language: Mapped[str] = mapped_column(String(5), default="en")

    address_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("addresses.id"))
    address_snapshot: Mapped[dict] = mapped_column(JSON, default=dict)
    area: Mapped[str | None] = mapped_column(String(80))
    latitude: Mapped[float | None] = mapped_column(Float)
    longitude: Mapped[float | None] = mapped_column(Float)
    preferred_from: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    preferred_to: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    status: Mapped[str] = mapped_column(String(30), default="DRAFT")
    visit_fee: Mapped[int] = mapped_column(Integer, default=0)
    assigned_professional_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("professional_profiles.id"))
    cancel_reason: Mapped[str | None] = mapped_column(String(300))
    cancelled_by: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("profiles.id"))
    closed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    customer: Mapped[Profile] = relationship(foreign_keys=[customer_id], lazy="joined")
    category: Mapped[ServiceCategory] = relationship(lazy="joined")


class JobMedia(IdMixin, Base):
    __tablename__ = "job_media"

    job_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("jobs.id"), index=True)
    uploaded_by: Mapped[uuid.UUID] = mapped_column(ForeignKey("profiles.id"))
    storage_path: Mapped[str] = mapped_column(String(300))
    media_type: Mapped[str] = mapped_column(String(20), default="photo")
    purpose: Mapped[str] = mapped_column(String(20), default="ISSUE")
    duration_seconds: Mapped[int | None] = mapped_column(Integer)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow)


class JobEvent(IdMixin, Base):
    """Append only timeline. Never update or delete rows here."""

    __tablename__ = "job_events"

    job_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("jobs.id"), index=True)
    actor_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("profiles.id"))
    from_status: Mapped[str | None] = mapped_column(String(30))
    to_status: Mapped[str | None] = mapped_column(String(30))
    event_type: Mapped[str] = mapped_column(String(40))
    note: Mapped[str | None] = mapped_column(String(300))
    data: Mapped[dict] = mapped_column(JSON, default=dict)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow)


class JobLead(IdMixin, Base):
    """A job offered to one professional (invite from matching or a direct request)."""

    __tablename__ = "job_leads"
    __table_args__ = (UniqueConstraint("job_id", "professional_id"),)

    job_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("jobs.id"), index=True)
    professional_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("professional_profiles.id"), index=True)
    status: Mapped[str] = mapped_column(String(20), default="SENT")
    is_direct: Mapped[bool] = mapped_column(Boolean, default=False)
    score: Mapped[float] = mapped_column(Float, default=0)
    distance_km: Mapped[float | None] = mapped_column(Float)
    decline_reason: Mapped[str | None] = mapped_column(String(200))
    expires_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    responded_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow)

    job: Mapped[Job] = relationship(lazy="joined")


class JobMessage(IdMixin, Base):
    __tablename__ = "job_messages"

    job_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("jobs.id"), index=True)
    sender_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("profiles.id"))
    body: Mapped[str] = mapped_column(Text, default="")
    media_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("job_media.id"))
    read_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, index=True)


class AiAssessment(IdMixin, Base):
    """One AI intake: what the customer wrote, what we guessed and what turned out right."""

    __tablename__ = "ai_assessments"

    job_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("jobs.id"), index=True)
    user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("profiles.id"))
    model_version: Mapped[str] = mapped_column(String(40))
    predicted_category_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("service_categories.id"))
    confidence: Mapped[float | None] = mapped_column(Float)
    response_json: Mapped[dict] = mapped_column(JSON, default=dict)
    customer_confirmed_category_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("service_categories.id"))
    code: Mapped[str | None] = mapped_column(String(20))
    description: Mapped[str] = mapped_column(Text, default="")
    language: Mapped[str] = mapped_column(String(10), default="en")
    llm_used: Mapped[bool] = mapped_column(Boolean, default=False)
    latency_ms: Mapped[int] = mapped_column(Integer, default=0)
    # NONE, PENDING (waiting for staff) or RESOLVED
    review_status: Mapped[str] = mapped_column(String(20), default="NONE", index=True)
    review_decision: Mapped[str | None] = mapped_column(String(20))
    corrected_category_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("service_categories.id"))
    review_note: Mapped[str | None] = mapped_column(String(300))
    reviewed_by: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("profiles.id"))
    reviewed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow)


class KnowledgeItem(IdMixin, TimeMixin, Base):
    """Notes written by staff. Published ones guide the Gemini follow-up questions."""

    __tablename__ = "knowledge_items"

    title: Mapped[str] = mapped_column(String(120), unique=True)
    category_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("service_categories.id"))
    language: Mapped[str] = mapped_column(String(10), default="en")
    body: Mapped[str] = mapped_column(Text, default="")
    tags: Mapped[str] = mapped_column(String(200), default="")
    source: Mapped[str] = mapped_column(String(200), default="")
    status: Mapped[str] = mapped_column(String(20), default="DRAFT")
    approved_by: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("profiles.id"))
    approved_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
