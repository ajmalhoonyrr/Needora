import uuid
from datetime import datetime

from sqlalchemy import JSON, DateTime, ForeignKey, Index, Integer, String, Text, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base, IdMixin, TimeMixin, utcnow
from app.db.models.jobs import Job
from app.db.models.pros import ProfessionalProfile


class Quote(IdMixin, TimeMixin, Base):
    __tablename__ = "quotes"
    __table_args__ = (
        UniqueConstraint("job_id", "professional_id", "version"),
        Index("ix_quotes_job_status", "job_id", "status"),
    )

    job_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("jobs.id"))
    professional_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("professional_profiles.id"))
    version: Mapped[int] = mapped_column(Integer, default=1)
    previous_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("quotes.id"))
    # all amounts are whole PKR (cash model, no decimals)
    visit_fee: Mapped[int] = mapped_column(Integer, default=0)
    labour_amount: Mapped[int] = mapped_column(Integer, default=0)
    parts_amount: Mapped[int] = mapped_column(Integer, default=0)
    items: Mapped[list] = mapped_column(JSON, default=list)
    scope: Mapped[str] = mapped_column(Text, default="")
    exclusions: Mapped[str] = mapped_column(Text, default="")
    note: Mapped[str | None] = mapped_column(String(300))
    estimated_minutes: Mapped[int | None] = mapped_column(Integer)
    valid_until: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    status: Mapped[str] = mapped_column(String(20), default="SENT")
    decline_reason: Mapped[str | None] = mapped_column(String(200))

    professional: Mapped[ProfessionalProfile] = relationship(lazy="joined")

    @property
    def total(self) -> int:
        return self.visit_fee + self.labour_amount + self.parts_amount


class Booking(IdMixin, TimeMixin, Base):
    __tablename__ = "bookings"

    job_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("jobs.id"), unique=True)
    quote_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("quotes.id"))
    professional_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("professional_profiles.id"), index=True)
    idempotency_key: Mapped[str | None] = mapped_column(String(80), unique=True)
    start_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    end_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    status: Mapped[str] = mapped_column(String(30), default="CONFIRMED")
    arrival_code: Mapped[str] = mapped_column(String(6))
    departed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    arrived_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    started_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    completion_requested_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    completed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    completion_note: Mapped[str | None] = mapped_column(Text)

    job: Mapped[Job] = relationship(lazy="joined")
    quote: Mapped[Quote] = relationship(lazy="joined")
    professional: Mapped[ProfessionalProfile] = relationship(lazy="joined")


class Payment(IdMixin, TimeMixin, Base):
    __tablename__ = "payments"

    code: Mapped[str] = mapped_column(String(20), unique=True)
    job_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("jobs.id"), index=True)
    booking_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("bookings.id"))
    customer_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("profiles.id"), index=True)
    professional_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("professional_profiles.id"), index=True)
    method: Mapped[str] = mapped_column(String(20), default="CASH")
    amount: Mapped[int] = mapped_column(Integer)
    platform_fee: Mapped[int] = mapped_column(Integer, default=0)
    pro_earning: Mapped[int] = mapped_column(Integer, default=0)
    currency: Mapped[str] = mapped_column(String(3), default="PKR")
    provider: Mapped[str | None] = mapped_column(String(30))
    provider_ref: Mapped[str | None] = mapped_column(String(120), index=True)
    status: Mapped[str] = mapped_column(String(30), default="CASH_DUE")
    customer_confirmed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    pro_confirmed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    settled_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    refunded_amount: Mapped[int] = mapped_column(Integer, default=0)

    job: Mapped[Job] = relationship(lazy="joined")


class PaymentCheckout(IdMixin, Base):
    """One try to pay online. A payment can have a few of these if earlier ones failed."""

    __tablename__ = "payment_checkouts"

    payment_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("payments.id"), index=True)
    provider: Mapped[str] = mapped_column(String(30))
    ref: Mapped[str] = mapped_column(String(120), unique=True)
    channel: Mapped[str] = mapped_column(String(20))
    amount: Mapped[int] = mapped_column(Integer)
    currency: Mapped[str] = mapped_column(String(3))
    url: Mapped[str] = mapped_column(Text)
    # OPEN, PAID, FAILED, CANCELLED or EXPIRED
    status: Mapped[str] = mapped_column(String(20), default="OPEN")
    expires_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow)


class PaymentEvent(IdMixin, Base):
    __tablename__ = "payment_events"

    payment_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("payments.id"), index=True)
    provider_event_id: Mapped[str | None] = mapped_column(String(120), unique=True)
    event_type: Mapped[str] = mapped_column(String(40))
    payload_hash: Mapped[str | None] = mapped_column(String(128))
    note: Mapped[str | None] = mapped_column(String(300))
    actor_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("profiles.id"))
    verified_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow)


class Refund(IdMixin, TimeMixin, Base):
    __tablename__ = "refunds"

    code: Mapped[str] = mapped_column(String(20), unique=True)
    payment_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("payments.id"), index=True)
    dispute_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("disputes.id"))
    amount: Mapped[int] = mapped_column(Integer)
    reason: Mapped[str] = mapped_column(String(300))
    status: Mapped[str] = mapped_column(String(20), default="PENDING")
    approved_by: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("profiles.id"))


class PayoutRequest(IdMixin, TimeMixin, Base):
    __tablename__ = "payout_requests"

    code: Mapped[str] = mapped_column(String(20), unique=True)
    professional_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("professional_profiles.id"), index=True)
    amount: Mapped[int] = mapped_column(Integer)
    method: Mapped[dict] = mapped_column(JSON, default=dict)
    status: Mapped[str] = mapped_column(String(20), default="REQUESTED")
    processed_by: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("profiles.id"))
    note: Mapped[str | None] = mapped_column(Text)

    professional: Mapped[ProfessionalProfile] = relationship(lazy="joined")
