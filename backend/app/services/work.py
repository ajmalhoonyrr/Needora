"""Lead -> booking -> visit -> quote -> work -> completion -> cash payment.

Needora flow (matches the app): the customer sees the visit fee before sending
the request, so when a professional accepts the lead the visit is booked at that
fee. After inspection the professional sends a quote for the actual work and the
customer must approve it before work starts. Any later price change is a new
quote version that needs approval again.
"""

from datetime import timedelta

from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.enums import BookingStatus, JobStatus, LeadStatus, PaymentStatus, QuoteStatus
from app.core.errors import ApiError, conflict, forbidden, not_found
from app.core.security import new_arrival_code
from app.db.base import aware
from app.db.models import Booking, Job, JobLead, JobMedia, Payment, ProfessionalProfile, Quote
from app.services.events import queue_event
from app.services.jobs import add_event, change_status, now, participants, pro_is_bookable
from app.services.notify import notify
from app.services.platform import get_setting, new_code


# ---------- leads ----------

def get_lead(db: Session, lead_id, pro: ProfessionalProfile) -> JobLead:
    lead = db.get(JobLead, lead_id)
    if lead is None or lead.professional_id != pro.id:
        raise not_found("Request")
    return lead


def mark_lead_viewed(db: Session, lead: JobLead):
    if lead.status == LeadStatus.SENT:
        lead.status = LeadStatus.VIEWED


def accept_lead(db: Session, lead: JobLead, pro: ProfessionalProfile, idempotency_key: str | None = None) -> Booking:
    job = lead.job
    if idempotency_key:
        existing = db.scalar(select(Booking).where(Booking.idempotency_key == idempotency_key))
        if existing:
            return existing
    if lead.status not in (LeadStatus.SENT, LeadStatus.VIEWED):
        raise conflict("LEAD_NOT_ACTIVE", "This request is no longer available.")
    if lead.expires_at and aware(lead.expires_at) < now():
        lead.status = LeadStatus.EXPIRED
        db.commit()
        raise conflict("LEAD_EXPIRED", "This request has expired.")
    if job.status not in (JobStatus.PENDING_MATCH, JobStatus.OFFERS_AVAILABLE) or job.assigned_professional_id:
        lead.status = LeadStatus.CANCELLED
        db.commit()
        raise conflict("JOB_TAKEN", "Another professional already took this job.")
    if not pro_is_bookable(pro):
        raise forbidden("Your account must be verified before you can accept jobs.")

    quote = Quote(
        job_id=job.id,
        professional_id=pro.id,
        version=1,
        visit_fee=job.visit_fee,
        scope="Inspection visit",
        status=QuoteStatus.ACCEPTED,
        items=[{"label": "Visit fee", "amount": job.visit_fee}],
    )
    db.add(quote)
    db.flush()
    booking = Booking(
        job_id=job.id,
        quote_id=quote.id,
        professional_id=pro.id,
        idempotency_key=idempotency_key,
        start_at=job.preferred_from,
        end_at=job.preferred_to,
        status=BookingStatus.CONFIRMED,
        arrival_code=new_arrival_code(),
    )
    db.add(booking)
    lead.status = LeadStatus.ACCEPTED
    lead.responded_at = now()
    pro.leads_answered += 1
    job.assigned_professional_id = pro.id

    # close the other leads for this job
    for other in db.scalars(select(JobLead).where(JobLead.job_id == job.id, JobLead.id != lead.id)):
        if other.status in (LeadStatus.SENT, LeadStatus.VIEWED):
            other.status = LeadStatus.CANCELLED
            queue_event(db, [other_pro_user(db, other)], "lead.closed", staff=False, lead_id=str(other.id))

    change_status(db, job, JobStatus.QUOTE_ACCEPTED, pro.user_id, "pro_accepted", professional_id=str(pro.id))
    change_status(db, job, JobStatus.BOOKED, pro.user_id, "visit_booked")
    notify(db, job.customer_id, "job", f"{pro.public_name} accepted",
           f"{pro.public_name} confirmed your visit for {job.title}.", job_id=job.id)
    return booking


def other_pro_user(db: Session, lead: JobLead):
    return db.get(ProfessionalProfile, lead.professional_id).user_id


def decline_lead(db: Session, lead: JobLead, pro: ProfessionalProfile, reason: str | None):
    if lead.status not in (LeadStatus.SENT, LeadStatus.VIEWED):
        raise conflict("LEAD_NOT_ACTIVE", "This request is no longer available.")
    lead.status = LeadStatus.DECLINED
    lead.decline_reason = reason
    lead.responded_at = now()
    pro.leads_answered += 1
    add_event(db, lead.job, pro.user_id, "lead_declined", reason, professional_id=str(pro.id))
    if lead.is_direct:
        notify(db, lead.job.customer_id, "job", f"{pro.public_name} is not available",
               "Please choose another professional for your request.", job_id=lead.job_id)


# ---------- booking / visit ----------

def booking_for(db: Session, job: Job) -> Booking:
    booking = db.scalar(select(Booking).where(Booking.job_id == job.id))
    if booking is None:
        raise conflict("NO_BOOKING", "This job does not have a booking yet.")
    return booking


def _own_booking(db: Session, job: Job, pro: ProfessionalProfile) -> Booking:
    if job.assigned_professional_id != pro.id:
        raise forbidden()
    return booking_for(db, job)


def depart(db: Session, job: Job, pro: ProfessionalProfile):
    booking = _own_booking(db, job, pro)
    if job.status != JobStatus.BOOKED:
        raise conflict("JOB_NOT_BOOKED", "This job is not waiting for a visit.")
    booking.departed_at = booking.departed_at or now()
    add_event(db, job, pro.user_id, "pro_on_the_way")
    notify(db, job.customer_id, "job", "On the way", f"{pro.public_name} is heading to your address.", job_id=job.id)


def arrive(db: Session, job: Job, pro: ProfessionalProfile, code: str | None):
    booking = _own_booking(db, job, pro)
    if job.status != JobStatus.BOOKED:
        raise conflict("JOB_NOT_BOOKED", "This job is not waiting for a visit.")
    verified = bool(code) and code == booking.arrival_code
    if code and not verified:
        raise ApiError(400, "WRONG_ARRIVAL_CODE", "The code does not match. Ask the customer for the code in their app.")
    if get_setting(db, "arrival_code_required") and not verified:
        raise ApiError(400, "ARRIVAL_CODE_REQUIRED", "Enter the 4 digit code shown in the customer's app.")
    booking.departed_at = booking.departed_at or now()
    booking.arrived_at = now()
    add_event(db, job, pro.user_id, "pro_arrived", verified=verified)
    notify(db, job.customer_id, "job", "Professional arrived", f"{pro.public_name} has reached your address.", job_id=job.id)


def access_attempt(db: Session, job: Job, pro: ProfessionalProfile, note: str):
    _own_booking(db, job, pro)
    if job.status != JobStatus.BOOKED:
        raise conflict("JOB_NOT_BOOKED", "This job is not waiting for a visit.")
    add_event(db, job, pro.user_id, "access_attempt", note or None)
    notify(db, job.customer_id, "job", "Your professional is at the door",
           f"{pro.public_name} is at your address but could not reach you. Please answer or send a message.", job_id=job.id)


def send_quote(db: Session, job: Job, pro: ProfessionalProfile, data) -> Quote:
    booking = _own_booking(db, job, pro)
    if job.status not in (JobStatus.BOOKED, JobStatus.IN_PROGRESS):
        raise conflict("QUOTE_NOT_ALLOWED", "You can only send a quote during an active job.")
    if job.status == JobStatus.BOOKED and not booking.arrived_at:
        raise conflict("NOT_ARRIVED", "Mark yourself arrived and inspect the problem before sending a quote.")

    last = db.scalar(select(Quote).where(Quote.job_id == job.id, Quote.professional_id == pro.id).order_by(Quote.version.desc()))
    for q in db.scalars(select(Quote).where(Quote.job_id == job.id, Quote.status.in_([QuoteStatus.SENT, QuoteStatus.VIEWED]))):
        q.status = QuoteStatus.REVISED
    labour = sum(i.amount for i in data.items if i.kind == "labour")
    parts = sum(i.amount for i in data.items if i.kind == "parts")
    quote = Quote(
        job_id=job.id,
        professional_id=pro.id,
        version=(last.version + 1) if last else 1,
        previous_id=last.id if last else None,
        visit_fee=job.visit_fee if data.include_visit_fee else 0,
        labour_amount=labour,
        parts_amount=parts,
        items=[i.model_dump() for i in data.items],
        scope=data.scope,
        exclusions=data.exclusions,
        note=data.note,
        estimated_minutes=data.estimated_minutes,
        valid_until=now() + timedelta(hours=get_setting(db, "quote_valid_hours")),
        status=QuoteStatus.SENT,
    )
    db.add(quote)
    db.flush()
    add_event(db, job, pro.user_id, "quote_sent", quote_id=str(quote.id), total=quote.total, version=quote.version)
    notify(db, job.customer_id, "quote", "Quote received", f"{pro.public_name} sent a quote of Rs {quote.total:,}.",
           job_id=job.id, quote_id=quote.id)
    return quote


def accept_quote(db: Session, quote: Quote, job: Job, actor_id):
    if quote.status not in (QuoteStatus.SENT, QuoteStatus.VIEWED):
        raise conflict("QUOTE_NOT_ACTIVE", "This quote is no longer active.")
    if quote.valid_until and aware(quote.valid_until) < now():
        quote.status = QuoteStatus.EXPIRED
        db.commit()
        raise conflict("QUOTE_EXPIRED", "This quote has expired. Ask the professional to send a new one.")
    booking = booking_for(db, job)
    old = db.get(Quote, booking.quote_id)
    if old and old.id != quote.id and old.status == QuoteStatus.ACCEPTED:
        old.status = QuoteStatus.REVISED
    quote.status = QuoteStatus.ACCEPTED
    booking.quote_id = quote.id
    add_event(db, job, actor_id, "quote_approved", quote_id=str(quote.id), total=quote.total)
    notify(db, quote.professional.user_id, "quote", "Quote approved",
           f"The customer approved Rs {quote.total:,}. You can start the work.", job_id=job.id)


def decline_quote(db: Session, quote: Quote, job: Job, actor_id, reason: str | None):
    if quote.status not in (QuoteStatus.SENT, QuoteStatus.VIEWED):
        raise conflict("QUOTE_NOT_ACTIVE", "This quote is no longer active.")
    quote.status = QuoteStatus.DECLINED
    quote.decline_reason = reason
    add_event(db, job, actor_id, "quote_declined", reason, quote_id=str(quote.id))
    notify(db, quote.professional.user_id, "quote", "Quote declined",
           reason or "The customer declined the quote. You can send a revised one.", job_id=job.id)


def has_pending_quote(db: Session, job: Job) -> bool:
    return bool(db.scalar(select(func.count(Quote.id)).where(
        Quote.job_id == job.id, Quote.status.in_([QuoteStatus.SENT, QuoteStatus.VIEWED]))))


def start_work(db: Session, job: Job, pro: ProfessionalProfile):
    booking = _own_booking(db, job, pro)
    if not booking.arrived_at:
        raise conflict("NOT_ARRIVED", "Mark yourself arrived first.")
    if has_pending_quote(db, job):
        raise conflict("QUOTE_PENDING", "Wait for the customer to approve your quote before starting.")
    accepted = db.get(Quote, booking.quote_id)
    if accepted is None or accepted.version == 1 and accepted.labour_amount == 0 and accepted.parts_amount == 0:
        raise conflict("QUOTE_REQUIRED", "Send a quote for the work and get it approved first.")
    booking.started_at = now()
    change_status(db, job, JobStatus.IN_PROGRESS, pro.user_id, "work_started")
    notify(db, job.customer_id, "job", "Work started", f"{pro.public_name} has started the work.", job_id=job.id)


def request_completion(db: Session, job: Job, pro: ProfessionalProfile, note: str, media: list):
    booking = _own_booking(db, job, pro)
    if has_pending_quote(db, job):
        raise conflict("QUOTE_PENDING", "A revised quote is still waiting for the customer.")
    for m in media:
        if not m.path.startswith(f"{pro.user_id}/"):
            raise forbidden("One of the photos does not belong to you.")
        db.add(JobMedia(job_id=job.id, uploaded_by=pro.user_id, storage_path=m.path, media_type=m.media_type, purpose="COMPLETION"))
    booking.completion_requested_at = now()
    booking.completion_note = note
    change_status(db, job, JobStatus.COMPLETION_REQUESTED, pro.user_id, "completion_requested", note)
    notify(db, job.customer_id, "job", "Work done", f"{pro.public_name} marked the job complete. Please confirm.", job_id=job.id)


def confirm_completion(db: Session, job: Job, actor_id) -> Payment:
    booking = booking_for(db, job)
    pro = booking.professional
    quote = db.get(Quote, booking.quote_id)
    booking.completed_at = now()
    booking.status = BookingStatus.COMPLETED
    change_status(db, job, JobStatus.COMPLETED, actor_id, "completion_confirmed")

    fee_pct = get_setting(db, "platform_fee_percent")
    fee = round(quote.total * fee_pct / 100)
    payment = Payment(
        code=new_code("TX"),
        job_id=job.id,
        booking_id=booking.id,
        customer_id=job.customer_id,
        professional_id=pro.id,
        method="CASH",
        amount=quote.total,
        platform_fee=fee,
        pro_earning=quote.total - fee,
        status=PaymentStatus.CASH_DUE,
    )
    db.add(payment)
    pro.jobs_completed += 1
    update_trust(db, pro)
    notify(db, pro.user_id, "payment", "Job completed", f"Collect Rs {quote.total:,} in cash and confirm in the app.", job_id=job.id)
    return payment


def reject_completion(db: Session, job: Job, actor_id, reason: str):
    booking_for(db, job).completion_requested_at = None
    change_status(db, job, JobStatus.IN_PROGRESS, actor_id, "completion_rejected", reason)
    pro_user = participants(db, job)[-1]
    notify(db, pro_user, "job", "Not finished yet", f"Customer says: {reason}", job_id=job.id)


# ---------- cash payment ----------

def confirm_cash(db: Session, payment: Payment, side: str, actor_id):
    if payment.status not in (PaymentStatus.CASH_DUE, PaymentStatus.CASH_CONFIRMED):
        raise conflict("PAYMENT_NOT_CASH_DUE", "This payment is not waiting for cash.")
    job = payment.job
    if side == "customer":
        payment.customer_confirmed_at = payment.customer_confirmed_at or now()
    else:
        payment.pro_confirmed_at = payment.pro_confirmed_at or now()

    # the professional receiving the cash is what settles it
    if payment.pro_confirmed_at and payment.status == PaymentStatus.CASH_DUE:
        payment.status = PaymentStatus.CASH_CONFIRMED
        payment.settled_at = now()
        if job.status == JobStatus.COMPLETED:
            change_status(db, job, JobStatus.CLOSED, actor_id, "payment_settled", amount=payment.amount)
        notify(db, job.customer_id, "payment", "Payment confirmed", f"Rs {payment.amount:,} cash received. Thank you.", job_id=job.id)
    else:
        add_event(db, job, actor_id, "cash_marked_paid", by=side)
    queue_event(db, participants(db, job), "payment.updated", payment_id=str(payment.id), status=payment.status)


def update_trust(db: Session, pro: ProfessionalProfile):
    done = pro.jobs_completed
    cancel_rate = pro.jobs_cancelled / max(done + pro.jobs_cancelled, 1)
    response = pro.leads_answered / pro.leads_received if pro.leads_received else 0.6
    rating = pro.rating_avg / 5 if pro.rating_count else 0.7
    score = 40 * rating + 25 * (1 - cancel_rate) + 20 * response + 15 * min(done / 20, 1)
    pro.trust_score = round(score)


def update_location(db: Session, pro: ProfessionalProfile, lat: float, lng: float):
    pro.live_latitude = lat
    pro.live_longitude = lng
    pro.live_updated_at = now()
    active = db.scalars(select(Job).where(Job.assigned_professional_id == pro.id, Job.status.in_([JobStatus.BOOKED, JobStatus.IN_PROGRESS])))
    customers = [j.customer_id for j in active]
    queue_event(db, customers, "pro.location", professional_id=str(pro.id), lat=lat, lng=lng)
