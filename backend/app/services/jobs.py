"""Job lifecycle. Every status change goes through change_status() so it is
checked against JOB_FLOW, written to job_events and pushed live to both sides."""

import uuid
from datetime import datetime, timedelta, timezone

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.enums import JOB_FLOW, JobStatus, LeadStatus, ProStatus, QuoteStatus, Role
from app.core.errors import ApiError, conflict, forbidden, not_found
from app.db.models import (
    Address,
    Booking,
    Job,
    JobEvent,
    JobLead,
    JobMedia,
    ProfessionalProfile,
    Profile,
    Quote,
    ServiceCategory,
    ServiceSubcategory,
)
from app.services.events import queue_event
from app.services.platform import get_setting, new_code


def now() -> datetime:
    return datetime.now(timezone.utc)


def participants(db: Session, job: Job) -> list:
    ids = [job.customer_id]
    if job.assigned_professional_id:
        pro = db.get(ProfessionalProfile, job.assigned_professional_id)
        if pro:
            ids.append(pro.user_id)
    return ids


def add_event(db: Session, job: Job, actor_id, event_type: str, note: str | None = None, **data):
    db.add(JobEvent(job_id=job.id, actor_id=actor_id, event_type=event_type, note=note, data=data))
    queue_event(db, participants(db, job), "job.updated", job_id=str(job.id), status=job.status, event=event_type)


def change_status(db: Session, job: Job, to: str, actor_id, event_type: str, note: str | None = None, **data):
    if to not in JOB_FLOW.get(job.status, set()):
        raise conflict("INVALID_TRANSITION", f"This job cannot move from {job.status} to {to}.")
    old = job.status
    job.status = to
    if to in (JobStatus.CLOSED, JobStatus.CANCELLED, JobStatus.EXPIRED):
        job.closed_at = now()
    db.add(JobEvent(job_id=job.id, actor_id=actor_id, from_status=old, to_status=to, event_type=event_type, note=note, data=data))
    queue_event(db, participants(db, job), "job.updated", job_id=str(job.id), status=to, event=event_type)


# ---------- access ----------

def job_access(db: Session, job_id: uuid.UUID, user: Profile) -> tuple[Job, str]:
    """Returns the job and how the caller is related to it: customer, pro, lead or staff."""
    job = db.get(Job, job_id)
    if job is None:
        raise not_found("Job")
    if job.customer_id == user.id:
        return job, "customer"
    roles = set(user.role_codes)
    if Role.PROFESSIONAL in roles:
        pro = db.scalar(select(ProfessionalProfile).where(ProfessionalProfile.user_id == user.id))
        if pro and job.assigned_professional_id == pro.id:
            return job, "pro"
        if pro and db.scalar(select(JobLead).where(JobLead.job_id == job.id, JobLead.professional_id == pro.id)):
            return job, "lead"
    if roles & Role.STAFF:
        return job, "staff"
    raise not_found("Job")  # don't reveal that the job exists


def require_side(side: str, *allowed: str):
    if side not in allowed:
        raise forbidden()


# ---------- create ----------

def create_job(db: Session, user: Profile, data) -> Job:
    category = db.get(ServiceCategory, data.category_id)
    if category is None or not category.is_active:
        raise ApiError(400, "CATEGORY_NOT_ACTIVE", "Choose one of the active service categories.")
    if data.subcategory_id:
        sub = db.get(ServiceSubcategory, data.subcategory_id)
        if sub is None or sub.category_id != category.id:
            raise ApiError(400, "BAD_SUBCATEGORY", "This service does not belong to the chosen category.")
    if not data.customer_confirmed_category:
        raise ApiError(400, "CATEGORY_NOT_CONFIRMED", "Please confirm the service category first.")

    address = db.get(Address, data.address_id) if data.address_id else None
    if data.address_id and (address is None or address.user_id != user.id or address.deleted_at):
        raise not_found("Address")
    snapshot = address.snapshot() if address else (data.address.model_dump() if data.address else None)
    if not snapshot:
        raise ApiError(400, "ADDRESS_REQUIRED", "Add the address where the work is needed.")

    max_photos = get_setting(db, "max_photos_per_job")
    if len([m for m in data.media if m.media_type == "photo"]) > max_photos:
        raise ApiError(400, "TOO_MANY_PHOTOS", f"You can attach up to {max_photos} photos.")

    job = Job(
        code=new_code("JOB"),
        customer_id=user.id,
        category_id=category.id,
        subcategory_id=data.subcategory_id,
        category_name_snapshot=category.name,
        title=data.title or category.name,
        description=data.description,
        answers=data.answers,
        urgency=data.urgency,
        language=data.language,
        address_id=address.id if address else None,
        address_snapshot=snapshot,
        area=snapshot.get("area"),
        latitude=snapshot.get("latitude"),
        longitude=snapshot.get("longitude"),
        preferred_from=data.preferred_from,
        preferred_to=data.preferred_to,
        visit_fee=category.visit_fee,
        status=JobStatus.DRAFT,
    )
    db.add(job)
    db.flush()
    for m in data.media:
        if not m.path.startswith(f"{user.id}/"):
            raise forbidden("One of the attachments does not belong to you.")
        db.add(JobMedia(job_id=job.id, uploaded_by=user.id, storage_path=m.path, media_type=m.media_type,
                        purpose="ISSUE", duration_seconds=m.duration_seconds))

    change_status(db, job, JobStatus.SUBMITTED, user.id, "created")
    if data.ai_assessment_id:
        from app.services.intake import save_choice

        save_choice(db, user, data.ai_assessment_id, category.id, job.id)
    # the customer confirmed the category, so the request goes straight to matching
    change_status(db, job, JobStatus.PENDING_MATCH, user.id, "matching_started")
    if get_setting(db, "auto_broadcast_leads"):
        from app.services.matching import broadcast_leads

        broadcast_leads(db, job)
    return job


def cancel_job(db: Session, job: Job, user: Profile, side: str, reason: str):
    if job.status in JobStatus.FINISHED or job.status in (JobStatus.DISPUTED, JobStatus.COMPLETION_REQUESTED):
        raise conflict("JOB_NOT_CANCELLABLE", "This job can no longer be cancelled. Open a dispute instead.")
    if job.status == JobStatus.IN_PROGRESS and side != "staff":
        raise conflict("JOB_NOT_CANCELLABLE", "Work has started. Talk to the professional or open a dispute.")

    booking = db.scalar(select(Booking).where(Booking.job_id == job.id))
    if side == "pro":
        # pro drops out: job goes back to matching so the customer can pick someone else
        pro = db.get(ProfessionalProfile, job.assigned_professional_id)
        pro.jobs_cancelled += 1
        if booking:
            db.delete(booking)
        for q in db.scalars(select(Quote).where(Quote.job_id == job.id, Quote.professional_id == pro.id)):
            if q.status in (QuoteStatus.SENT, QuoteStatus.ACCEPTED, QuoteStatus.VIEWED):
                q.status = QuoteStatus.WITHDRAWN
        lead = db.scalar(select(JobLead).where(JobLead.job_id == job.id, JobLead.professional_id == pro.id))
        if lead:
            lead.status = LeadStatus.CANCELLED
        customer_id = job.customer_id
        change_status(db, job, JobStatus.PENDING_MATCH, user.id, "pro_cancelled", reason)
        job.assigned_professional_id = None
        from app.services.notify import notify

        notify(db, customer_id, "job", "Professional cancelled",
               f"{pro.public_name} cannot make it. Choose another professional for {job.title}.", job_id=job.id)
        return

    job.cancel_reason = reason
    job.cancelled_by = user.id
    if booking:
        booking.status = "CANCELLED"
    for lead in db.scalars(select(JobLead).where(JobLead.job_id == job.id, JobLead.status.in_([LeadStatus.SENT, LeadStatus.VIEWED]))):
        lead.status = LeadStatus.CANCELLED
    pro_user = None
    if job.assigned_professional_id:
        pro_user = db.get(ProfessionalProfile, job.assigned_professional_id).user_id
    change_status(db, job, JobStatus.CANCELLED, user.id, "cancelled", reason, by=side)
    if pro_user:
        from app.services.notify import notify

        notify(db, pro_user, "job", "Job cancelled", f"The customer cancelled {job.title}.", job_id=job.id)


def expire_old_leads(db: Session):
    """Called on reads, keeps things simple without a background worker."""
    stale = db.scalars(
        select(JobLead).where(JobLead.status.in_([LeadStatus.SENT, LeadStatus.VIEWED]), JobLead.expires_at < now())
    ).all()
    for lead in stale:
        lead.status = LeadStatus.EXPIRED
        queue_event(db, [lead.job.customer_id], "job.updated", job_id=str(lead.job_id), status=lead.job.status, event="lead_expired")


def allowed_actions(job: Job, side: str, booking: Booking | None, pending_quote: bool) -> list[str]:
    s = job.status
    acts: list[str] = []
    if side == "customer":
        if s in JobStatus.OPEN:
            acts += ["request_pro", "cancel"]
        if s == JobStatus.OFFERS_AVAILABLE:
            acts.append("accept_quote")
        if s == JobStatus.BOOKED:
            acts += ["cancel", "chat", "call"]
        if pending_quote:
            acts += ["accept_quote", "decline_quote"]
        if s == JobStatus.IN_PROGRESS:
            acts += ["chat", "call"]
        if s == JobStatus.COMPLETION_REQUESTED:
            acts += ["confirm_completion", "reject_completion"]
        if s in (JobStatus.BOOKED, JobStatus.IN_PROGRESS, JobStatus.COMPLETION_REQUESTED, JobStatus.COMPLETED, JobStatus.CLOSED):
            acts.append("open_dispute")
        if s in (JobStatus.COMPLETED, JobStatus.CLOSED):
            acts += ["pay", "review"]
    elif side == "lead":
        if s in JobStatus.OPEN:
            acts += ["accept_lead", "decline_lead"]
    elif side == "pro":
        if s == JobStatus.BOOKED and booking:
            if not booking.departed_at:
                acts.append("depart")
            if not booking.arrived_at:
                acts.append("arrive")
            else:
                acts.append("send_quote")
                if not pending_quote:
                    acts.append("start_work")
            acts += ["cancel", "chat", "call"]
        if s == JobStatus.IN_PROGRESS:
            acts += ["send_quote", "request_completion", "chat", "call"]
        if s in (JobStatus.COMPLETED, JobStatus.CLOSED):
            acts.append("confirm_cash")
        if s in (JobStatus.BOOKED, JobStatus.IN_PROGRESS, JobStatus.COMPLETION_REQUESTED, JobStatus.COMPLETED):
            acts.append("open_dispute")
    return acts


def lead_expiry(db: Session) -> datetime:
    return now() + timedelta(minutes=get_setting(db, "lead_response_minutes"))


def pro_is_bookable(pro: ProfessionalProfile) -> bool:
    return pro.verification_status == ProStatus.APPROVED and pro.user.account_status == "ACTIVE"
