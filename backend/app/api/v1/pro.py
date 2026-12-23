"""Professional side: application, profile, leads, active jobs, earnings."""

import uuid
from datetime import date, datetime, timedelta, timezone

from fastapi import APIRouter, Depends, Header, Query
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.deps import current_pro
from app.core.enums import JobStatus, LeadStatus, PaymentStatus, ProStatus
from app.core.errors import ApiError, conflict, forbidden, not_found
from app.db.models import (
    Job,
    JobLead,
    Payment,
    PayoutRequest,
    PortfolioItem,
    ProfessionalDocument,
    ProfessionalProfile,
    ProfessionalServiceArea,
    ProfessionalSkill,
    Review,
    ServiceCategory,
)
from app.db.session import get_db
from app.integrations.storage import signed_url
from app.schemas.requests import (
    AreasIn,
    ArriveIn,
    CompletionIn,
    DocumentIn,
    LocationIn,
    PayoutIn,
    PortfolioIn,
    ProApplication,
    ProUpdate,
    QuoteIn,
    ReasonIn,
    ReplyIn,
    SkillsIn,
)
from app.schemas.views import iso, job_card, job_detail, lead_view, payment_view, pro_view, quote_view, review_view
from app.services import jobs as job_service
from app.services import work
from app.services.accounts import check_otp
from app.services.events import queue_event
from app.services.platform import get_setting, new_code

router = APIRouter(prefix="/pro", tags=["professional"])


def _id(value: str) -> uuid.UUID:
    try:
        return uuid.UUID(value)
    except ValueError:
        raise not_found()


# ---------- profile & application ----------

@router.get("/me")
def me(pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    data = pro_view(pro, db)
    data["cnic_number"] = pro.cnic_number
    data["date_of_birth"] = pro.date_of_birth.isoformat() if pro.date_of_birth else None
    docs = db.scalars(select(ProfessionalDocument).where(ProfessionalDocument.professional_id == pro.id)).all()
    data["documents"] = [{"id": str(d.id), "document_type": d.document_type, "review_status": d.review_status,
                          "review_note": d.review_note, "created_at": iso(d.created_at)} for d in docs]
    items = db.scalars(select(PortfolioItem).where(PortfolioItem.professional_id == pro.id)).all()
    data["portfolio"] = [{"id": str(p.id), "url": signed_url("portfolio", p.storage_path, 60), "caption": p.caption} for p in items]
    return data


@router.get("/me/status")
def status(pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    docs = db.scalars(select(ProfessionalDocument).where(ProfessionalDocument.professional_id == pro.id)).all()
    have = {d.document_type for d in docs}
    missing = [t for t in ("CNIC_FRONT", "CNIC_BACK", "SELFIE") if t not in have]
    return {
        "verification_status": pro.verification_status,
        "review_reason": pro.review_reason,
        "submitted_at": iso(pro.submitted_at),
        "missing_documents": missing,
        "can_accept_jobs": pro.verification_status == ProStatus.APPROVED,
    }


def _set_skills(db: Session, pro: ProfessionalProfile, category_ids: list):
    cats = db.scalars(select(ServiceCategory).where(ServiceCategory.id.in_(category_ids), ServiceCategory.is_active.is_(True))).all()
    if len(cats) != len(set(category_ids)):
        raise ApiError(400, "BAD_CATEGORY", "One of the categories is not available.")
    current = {s.category_id: s for s in pro.skills}
    for cid in category_ids:
        if cid not in current:
            db.add(ProfessionalSkill(professional_id=pro.id, category_id=cid, skill_status="PENDING"))
    for cid, skill in current.items():
        if cid not in category_ids:
            db.delete(skill)


def _set_areas(db: Session, pro: ProfessionalProfile, areas):
    for a in list(pro.areas):
        db.delete(a)
    for a in areas:
        db.add(ProfessionalServiceArea(professional_id=pro.id, **a.model_dump()))


@router.post("/application")
def save_application(body: ProApplication, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    if pro.verification_status in (ProStatus.APPROVED, ProStatus.SUSPENDED):
        raise conflict("ALREADY_REVIEWED", "Your application is already reviewed. Use the profile settings instead.")
    pro.public_name = body.public_name
    pro.bio = body.bio
    pro.experience_years = body.experience_years
    pro.city = body.city
    pro.vehicle = body.vehicle
    if not pro.user.full_name:
        pro.user.full_name = body.public_name
    _set_skills(db, pro, body.category_ids)
    if body.areas:
        _set_areas(db, pro, body.areas)
    db.commit()  # keep what was filled in even if submitting fails below
    db.refresh(pro)
    if body.submit:
        _submit(db, pro)
        db.commit()
    db.refresh(pro)
    return pro_view(pro, db)


def _submit(db: Session, pro: ProfessionalProfile):
    docs = {d.document_type for d in db.scalars(select(ProfessionalDocument).where(ProfessionalDocument.professional_id == pro.id))}
    missing = [t for t in ("CNIC_FRONT", "CNIC_BACK", "SELFIE") if t not in docs]
    if missing:
        raise ApiError(400, "DOCUMENTS_MISSING", "Upload your CNIC (both sides) and a selfie before submitting.")
    pro.verification_status = ProStatus.SUBMITTED
    pro.submitted_at = datetime.now(timezone.utc)
    pro.review_reason = None
    queue_event(db, [], "verification.new", professional_id=str(pro.id))


@router.post("/application/submit")
def submit_application(pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    if pro.verification_status not in (ProStatus.DRAFT, ProStatus.NEEDS_INFO, ProStatus.REJECTED):
        raise conflict("ALREADY_SUBMITTED", "Your application is already with our team.")
    if not pro.skills:
        raise ApiError(400, "SKILLS_MISSING", "Choose at least one service category.")
    _submit(db, pro)
    db.commit()
    return {"verification_status": pro.verification_status}


@router.post("/documents", status_code=201)
def add_document(body: DocumentIn, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    if not body.path.startswith(f"{pro.user_id}/"):
        raise forbidden("This file does not belong to you.")
    old = db.scalar(select(ProfessionalDocument).where(ProfessionalDocument.professional_id == pro.id,
                                                       ProfessionalDocument.document_type == body.document_type))
    if old:
        old.storage_path = body.path
        old.review_status = "PENDING"
        old.review_note = None
        old.expires_at = body.expires_at
        doc = old
    else:
        doc = ProfessionalDocument(professional_id=pro.id, document_type=body.document_type, storage_path=body.path, expires_at=body.expires_at)
        db.add(doc)
    if pro.verification_status == ProStatus.APPROVED:
        queue_event(db, [], "verification.document", professional_id=str(pro.id))
    db.commit()
    return {"id": str(doc.id), "document_type": doc.document_type, "review_status": doc.review_status}


@router.patch("/me")
def update_me(body: ProUpdate, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    changes = body.model_dump(exclude_unset=True)
    code = changes.pop("code", None)
    # before approval there is no money to protect, the first details come with the application
    approved = pro.verification_status == ProStatus.APPROVED
    if approved and "payout_method" in changes and changes["payout_method"] != pro.payout_method:
        if not code:
            raise ApiError(400, "CODE_REQUIRED", "Confirm this change with the code sent to your number.")
        check_otp(db, pro.user.phone, code)
    if any(changes.get(k) and getattr(pro, k) and changes[k] != getattr(pro, k) for k in ("cnic_number", "date_of_birth")) and approved:
        raise conflict("ALREADY_VERIFIED", "Your identity is already verified. Contact support to correct it.")
    born = changes.get("date_of_birth")
    today = date.today()
    if born and today.year - born.year - ((today.month, today.day) < (born.month, born.day)) < 18:
        raise ApiError(400, "TOO_YOUNG", "You must be at least 18 years old to work on Needora.")
    if changes.get("is_online") and pro.verification_status != ProStatus.APPROVED:
        raise forbidden("You can go online after your account is verified.")
    for key, value in changes.items():
        setattr(pro, key, value)
    queue_event(db, [], "pro.updated", professional_id=str(pro.id), is_online=pro.is_online)
    db.commit()
    return pro_view(pro, db)


@router.put("/me/skills")
def update_skills(body: SkillsIn, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    _set_skills(db, pro, body.category_ids)
    if pro.verification_status == ProStatus.APPROVED and any(s.skill_status == "PENDING" for s in pro.skills):
        queue_event(db, [], "verification.skills", professional_id=str(pro.id))
    db.commit()
    db.refresh(pro)
    return pro_view(pro, db)


@router.put("/me/areas")
def update_areas(body: AreasIn, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    _set_areas(db, pro, body.areas)
    db.commit()
    db.refresh(pro)
    return pro_view(pro, db)


@router.post("/me/portfolio", status_code=201)
def add_portfolio(body: PortfolioIn, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    if not body.path.startswith(f"{pro.user_id}/"):
        raise forbidden("This file does not belong to you.")
    if db.scalar(select(func.count(PortfolioItem.id)).where(PortfolioItem.professional_id == pro.id)) >= 12:
        raise ApiError(400, "PORTFOLIO_FULL", "You can keep up to 12 portfolio photos.")
    item = PortfolioItem(professional_id=pro.id, storage_path=body.path, caption=body.caption)
    db.add(item)
    db.commit()
    return {"id": str(item.id), "url": signed_url("portfolio", item.storage_path, 60), "caption": item.caption}


@router.delete("/me/portfolio/{item_id}")
def remove_portfolio(item_id: str, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    item = db.get(PortfolioItem, _id(item_id))
    if item is None or item.professional_id != pro.id:
        raise not_found("Photo")
    db.delete(item)
    db.commit()
    return {"ok": True}


@router.post("/location")
def location(body: LocationIn, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    work.update_location(db, pro, body.latitude, body.longitude)
    db.commit()
    return {"ok": True}


# ---------- dashboard ----------

@router.get("/dashboard")
def dashboard(pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    job_service.expire_old_leads(db)
    db.commit()
    # days are counted in Pakistan time (UTC+5), not from UTC midnight
    pk = timedelta(hours=5)
    today = (datetime.now(timezone.utc) + pk).replace(hour=0, minute=0, second=0, microsecond=0) - pk
    week_start = today - timedelta(days=(today + pk).weekday())
    settled = select(Payment).where(Payment.professional_id == pro.id, Payment.status.in_([PaymentStatus.CASH_CONFIRMED, PaymentStatus.PAID]))
    pays = db.scalars(settled.where(Payment.created_at >= week_start - timedelta(days=7))).all()
    today_total = sum(p.pro_earning for p in pays if _aware(p.created_at) >= today)
    week_total = sum(p.pro_earning for p in pays if _aware(p.created_at) >= week_start)
    last_week = sum(p.pro_earning for p in pays if week_start - timedelta(days=7) <= _aware(p.created_at) < week_start)
    daily = [0] * 7
    for p in pays:
        if _aware(p.created_at) >= week_start:
            daily[(_aware(p.created_at) + pk).weekday()] += p.pro_earning
    open_leads = db.scalars(select(JobLead).where(JobLead.professional_id == pro.id,
                                                  JobLead.status.in_([LeadStatus.SENT, LeadStatus.VIEWED]))
                            .order_by(JobLead.created_at.desc())).all()
    active = db.scalars(select(Job).where(Job.assigned_professional_id == pro.id,
                                          Job.status.in_([JobStatus.BOOKED, JobStatus.IN_PROGRESS, JobStatus.COMPLETION_REQUESTED]))).all()
    pending_cash = db.scalars(select(Payment).where(Payment.professional_id == pro.id, Payment.status == PaymentStatus.CASH_DUE)).all()
    return {
        "name": pro.public_name,
        "is_online": pro.is_online,
        "verification_status": pro.verification_status,
        "today_earnings": today_total,
        "jobs_completed_today": len([p for p in pays if _aware(p.created_at) >= today]),
        "pending_payments": len(pending_cash),
        "week_earnings": week_total,
        "week_change_percent": round((week_total - last_week) / last_week * 100) if last_week else None,
        "daily_earnings": daily,
        "new_requests": len(open_leads),
        "urgent_requests": len([l for l in open_leads if l.job.urgency != "NORMAL"]),
        "active_jobs": len(active),
        "trust_score": pro.trust_score,
        "rating": round(pro.rating_avg, 1),
        "leads": [lead_view(l) for l in open_leads[:5]],
        "active": [job_card(j, "pro") for j in active],
    }


def _aware(dt):
    return dt if dt.tzinfo else dt.replace(tzinfo=timezone.utc)


# ---------- leads ----------

@router.get("/leads")
def leads(state: str = Query("open", description="open or all"), pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    job_service.expire_old_leads(db)
    db.commit()
    q = select(JobLead).where(JobLead.professional_id == pro.id)
    if state == "open":
        q = q.where(JobLead.status.in_([LeadStatus.SENT, LeadStatus.VIEWED]))
    rows = db.scalars(q.order_by(JobLead.created_at.desc()).limit(50)).all()
    return {"items": [lead_view(l) for l in rows]}


@router.get("/leads/{lead_id}")
def lead_detail(lead_id: str, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    lead = work.get_lead(db, _id(lead_id), pro)
    work.mark_lead_viewed(db, lead)
    db.commit()
    data = lead_view(lead)
    data["job"] = job_detail(db, lead.job, "lead", ["accept_lead", "decline_lead"] if lead.status in (LeadStatus.SENT, LeadStatus.VIEWED) else [])
    return data


@router.post("/leads/{lead_id}/accept")
def accept_lead(lead_id: str, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db),
                idempotency_key: str | None = Header(default=None)):
    lead = work.get_lead(db, _id(lead_id), pro)
    booking = work.accept_lead(db, lead, pro, idempotency_key)
    db.commit()
    return _job(db, booking.job, pro)


@router.post("/leads/{lead_id}/decline")
def decline_lead(lead_id: str, body: ReasonIn, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    lead = work.get_lead(db, _id(lead_id), pro)
    work.decline_lead(db, lead, pro, body.reason)
    db.commit()
    return {"ok": True}


# ---------- jobs ----------

def _job(db: Session, job: Job, pro: ProfessionalProfile) -> dict:
    booking = db.scalar(select(work.Booking).where(work.Booking.job_id == job.id))
    pending = work.has_pending_quote(db, job)
    return job_detail(db, job, "pro", job_service.allowed_actions(job, "pro", booking, pending))


def _my_job(db: Session, job_id: str, pro: ProfessionalProfile) -> Job:
    job = db.get(Job, _id(job_id))
    if job is None or job.assigned_professional_id != pro.id:
        raise not_found("Job")
    return job


@router.get("/jobs")
def my_jobs(status: str | None = Query(None, description="active, past or a status"), pro: ProfessionalProfile = Depends(current_pro),
            db: Session = Depends(get_db)):
    q = select(Job).where(Job.assigned_professional_id == pro.id)
    if status == "active":
        q = q.where(Job.status.in_([JobStatus.BOOKED, JobStatus.IN_PROGRESS, JobStatus.COMPLETION_REQUESTED, JobStatus.DISPUTED]))
    elif status == "past":
        q = q.where(Job.status.in_([JobStatus.COMPLETED, JobStatus.CLOSED, JobStatus.CANCELLED]))
    elif status:
        q = q.where(Job.status == status)
    rows = db.scalars(q.order_by(Job.updated_at.desc()).limit(50)).all()
    items = []
    for j in rows:
        card = job_card(j, "pro")
        pay = db.scalar(select(Payment).where(Payment.job_id == j.id))
        card["payment"] = payment_view(pay, "pro") if pay else None
        items.append(card)
    return {"items": items}


@router.get("/jobs/{job_id}")
def job(job_id: str, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    return _job(db, _my_job(db, job_id, pro), pro)


@router.post("/jobs/{job_id}/depart")
def depart(job_id: str, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    j = _my_job(db, job_id, pro)
    work.depart(db, j, pro)
    db.commit()
    return _job(db, j, pro)


@router.post("/jobs/{job_id}/arrive")
def arrive(job_id: str, body: ArriveIn, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    j = _my_job(db, job_id, pro)
    work.arrive(db, j, pro, body.code)
    db.commit()
    return _job(db, j, pro)


@router.post("/jobs/{job_id}/access-attempt")
def access_attempt(job_id: str, body: ReasonIn, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    """The pro is at the address but nobody answers."""
    j = _my_job(db, job_id, pro)
    work.access_attempt(db, j, pro, body.reason.strip())
    db.commit()
    return _job(db, j, pro)


@router.post("/jobs/{job_id}/quotes", status_code=201)
def send_quote(job_id: str, body: QuoteIn, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    j = _my_job(db, job_id, pro)
    q = work.send_quote(db, j, pro, body)
    db.commit()
    return quote_view(q)


@router.post("/jobs/{job_id}/start")
def start(job_id: str, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    j = _my_job(db, job_id, pro)
    if j.status != JobStatus.BOOKED:
        raise conflict("JOB_NOT_BOOKED", "This job is not waiting to start.")
    work.start_work(db, j, pro)
    db.commit()
    return _job(db, j, pro)


@router.post("/jobs/{job_id}/request-completion")
def request_completion(job_id: str, body: CompletionIn, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    j = _my_job(db, job_id, pro)
    if j.status != JobStatus.IN_PROGRESS:
        raise conflict("JOB_NOT_IN_PROGRESS", "Start the work before marking it complete.")
    work.request_completion(db, j, pro, body.note, body.media)
    db.commit()
    return _job(db, j, pro)


# ---------- earnings ----------

@router.get("/earnings")
def earnings(pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    pays = db.scalars(select(Payment).where(Payment.professional_id == pro.id).order_by(Payment.created_at.desc())).all()
    settled = [p for p in pays if p.status in (PaymentStatus.CASH_CONFIRMED, PaymentStatus.PAID)]
    payouts = db.scalars(select(PayoutRequest).where(PayoutRequest.professional_id == pro.id).order_by(PayoutRequest.created_at.desc())).all()
    # cash jobs: the pro already holds the money, Needora's fee is what they owe.
    # online jobs (later): Needora holds the money and pays the pro out.
    online_earned = sum(p.pro_earning for p in settled if p.method != "CASH")
    paid_out = sum(p.amount for p in payouts if p.status in ("REQUESTED", "PAID"))
    fee_due = sum(p.platform_fee for p in settled if p.method == "CASH")
    return {
        "total_earned": sum(p.pro_earning for p in settled),
        "available_balance": max(online_earned - paid_out, 0),
        "platform_fee_due": fee_due,
        "min_payout_amount": get_setting(db, "min_payout_amount"),
        "transactions": [payment_view(p, "pro") for p in pays[:50]],
        "payouts": [{"id": str(p.id), "code": p.code, "amount": p.amount, "status": p.status, "note": p.note,
                     "created_at": iso(p.created_at)} for p in payouts],
    }


@router.get("/transactions/{payment_id}")
def transaction(payment_id: str, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    p = db.get(Payment, _id(payment_id))
    if p is None or p.professional_id != pro.id:
        raise not_found("Transaction")
    return payment_view(p, "pro")


@router.post("/payouts", status_code=201)
def request_payout(body: PayoutIn, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    data = earnings(pro, db)
    if body.amount < data["min_payout_amount"]:
        raise ApiError(400, "PAYOUT_TOO_SMALL", f"Minimum payout is Rs {data['min_payout_amount']:,}.")
    if body.amount > data["available_balance"]:
        raise ApiError(400, "NOT_ENOUGH_BALANCE", "This is more than your available balance.")
    if not pro.payout_method:
        raise ApiError(400, "PAYOUT_METHOD_MISSING", "Add your bank or wallet details first.")
    p = PayoutRequest(code=new_code("PO"), professional_id=pro.id, amount=body.amount, method=pro.payout_method)
    db.add(p)
    queue_event(db, [], "payout.new", payout_id=str(p.id))
    db.commit()
    return {"id": str(p.id), "code": p.code, "amount": p.amount, "status": p.status}



@router.post("/payouts/{payout_id}/cancel")
def cancel_payout(payout_id: str, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    """P-34: the pro can take back a payout request until staff pick it up."""
    p = db.get(PayoutRequest, _id(payout_id))
    if p is None or p.professional_id != pro.id:
        raise not_found("Payout")
    if p.status != "REQUESTED":
        raise ApiError(409, "PAYOUT_LOCKED", "This payout is already being processed.")
    p.status = "CANCELLED"
    p.note = "Cancelled by the professional"
    queue_event(db, [], "payout.updated", payout_id=str(p.id))
    db.commit()
    return {"id": str(p.id), "code": p.code, "amount": p.amount, "status": p.status}


# ---------- reviews ----------

@router.get("/reviews")
def reviews(pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    rows = db.scalars(select(Review).where(Review.professional_id == pro.id, Review.moderation_state != "REMOVED")
                      .order_by(Review.created_at.desc())).all()
    return {"rating": round(pro.rating_avg, 1), "count": pro.rating_count, "items": [review_view(r) for r in rows]}


@router.post("/reviews/{review_id}/reply")
def reply(review_id: str, body: ReplyIn, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    r = db.get(Review, _id(review_id))
    if r is None or r.professional_id != pro.id:
        raise not_found("Review")
    r.reply_text = body.text
    db.commit()
    return review_view(r)


@router.post("/reviews/{review_id}/report")
def report_review(review_id: str, body: ReasonIn, pro: ProfessionalProfile = Depends(current_pro), db: Session = Depends(get_db)):
    r = db.get(Review, _id(review_id))
    if r is None or r.professional_id != pro.id:
        raise not_found("Review")
    r.reported_reason = body.reason or "Reported by professional"
    r.reported_by = pro.user_id
    r.moderation_state = "FLAGGED"
    queue_event(db, [], "review.reported", review_id=str(r.id))
    db.commit()
    return review_view(r)
