"""Customer side of a job plus the parts both sides share (chat, timeline, disputes)."""

import uuid
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, Header, Query
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.deps import current_user, require_customer
from app.core.enums import DisputeStatus, JobStatus, QuoteStatus
from app.core.errors import ApiError, conflict, forbidden, not_found
from app.db.base import aware
from app.db.models import Booking, Dispute, DisputeNote, Job, JobMedia, JobMessage, Payment, ProfessionalProfile, Profile, Quote, Review
from app.db.session import get_db
from app.schemas.requests import DisputeIn, JobCreate, MessageIn, NoteIn, ReasonIn, RequestPro, RescheduleIn, ReviewIn
from app.schemas.views import dispute_view, iso, job_card, job_detail, message_view, payment_view, pro_card, quote_view, review_view
from app.services import jobs as job_service
from app.services import matching, work
from app.services.events import queue_event
from app.services.notify import notify
from app.services.platform import get_setting, new_code

router = APIRouter(tags=["jobs"])


def _id(value: str) -> uuid.UUID:
    try:
        return uuid.UUID(value)
    except ValueError:
        raise not_found()


def _detail(db: Session, job: Job, side: str) -> dict:
    booking = db.scalar(select(work.Booking).where(work.Booking.job_id == job.id))
    pending = work.has_pending_quote(db, job)
    return job_detail(db, job, side, job_service.allowed_actions(job, side, booking, pending))


@router.post("/jobs", status_code=201)
def create_job(body: JobCreate, user: Profile = Depends(require_customer), db: Session = Depends(get_db)):
    job = job_service.create_job(db, user, body)
    db.commit()
    return _detail(db, job, "customer")


@router.get("/jobs")
def my_jobs(status: str | None = Query(None, description="active, past or a status value"),
            limit: int = Query(30, le=100), user: Profile = Depends(require_customer), db: Session = Depends(get_db)):
    q = select(Job).where(Job.customer_id == user.id)
    if status == "active":
        q = q.where(Job.status.notin_(list(JobStatus.FINISHED)))
    elif status == "past":
        q = q.where(Job.status.in_(list(JobStatus.FINISHED)))
    elif status:
        q = q.where(Job.status == status)
    rows = db.scalars(q.order_by(Job.created_at.desc()).limit(limit)).all()
    items = []
    for j in rows:
        card = job_card(j)
        if j.assigned_professional_id:
            card["professional"] = pro_card(db.get(ProfessionalProfile, j.assigned_professional_id))
        pay = db.scalar(select(Payment).where(Payment.job_id == j.id))
        card["amount"] = pay.amount if pay else None
        items.append(card)
    return {"items": items}


@router.get("/jobs/{job_id}")
def get_job(job_id: str, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    job, side = job_service.job_access(db, _id(job_id), user)
    if side == "lead":
        from app.db.models import JobLead

        pro = db.scalar(select(ProfessionalProfile).where(ProfessionalProfile.user_id == user.id))
        lead = db.scalar(select(JobLead).where(JobLead.job_id == job.id, JobLead.professional_id == pro.id))
        if lead:
            work.mark_lead_viewed(db, lead)
            db.commit()
    return _detail(db, job, side)


@router.get("/jobs/{job_id}/matches")
def matches(job_id: str, user: Profile = Depends(require_customer), db: Session = Depends(get_db)):
    job, side = job_service.job_access(db, _id(job_id), user)
    job_service.require_side(side, "customer")
    if job.status not in (JobStatus.PENDING_MATCH, JobStatus.OFFERS_AVAILABLE):
        return {"items": []}
    from app.db.models import JobLead

    sent = {l.professional_id: l for l in db.scalars(select(JobLead).where(JobLead.job_id == job.id))}
    rows = matching.candidates(db, job, limit=10)
    items = []
    for r in rows:
        card = pro_card(r["pro"], r["distance_km"], r["score"])
        lead = sent.get(r["pro"].id)
        card["request_status"] = lead.status if lead else None
        items.append(card)
    return {"items": items, "visit_fee": job.visit_fee}


@router.post("/jobs/{job_id}/request-pro")
def request_pro(job_id: str, body: RequestPro, user: Profile = Depends(require_customer), db: Session = Depends(get_db)):
    job, side = job_service.job_access(db, _id(job_id), user)
    job_service.require_side(side, "customer")
    lead = matching.request_pro(db, job, body.professional_id, user.id)
    db.commit()
    return {"ok": True, "lead_id": str(lead.id), "status": lead.status, "expires_at": iso(lead.expires_at)}


@router.post("/jobs/{job_id}/cancel")
def cancel(job_id: str, body: ReasonIn, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    job, side = job_service.job_access(db, _id(job_id), user)
    job_service.require_side(side, "customer", "pro")
    job_service.cancel_job(db, job, user, side, body.reason)
    db.commit()
    return _detail(db, job, side) if side == "customer" else {"ok": True}


@router.post("/jobs/{job_id}/reschedule")
def reschedule(job_id: str, body: RescheduleIn, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    job, side = job_service.job_access(db, _id(job_id), user)
    job_service.require_side(side, "customer")
    # only before the pro is on the way, after that they should talk in chat
    booking = db.scalar(select(Booking).where(Booking.job_id == job.id))
    if job.status not in (JobStatus.PENDING_MATCH, JobStatus.OFFERS_AVAILABLE, JobStatus.BOOKED) or (booking and booking.departed_at):
        raise ApiError(409, "CANNOT_RESCHEDULE", "The visit can only be moved before the professional leaves.")
    if aware(body.preferred_from) < datetime.now(timezone.utc):
        raise ApiError(400, "TIME_PASSED", "Pick a time in the future.")
    job.preferred_from = body.preferred_from
    job.preferred_to = body.preferred_to
    job_service.add_event(db, job, user.id, "rescheduled", None, preferred_from=body.preferred_from.isoformat())
    if job.assigned_professional_id:
        pro = db.get(ProfessionalProfile, job.assigned_professional_id)
        notify(db, pro.user_id, "job", "Visit time changed", f"{job.code} was moved to a new time.", job_id=job.id)
    db.commit()
    return _detail(db, job, side)


# ---------- quotes ----------

@router.get("/jobs/{job_id}/quotes")
def job_quotes(job_id: str, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    job, side = job_service.job_access(db, _id(job_id), user)
    job_service.require_side(side, "customer", "pro", "staff")
    rows = db.scalars(select(Quote).where(Quote.job_id == job.id).order_by(Quote.created_at)).all()
    if side == "customer":
        for q in rows:
            if q.status == QuoteStatus.SENT:
                q.status = QuoteStatus.VIEWED
        db.commit()
    return {"items": [quote_view(q) for q in rows]}


def _customer_quote(db: Session, quote_id: str, user: Profile) -> tuple[Quote, Job]:
    quote = db.get(Quote, _id(quote_id))
    if quote is None:
        raise not_found("Quote")
    job = db.get(Job, quote.job_id)
    if job.customer_id != user.id:
        raise not_found("Quote")
    return quote, job


@router.post("/quotes/{quote_id}/accept")
def accept_quote(quote_id: str, user: Profile = Depends(require_customer), db: Session = Depends(get_db)):
    quote, job = _customer_quote(db, quote_id, user)
    work.accept_quote(db, quote, job, user.id)
    db.commit()
    return _detail(db, job, "customer")


@router.post("/quotes/{quote_id}/decline")
def decline_quote(quote_id: str, body: ReasonIn, user: Profile = Depends(require_customer), db: Session = Depends(get_db)):
    quote, job = _customer_quote(db, quote_id, user)
    work.decline_quote(db, quote, job, user.id, body.reason)
    db.commit()
    return _detail(db, job, "customer")


# ---------- completion and payment ----------

@router.post("/jobs/{job_id}/completion/confirm")
def confirm_completion(job_id: str, user: Profile = Depends(require_customer), db: Session = Depends(get_db)):
    job, side = job_service.job_access(db, _id(job_id), user)
    job_service.require_side(side, "customer")
    if job.status != JobStatus.COMPLETION_REQUESTED:
        raise conflict("NOT_WAITING_FOR_CONFIRMATION", "The professional has not marked this job complete yet.")
    work.confirm_completion(db, job, user.id)
    db.commit()
    return _detail(db, job, side)


@router.post("/jobs/{job_id}/completion/reject")
def reject_completion(job_id: str, body: ReasonIn, user: Profile = Depends(require_customer), db: Session = Depends(get_db)):
    job, side = job_service.job_access(db, _id(job_id), user)
    job_service.require_side(side, "customer")
    if job.status != JobStatus.COMPLETION_REQUESTED:
        raise conflict("NOT_WAITING_FOR_CONFIRMATION", "The professional has not marked this job complete yet.")
    work.reject_completion(db, job, user.id, body.reason or "The work is not finished yet.")
    db.commit()
    return _detail(db, job, side)


@router.post("/payments/{payment_id}/confirm-cash")
def confirm_cash(payment_id: str, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    payment = db.get(Payment, _id(payment_id))
    if payment is None:
        raise not_found("Payment")
    job, side = job_service.job_access(db, payment.job_id, user)
    job_service.require_side(side, "customer", "pro")
    work.confirm_cash(db, payment, side, user.id)
    db.commit()
    return payment_view(payment, side)


@router.post("/payments/checkout")
def online_checkout():
    # Online payments come after the cash pilot (guide 5.6). Kept here so the apps know the route.
    raise ApiError(501, "ONLINE_PAYMENT_NOT_READY", "Online payment is not available yet. Please pay cash on completion.")


@router.get("/payments")
def my_payments(user: Profile = Depends(require_customer), db: Session = Depends(get_db)):
    rows = db.scalars(select(Payment).where(Payment.customer_id == user.id).order_by(Payment.created_at.desc())).all()
    return {"items": [payment_view(p) for p in rows]}


# ---------- timeline and chat ----------

@router.get("/jobs/{job_id}/events")
def events(job_id: str, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    job, side = job_service.job_access(db, _id(job_id), user)
    return {"items": _detail(db, job, side)["events"]}


def _chat_side(db: Session, job_id: str, user: Profile) -> Job:
    job, side = job_service.job_access(db, _id(job_id), user)
    job_service.require_side(side, "customer", "pro", "staff")
    if not job.assigned_professional_id:
        raise conflict("NO_PROFESSIONAL", "Chat opens once a professional accepts the job.")
    return job


@router.get("/jobs/{job_id}/messages")
def messages(job_id: str, after: str | None = None, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    job = _chat_side(db, job_id, user)
    q = select(JobMessage).where(JobMessage.job_id == job.id)
    if after:
        q = q.where(JobMessage.created_at > datetime.fromisoformat(after))
    rows = db.scalars(q.order_by(JobMessage.created_at)).all()
    changed = False
    for m in rows:
        if m.sender_id != user.id and m.read_at is None:
            m.read_at = datetime.now(timezone.utc)
            changed = True
    if changed:
        queue_event(db, job_service.participants(db, job), "chat.read", staff=False, job_id=str(job.id))
        db.commit()
    return {"items": [message_view(m, db.get(JobMedia, m.media_id) if m.media_id else None) for m in rows]}


@router.post("/jobs/{job_id}/messages", status_code=201)
def send_message(job_id: str, body: MessageIn, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    job = _chat_side(db, job_id, user)
    if job.status in (JobStatus.CANCELLED, JobStatus.EXPIRED):
        raise conflict("CHAT_CLOSED", "This job is closed.")
    if not body.body.strip() and not body.media:
        raise ApiError(400, "EMPTY_MESSAGE", "Write a message or attach a photo.")
    media = None
    if body.media:
        if not body.media.path.startswith(f"{user.id}/"):
            raise forbidden("This file does not belong to you.")
        media = JobMedia(job_id=job.id, uploaded_by=user.id, storage_path=body.media.path, media_type=body.media.media_type, purpose="CHAT")
        db.add(media)
        db.flush()
    msg = JobMessage(job_id=job.id, sender_id=user.id, body=body.body.strip(), media_id=media.id if media else None)
    db.add(msg)
    db.flush()
    others = [uid for uid in job_service.participants(db, job) if uid != user.id]
    queue_event(db, job_service.participants(db, job), "chat.message", staff=False, job_id=str(job.id), message_id=str(msg.id))
    for uid in others:
        notify(db, uid, "chat", user.full_name or "New message", body.body[:80] or "Sent a photo", job_id=job.id)
    db.commit()
    return message_view(msg, media)


# ---------- review ----------

@router.post("/jobs/{job_id}/reviews", status_code=201)
def review(job_id: str, body: ReviewIn, user: Profile = Depends(require_customer), db: Session = Depends(get_db)):
    job, side = job_service.job_access(db, _id(job_id), user)
    job_service.require_side(side, "customer")
    if job.status not in (JobStatus.COMPLETED, JobStatus.CLOSED):
        raise conflict("JOB_NOT_COMPLETED", "You can review only after the job is completed.")
    if db.scalar(select(Review).where(Review.job_id == job.id)):
        raise conflict("ALREADY_REVIEWED", "You already reviewed this job.")
    pro = db.get(ProfessionalProfile, job.assigned_professional_id)
    r = Review(job_id=job.id, customer_id=user.id, professional_id=pro.id, rating=body.rating, text=body.text, tags=body.tags)
    db.add(r)
    pro.rating_avg = (pro.rating_avg * pro.rating_count + body.rating) / (pro.rating_count + 1)
    pro.rating_count += 1
    work.update_trust(db, pro)
    job_service.add_event(db, job, user.id, "reviewed", rating=body.rating)
    notify(db, pro.user_id, "review", "New review", f"You received {body.rating} stars for {job.title}.", job_id=job.id)
    db.commit()
    return review_view(r)


# ---------- disputes ----------

@router.post("/jobs/{job_id}/disputes", status_code=201)
def open_dispute(job_id: str, body: DisputeIn, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    job, side = job_service.job_access(db, _id(job_id), user)
    job_service.require_side(side, "customer", "pro")
    if job.status not in (JobStatus.BOOKED, JobStatus.IN_PROGRESS, JobStatus.COMPLETION_REQUESTED, JobStatus.COMPLETED, JobStatus.CLOSED):
        raise conflict("DISPUTE_NOT_ALLOWED", "A dispute can be opened once a professional is booked.")
    if job.status == JobStatus.CLOSED and job.closed_at:
        hours = (datetime.now(timezone.utc) - aware(job.closed_at)).total_seconds() / 3600
        if hours > get_setting(db, "dispute_window_hours"):
            raise conflict("DISPUTE_WINDOW_OVER", "The time to open a dispute for this job has passed. Contact support.")
    if db.scalar(select(Dispute).where(Dispute.job_id == job.id, Dispute.status.notin_(list(DisputeStatus.RESOLVED)))):
        raise conflict("DISPUTE_ALREADY_OPEN", "A dispute is already open for this job.")
    for m in body.media:
        if not m.path.startswith(f"{user.id}/"):
            raise forbidden("One of the files does not belong to you.")
    d = Dispute(code=new_code("DSP"), job_id=job.id, opened_by=user.id, opened_by_role=side, reason=body.reason,
                details=body.details, evidence=[m.path for m in body.media], status_before=job.status)
    db.add(d)
    db.flush()
    job_service.change_status(db, job, JobStatus.DISPUTED, user.id, "dispute_opened", body.reason, dispute_id=str(d.id))
    queue_event(db, [], "dispute.new", dispute_id=str(d.id))
    other = [uid for uid in job_service.participants(db, job) if uid != user.id]
    for uid in other:
        notify(db, uid, "dispute", "Dispute opened", f"A dispute was opened for {job.title}. Needora support will review it.", job_id=job.id)
    db.commit()
    return dispute_view(d)


@router.get("/disputes")
def my_disputes(user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    rows = db.scalars(select(Dispute).where(Dispute.opened_by == user.id).order_by(Dispute.created_at.desc())).all()
    return {"items": [dispute_view(d) for d in rows]}


@router.get("/disputes/{dispute_id}")
def get_dispute(dispute_id: str, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    d = db.get(Dispute, _id(dispute_id))
    if d is None:
        raise not_found("Dispute")
    job_service.job_access(db, d.job_id, user)
    notes = db.scalars(select(DisputeNote).where(DisputeNote.dispute_id == d.id, DisputeNote.is_internal.is_(False))
                       .order_by(DisputeNote.created_at)).all()
    return {**dispute_view(d), "notes": [{"id": str(n.id), "body": n.body, "mine": n.author_id == user.id,
                                         "created_at": iso(n.created_at)} for n in notes]}


@router.post("/disputes/{dispute_id}/notes", status_code=201)
def add_dispute_note(dispute_id: str, body: NoteIn, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    d = db.get(Dispute, _id(dispute_id))
    if d is None:
        raise not_found("Dispute")
    job, side = job_service.job_access(db, d.job_id, user)
    job_service.require_side(side, "customer", "pro")
    if d.status in DisputeStatus.RESOLVED:
        raise conflict("DISPUTE_CLOSED", "This dispute is already resolved.")
    paths = [m.path for m in body.media if m.path.startswith(f"{user.id}/")]
    db.add(DisputeNote(dispute_id=d.id, author_id=user.id, body=body.body, attachments=paths))
    d.evidence = [*d.evidence, *paths]
    queue_event(db, [], "dispute.updated", dispute_id=str(d.id))
    db.commit()
    return {"ok": True}
