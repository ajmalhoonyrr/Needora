import uuid
from datetime import datetime

from sqlalchemy import JSON, Boolean, DateTime, ForeignKey, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base, IdMixin, TimeMixin, utcnow
from app.db.models.jobs import Job


class Review(IdMixin, TimeMixin, Base):
    __tablename__ = "reviews"

    job_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("jobs.id"), unique=True)
    customer_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("profiles.id"))
    professional_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("professional_profiles.id"), index=True)
    rating: Mapped[int] = mapped_column(Integer)
    text: Mapped[str] = mapped_column(Text, default="")
    tags: Mapped[list] = mapped_column(JSON, default=list)
    moderation_state: Mapped[str] = mapped_column(String(20), default="PUBLISHED")
    reply_text: Mapped[str | None] = mapped_column(Text)
    reported_reason: Mapped[str | None] = mapped_column(String(300))
    reported_by: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("profiles.id"))

    job: Mapped[Job] = relationship(lazy="joined")


class Dispute(IdMixin, TimeMixin, Base):
    __tablename__ = "disputes"

    code: Mapped[str] = mapped_column(String(20), unique=True)
    job_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("jobs.id"), index=True)
    opened_by: Mapped[uuid.UUID] = mapped_column(ForeignKey("profiles.id"))
    opened_by_role: Mapped[str] = mapped_column(String(20))
    reason: Mapped[str] = mapped_column(String(120))
    details: Mapped[str] = mapped_column(Text, default="")
    evidence: Mapped[list] = mapped_column(JSON, default=list)
    status: Mapped[str] = mapped_column(String(30), default="OPEN", index=True)
    status_before: Mapped[str | None] = mapped_column(String(30))
    assigned_to: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("profiles.id"))
    resolution: Mapped[str | None] = mapped_column(Text)
    refund_amount: Mapped[int] = mapped_column(Integer, default=0)
    resolved_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    job: Mapped[Job] = relationship(lazy="joined")


class DisputeNote(IdMixin, Base):
    __tablename__ = "dispute_notes"

    dispute_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("disputes.id"), index=True)
    author_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("profiles.id"))
    body: Mapped[str] = mapped_column(Text)
    attachments: Mapped[list] = mapped_column(JSON, default=list)
    is_internal: Mapped[bool] = mapped_column(Boolean, default=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow)


class SupportTicket(IdMixin, TimeMixin, Base):
    __tablename__ = "support_tickets"

    code: Mapped[str] = mapped_column(String(20), unique=True)
    user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("profiles.id"), index=True)
    job_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("jobs.id"))
    topic: Mapped[str] = mapped_column(String(80))
    subject: Mapped[str] = mapped_column(String(160))
    status: Mapped[str] = mapped_column(String(20), default="OPEN")
    priority: Mapped[str] = mapped_column(String(20), default="NORMAL")


class TicketMessage(IdMixin, Base):
    __tablename__ = "ticket_messages"

    ticket_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("support_tickets.id"), index=True)
    author_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("profiles.id"))
    body: Mapped[str] = mapped_column(Text)
    attachments: Mapped[list] = mapped_column(JSON, default=list)
    from_staff: Mapped[bool] = mapped_column(Boolean, default=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow)
