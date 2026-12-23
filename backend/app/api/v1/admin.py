"""Admin portal API. Every change writes an audit row with the admin and reason."""

import csv
import io
import uuid
from datetime import datetime, timedelta, timezone

from fastapi import APIRouter, Depends, Query
from fastapi.responses import StreamingResponse
from sqlalchemy import func, or_, select
from sqlalchemy.orm import Session

from app.core.deps import require_admin, require_roles, require_staff
from app.core.enums import (
    DisputeStatus,
    JobStatus,
    LeadStatus,
    PaymentStatus,
    ProStatus,
    Role,
)
from app.core.errors import ApiError, conflict, not_found
from app.core.realtime import hub
from app.core.security import normalise_phone
from app.db.models import (
    AuditLog,
    Broadcast,
    ContentPage,
    Dispute,
    DisputeNote,
    Faq,
    Job,
    JobLead,
    JobMessage,
    NotificationTemplate,
    Payment,
    PaymentEvent,
    PayoutRequest,
    PlatformSetting,
    ProfessionalDocument,
    ProfessionalProfile,
    ProfessionalSkill,
    Profile,
    Refund,
    Review,
    ServiceCategory,
    ServiceSubcategory,
    ServiceZone,
    SupportTicket,
    TicketMessage,
    UserRole,
    WebsiteLead,
)
from app.db.session import get_db
from app.integrations.storage import signed_url
from app.schemas.requests import (
    AccountStatusIn,
    BroadcastIn,
    CategoryIn,
    DecisionIn,
    DispatchIn,
    DisputeDecisionIn,
    DisputeStatusIn,
    FaqIn,
    JobAdminActionIn,
    ChecklistIn,
    InviteIn,
    LeadStatusIn,
    NewCategoryIn,
    NoteIn,
    PricingIn,
    QuestionIn,
    ReasonOnlyIn,
    SafetyRulesIn,
    PageIn,
    PayoutDecisionIn,
    RefundDecisionIn,
    ReviewModerationIn,
    SettingIn,
    StaffIn,
    SubcategoryIn,
    TemplateIn,
    TicketReplyIn,
    ZoneIn,
)
from app.schemas.views import (
    category_view,
    dispute_view,
    iso,
    job_card,
    job_detail,
    payment_view,
    pro_card,
    pro_view,
    review_view,
    user_view,
)
from app.services import accounts, matching, work
from app.services import jobs as job_service
from app.services.events import queue_event
from app.services.notify import notify
from app.services.platform import DEFAULT_SETTINGS, all_settings, audit, get_setting, new_code, setting_problem

router = APIRouter(prefix="/admin", tags=["admin"])
staff = require_staff
admin_only = require_admin
super_admin = require_roles(Role.SUPER_ADMIN)


def _id(value: str) -> uuid.UUID:
    try:
        return uuid.UUID(value)
    except ValueError:
        raise not_found()


def _now():
    return datetime.now(timezone.utc)


def _page(q, limit: int, offset: int):
    return q.limit(limit).offset(offset)


# ---------- overview ----------

@router.get("/dashboard")
def dashboard(user: Profile = Depends(staff), db: Session = Depends(get_db)):
    today = _now().replace(hour=0, minute=0, second=0, microsecond=0)
    count = lambda q: db.scalar(q) or 0  # noqa: E731
    jobs_today = count(select(func.count(Job.id)).where(Job.created_at >= today))
    week_ago = today - timedelta(days=7)
    created_week = count(select(func.count(Job.id)).where(Job.created_at >= week_ago))
    booked_week = count(select(func.count(Job.id)).where(Job.created_at >= week_ago, Job.assigned_professional_id.isnot(None)))
    per_cat = db.execute(
        select(Job.category_name_snapshot, func.count(Job.id)).where(Job.created_at >= week_ago).group_by(Job.category_name_snapshot)
    ).all()
    daily = []
    for i in range(6, -1, -1):
        start = today - timedelta(days=i)
        daily.append({"date": start.date().isoformat(),
                      "jobs": count(select(func.count(Job.id)).where(Job.created_at >= start, Job.created_at < start + timedelta(days=1)))})
    revenue = count(select(func.sum(Payment.amount)).where(Payment.status.in_([PaymentStatus.CASH_CONFIRMED, PaymentStatus.PAID]),
                                                           Payment.created_at >= week_ago))
    fees = count(select(func.sum(Payment.platform_fee)).where(Payment.status.in_([PaymentStatus.CASH_CONFIRMED, PaymentStatus.PAID]),
                                                              Payment.created_at >= week_ago))
    return {
        "requests_today": jobs_today,
        "pending_verification": count(select(func.count(ProfessionalProfile.id)).where(
            ProfessionalProfile.verification_status.in_([ProStatus.SUBMITTED, ProStatus.UNDER_REVIEW]))),
        "active_bookings": count(select(func.count(Job.id)).where(Job.status.in_(list(JobStatus.ACTIVE)))),
        "unassigned_requests": count(select(func.count(Job.id)).where(Job.status.in_([JobStatus.PENDING_MATCH, JobStatus.OFFERS_AVAILABLE]))),
        "open_disputes": count(select(func.count(Dispute.id)).where(Dispute.status.notin_(list(DisputeStatus.RESOLVED)))),
        "cancellations_week": count(select(func.count(Job.id)).where(Job.status == JobStatus.CANCELLED, Job.updated_at >= week_ago)),
        "conversion_week": round(booked_week / created_week * 100) if created_week else 0,
        "payment_exceptions": count(select(func.count(Payment.id)).where(Payment.status.in_([PaymentStatus.FAILED, PaymentStatus.REFUND_PENDING]))),
        "cash_due": count(select(func.count(Payment.id)).where(Payment.status == PaymentStatus.CASH_DUE)),
        "online_pros": count(select(func.count(ProfessionalProfile.id)).where(ProfessionalProfile.is_online.is_(True))),
        "customers": count(select(func.count(UserRole.id)).where(UserRole.role_code == Role.CUSTOMER)),
        "professionals": count(select(func.count(ProfessionalProfile.id)).where(ProfessionalProfile.verification_status == ProStatus.APPROVED)),
        "revenue_week": revenue,
        "platform_fees_week": fees,
        "open_tickets": count(select(func.count(SupportTicket.id)).where(SupportTicket.status == "OPEN")),
        "new_website_leads": count(select(func.count(WebsiteLead.id)).where(WebsiteLead.status == "NEW")),
        "category_usage": [{"category": c, "jobs": n} for c, n in per_cat],
        "jobs_per_day": daily,
        "ai_fallback_rate": None,  # AI module pending
        "live_connections": hub.online_count(),
    }


@router.get("/live")
def live_map(user: Profile = Depends(staff), db: Session = Depends(get_db)):
    pros = db.scalars(select(ProfessionalProfile).where(ProfessionalProfile.is_online.is_(True))).all()
    jobs = db.scalars(select(Job).where(Job.status.in_([*JobStatus.ACTIVE, JobStatus.PENDING_MATCH, JobStatus.OFFERS_AVAILABLE, JobStatus.DISPUTED]))).all()
    return {
        "pros": [{"id": str(p.id), "name": p.public_name, "lat": p.live_latitude or p.base_latitude,
                  "lng": p.live_longitude or p.base_longitude, "updated_at": iso(p.live_updated_at)} for p in pros],
        "jobs": [{**job_card(j, "staff"), "lat": j.latitude, "lng": j.longitude,
                  "kind": "alert" if j.status == JobStatus.DISPUTED or j.urgency == "EMERGENCY"
                  else "unassigned" if not j.assigned_professional_id else "job"} for j in jobs],
    }


# ---------- people ----------

@router.get("/customers")
def customers(search: str | None = None, status: str | None = None, limit: int = Query(50, le=200), offset: int = 0,
              user: Profile = Depends(staff), db: Session = Depends(get_db)):
    q = select(Profile).join(UserRole).where(UserRole.role_code == Role.CUSTOMER)
    if search:
        like = f"%{search}%"
        q = q.where(or_(Profile.full_name.ilike(like), Profile.phone.ilike(like), Profile.city.ilike(like)))
    if status:
        q = q.where(Profile.account_status == status)
    rows = db.scalars(_page(q.order_by(Profile.created_at.desc()), limit, offset)).all()
    items = []
    for c in rows:
        jobs = db.scalar(select(func.count(Job.id)).where(Job.customer_id == c.id)) or 0
        spent = db.scalar(select(func.sum(Payment.amount)).where(Payment.customer_id == c.id,
                                                                  Payment.status.in_([PaymentStatus.CASH_CONFIRMED, PaymentStatus.PAID]))) or 0
        disputes = db.scalar(select(func.count(Dispute.id)).join(Job).where(Job.customer_id == c.id)) or 0
        items.append({**user_view(c), "jobs": jobs, "spent": spent, "disputes": disputes,
                      "deletion_requested": c.deletion_requested_at is not None})
    return {"items": items}


@router.get("/customers/{user_id}")
def customer(user_id: str, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    c = db.get(Profile, _id(user_id))
    if c is None:
        raise not_found("Customer")
    jobs = db.scalars(select(Job).where(Job.customer_id == c.id).order_by(Job.created_at.desc()).limit(50)).all()
    pays = db.scalars(select(Payment).where(Payment.customer_id == c.id).order_by(Payment.created_at.desc())).all()
    tickets = db.scalars(select(SupportTicket).where(SupportTicket.user_id == c.id)).all()
    spent = sum(p.amount for p in pays if p.status in (PaymentStatus.CASH_CONFIRMED, PaymentStatus.PAID))
    counts = {"jobs_count": db.scalar(select(func.count(Job.id)).where(Job.customer_id == c.id)) or 0, "spent": spent,
              "disputes_count": db.scalar(select(func.count(Dispute.id)).join(Job).where(Job.customer_id == c.id)) or 0}
    return {**user_view(c), **counts, "jobs": [job_card(j, "staff") for j in jobs], "payments": [payment_view(p, "staff") for p in pays],
            "tickets": [{"id": str(t.id), "code": t.code, "subject": t.subject, "status": t.status} for t in tickets],
            "deletion_requested_at": iso(c.deletion_requested_at)}


@router.patch("/users/{user_id}/status")
def set_account_status(user_id: str, body: AccountStatusIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    target = db.get(Profile, _id(user_id))
    if target is None:
        raise not_found("User")
    if target.id == user.id:
        raise conflict("SELF_CHANGE", "You cannot change your own account status.")
    old = target.account_status
    target.account_status = body.status
    target.status_reason = body.reason
    pro = db.scalar(select(ProfessionalProfile).where(ProfessionalProfile.user_id == target.id))
    if pro and body.status != "ACTIVE":
        pro.is_online = False
    audit(db, user.id, "account_status", "user", target.id, body.reason, old=old, new=body.status)
    queue_event(db, [target.id], "account.updated", status=body.status)
    db.commit()
    return user_view(target)


# ---------- professionals & verification ----------

def _pro_admin(db: Session, pro: ProfessionalProfile) -> dict:
    data = pro_view(pro, db)
    data["cnic_number"] = pro.cnic_number
    data["date_of_birth"] = pro.date_of_birth.isoformat() if pro.date_of_birth else None
    docs = db.scalars(select(ProfessionalDocument).where(ProfessionalDocument.professional_id == pro.id)).all()
    data["documents"] = [{"id": str(d.id), "document_type": d.document_type, "review_status": d.review_status,
                          "review_note": d.review_note, "url": signed_url("professional-docs", d.storage_path, 5),
                          "expires_at": iso(d.expires_at), "created_at": iso(d.created_at)} for d in docs]
    earned = db.scalar(select(func.sum(Payment.pro_earning)).where(Payment.professional_id == pro.id,
                                                                    Payment.status.in_([PaymentStatus.CASH_CONFIRMED, PaymentStatus.PAID]))) or 0
    data["earnings_total"] = earned
    data["disputes"] = db.scalar(select(func.count(Dispute.id)).join(Job).where(Job.assigned_professional_id == pro.id)) or 0
    data["account_status"] = pro.user.account_status
    history = db.scalars(select(AuditLog).where(AuditLog.target_type == "professional", AuditLog.target_id == str(pro.id))
                         .order_by(AuditLog.created_at)).all()
    data["review_history"] = [{"action": a.action, "reason": a.reason, "meta": a.meta, "created_at": iso(a.created_at)} for a in history]
    return data


@router.get("/professionals")
def professionals(status: str | None = None, search: str | None = None, category_id: str | None = None,
                  limit: int = Query(50, le=200), offset: int = 0, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    q = select(ProfessionalProfile).join(Profile, ProfessionalProfile.user_id == Profile.id)
    if status:
        q = q.where(ProfessionalProfile.verification_status.in_(status.split(",")))
    if search:
        like = f"%{search}%"
        q = q.where(or_(ProfessionalProfile.public_name.ilike(like), Profile.phone.ilike(like), ProfessionalProfile.city.ilike(like)))
    if category_id:
        q = q.where(ProfessionalProfile.id.in_(select(ProfessionalSkill.professional_id).where(ProfessionalSkill.category_id == _id(category_id))))
    rows = db.scalars(_page(q.order_by(ProfessionalProfile.created_at.desc()), limit, offset)).unique().all()
    return {"items": [{**pro_view(p, db), "account_status": p.user.account_status} for p in rows]}


@router.get("/verification")
def verification_queue(user: Profile = Depends(staff), db: Session = Depends(get_db)):
    rows = db.scalars(select(ProfessionalProfile).where(ProfessionalProfile.verification_status.in_(
        [ProStatus.SUBMITTED, ProStatus.UNDER_REVIEW, ProStatus.NEEDS_INFO])).order_by(ProfessionalProfile.submitted_at)).all()
    items = []
    for p in rows:
        waited = (_now() - (p.submitted_at if p.submitted_at and p.submitted_at.tzinfo else (p.submitted_at or _now()).replace(tzinfo=timezone.utc))).total_seconds() / 3600
        docs = db.scalars(select(ProfessionalDocument).where(ProfessionalDocument.professional_id == p.id)).all()
        items.append({**pro_view(p, db), "waiting_hours": round(waited, 1), "over_sla": waited > 48,
                      "documents_uploaded": len(docs), "documents_approved": sum(1 for x in docs if x.review_status == "APPROVED"),
                      "reviewer_id": str(p.reviewed_by) if p.reviewed_by else None})
    return {"items": items}


@router.get("/professionals/{pro_id}")
def professional(pro_id: str, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    pro = db.get(ProfessionalProfile, _id(pro_id))
    if pro is None:
        raise not_found("Professional")
    data = _pro_admin(db, pro)
    jobs = db.scalars(select(Job).where(Job.assigned_professional_id == pro.id).order_by(Job.created_at.desc()).limit(30)).all()
    data["jobs"] = [job_card(j, "staff") for j in jobs]
    return data


@router.post("/professionals/{pro_id}/start-review")
def start_review(pro_id: str, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    pro = db.get(ProfessionalProfile, _id(pro_id))
    if pro is None:
        raise not_found("Professional")
    if pro.verification_status != ProStatus.SUBMITTED:
        raise conflict("NOT_SUBMITTED", "This application is not waiting for review.")
    pro.verification_status = ProStatus.UNDER_REVIEW
    pro.reviewed_by = user.id
    audit(db, user.id, "verification_started", "professional", pro.id)
    queue_event(db, [pro.user_id], "verification.updated", status=pro.verification_status)
    db.commit()
    return _pro_admin(db, pro)


@router.post("/professionals/{pro_id}/decision")
def decide(pro_id: str, body: DecisionIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    pro = db.get(ProfessionalProfile, _id(pro_id))
    if pro is None:
        raise not_found("Professional")
    if body.decision != "APPROVE" and len(body.reason.strip()) < 3:
        raise ApiError(400, "REASON_REQUIRED", "Write a reason for this decision.")
    old = pro.verification_status
    title, text = "", ""
    if body.decision == "APPROVE":
        if old not in (ProStatus.SUBMITTED, ProStatus.UNDER_REVIEW, ProStatus.NEEDS_INFO, ProStatus.REJECTED):
            raise conflict("NOT_REVIEWABLE", "This application cannot be approved from its current state.")
        approve = set(body.approved_category_ids or [s.category_id for s in pro.skills])
        for s in pro.skills:
            s.skill_status = "APPROVED" if s.category_id in approve else "REJECTED"
        for d in db.scalars(select(ProfessionalDocument).where(ProfessionalDocument.professional_id == pro.id)):
            if d.review_status == "PENDING":
                d.review_status = "APPROVED"
        pro.verification_status = ProStatus.APPROVED
        pro.approved_at = _now()
        title, text = "You are verified", "Your Needora professional account is approved. Go online to receive jobs."
    elif body.decision == "REJECT":
        pro.verification_status = ProStatus.REJECTED
        title, text = "Application not approved", body.reason
    elif body.decision == "NEEDS_INFO":
        pro.verification_status = ProStatus.NEEDS_INFO
        title, text = "More information needed", body.reason
    elif body.decision == "SUSPEND":
        pro.verification_status = ProStatus.SUSPENDED
        pro.is_online = False
        title, text = "Account suspended", body.reason
    elif body.decision == "REINSTATE":
        if old != ProStatus.SUSPENDED:
            raise conflict("NOT_SUSPENDED", "This professional is not suspended.")
        pro.verification_status = ProStatus.APPROVED
        title, text = "Account reinstated", "You can receive jobs again."
    pro.review_reason = body.reason or None
    pro.reviewed_by = user.id
    audit(db, user.id, f"verification_{body.decision.lower()}", "professional", pro.id, body.reason, old=old, new=pro.verification_status)
    notify(db, pro.user_id, "verification", title, text)
    queue_event(db, [pro.user_id], "verification.updated", status=pro.verification_status)
    db.commit()
    return _pro_admin(db, pro)


@router.post("/documents/{doc_id}/review")
def review_document(doc_id: str, body: dict, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    d = db.get(ProfessionalDocument, _id(doc_id))
    if d is None:
        raise not_found("Document")
    status = body.get("status")
    if status not in ("APPROVED", "REJECTED", "PENDING"):
        raise ApiError(400, "BAD_STATUS", "Status must be APPROVED, REJECTED or PENDING.")
    d.review_status = status
    d.review_note = body.get("note")
    audit(db, user.id, "document_review", "professional", d.professional_id, body.get("note"), document=d.document_type, status=status)
    pro = db.get(ProfessionalProfile, d.professional_id)
    queue_event(db, [pro.user_id], "verification.document", professional_id=str(pro.id))
    db.commit()
    return {"id": str(d.id), "review_status": d.review_status, "review_note": d.review_note}


# ---------- catalogue ----------

@router.get("/categories")
def categories(user: Profile = Depends(staff), db: Session = Depends(get_db)):
    rows = db.scalars(select(ServiceCategory).order_by(ServiceCategory.sort_order)).all()
    items = []
    for c in rows:
        data = category_view(c)
        data["synonyms"] = c.synonyms
        data["jobs_total"] = db.scalar(select(func.count(Job.id)).where(Job.category_id == c.id)) or 0
        data["pros_approved"] = db.scalar(
            select(func.count(ProfessionalSkill.id)).join(ProfessionalProfile, ProfessionalSkill.professional_id == ProfessionalProfile.id)
            .where(ProfessionalSkill.category_id == c.id, ProfessionalSkill.skill_status == "APPROVED",
                   ProfessionalProfile.verification_status == ProStatus.APPROVED)) or 0
        items.append(data)
    return {"items": items}


@router.patch("/categories/{category_id}")
def edit_category(category_id: str, body: CategoryIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    c = db.get(ServiceCategory, _id(category_id))
    if c is None:
        raise not_found("Category")
    changes = body.model_dump(exclude_unset=True, exclude={"reason"})
    if changes.get("is_active") is False and c.is_active:
        # never delete a category: old jobs and AI labels still point at it
        open_jobs = db.scalar(select(func.count(Job.id)).where(Job.category_id == c.id, Job.status.in_(list(JobStatus.OPEN))))
        if open_jobs:
            raise conflict("CATEGORY_IN_USE", f"{open_jobs} open requests still use this category.")
    for k, v in changes.items():
        setattr(c, k, v)
    audit(db, user.id, "category_update", "category", c.id, body.reason, changes={k: str(v) for k, v in changes.items()})
    queue_event(db, [], "catalogue.updated", category_id=str(c.id))
    from app.core.realtime import PUBLIC_CHANNEL

    hub.publish([PUBLIC_CHANNEL], {"type": "catalogue.updated"})
    db.commit()
    return category_view(c)


@router.post("/categories/{category_id}/subcategories", status_code=201)
def add_subcategory(category_id: str, body: SubcategoryIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    c = db.get(ServiceCategory, _id(category_id))
    if c is None:
        raise not_found("Category")
    slug = "-".join(body.name.lower().split())
    s = ServiceSubcategory(category_id=c.id, slug=slug, name=body.name, is_active=body.is_active, sort_order=len(c.subcategories) + 1)
    db.add(s)
    audit(db, user.id, "subcategory_add", "category", c.id, None, name=body.name)
    queue_event(db, [], "catalogue.updated", category_id=str(c.id))
    db.commit()
    db.refresh(c)
    return category_view(c)


@router.patch("/subcategories/{sub_id}")
def edit_subcategory(sub_id: str, body: SubcategoryIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    s = db.get(ServiceSubcategory, _id(sub_id))
    if s is None:
        raise not_found("Subcategory")
    s.name = body.name
    s.is_active = body.is_active
    audit(db, user.id, "subcategory_update", "category", s.category_id, None, name=body.name, active=body.is_active)
    queue_event(db, [], "catalogue.updated", category_id=str(s.category_id))
    db.commit()
    return {"id": str(s.id), "name": s.name, "is_active": s.is_active}


@router.get("/zones")
def zones(user: Profile = Depends(staff), db: Session = Depends(get_db)):
    rows = db.scalars(select(ServiceZone).order_by(ServiceZone.city, ServiceZone.name)).all()
    return {"items": [{"id": str(z.id), "city": z.city, "name": z.name, "latitude": z.latitude, "longitude": z.longitude,
                       "is_active": z.is_active} for z in rows]}


@router.post("/zones", status_code=201)
def add_zone(body: ZoneIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    z = ServiceZone(**body.model_dump())
    db.add(z)
    audit(db, user.id, "zone_add", "zone", body.name)
    queue_event(db, [], "catalogue.updated")
    db.commit()
    return {"id": str(z.id), **body.model_dump()}


@router.patch("/zones/{zone_id}")
def edit_zone(zone_id: str, body: ZoneIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    z = db.get(ServiceZone, _id(zone_id))
    if z is None:
        raise not_found("Zone")
    for k, v in body.model_dump().items():
        setattr(z, k, v)
    audit(db, user.id, "zone_update", "zone", z.id)
    queue_event(db, [], "catalogue.updated")
    db.commit()
    return {"id": str(z.id), **body.model_dump()}


# ---------- jobs ----------

@router.get("/jobs")
def jobs(status: str | None = None, search: str | None = None, category_id: str | None = None,
         date_from: datetime | None = Query(None, alias="from"), date_to: datetime | None = Query(None, alias="to"),
         limit: int = Query(50, le=500), offset: int = 0, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    q = select(Job)
    if date_from:
        q = q.where(Job.created_at >= date_from)
    if date_to:
        q = q.where(Job.created_at < date_to)
    if status:
        q = q.where(Job.status.in_(status.split(",")))
    if category_id:
        q = q.where(Job.category_id == _id(category_id))
    if search:
        like = f"%{search}%"
        q = q.where(or_(Job.code.ilike(like), Job.title.ilike(like), Job.area.ilike(like)))
    rows = db.scalars(_page(q.order_by(Job.created_at.desc()), limit, offset)).all()
    items = []
    for j in rows:
        card = job_card(j, "staff")
        card["customer"] = {"id": str(j.customer_id), "name": j.customer.full_name}
        pro = db.get(ProfessionalProfile, j.assigned_professional_id) if j.assigned_professional_id else None
        card["professional"] = {"id": str(pro.id), "name": pro.public_name} if pro else None
        pay = db.scalar(select(Payment).where(Payment.job_id == j.id))
        card["amount"] = pay.amount if pay else None
        card["messages"] = db.scalar(select(func.count(JobMessage.id)).where(JobMessage.job_id == j.id)) or 0
        items.append(card)
    total = db.scalar(select(func.count()).select_from(q.subquery()))
    return {"items": items, "total": total}


@router.get("/jobs/{job_id}")
def job(job_id: str, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    j = db.get(Job, _id(job_id))
    if j is None:
        raise not_found("Job")
    data = job_detail(db, j, "staff", [])
    leads = db.scalars(select(JobLead).where(JobLead.job_id == j.id).order_by(JobLead.created_at)).all()
    data["leads"] = [{"id": str(l.id), "professional_id": str(l.professional_id),
                      "professional": db.get(ProfessionalProfile, l.professional_id).public_name, "status": l.status,
                      "is_direct": l.is_direct, "score": l.score, "distance_km": l.distance_km, "created_at": iso(l.created_at)}
                     for l in leads]
    data["message_count"] = db.scalar(select(func.count(JobMessage.id)).where(JobMessage.job_id == j.id)) or 0
    return data


@router.get("/jobs/{job_id}/candidates")
def candidates(job_id: str, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    j = db.get(Job, _id(job_id))
    if j is None:
        raise not_found("Job")
    rows = matching.candidates(db, j, include_offline=True)
    return {"items": [pro_card(r["pro"], r["distance_km"], r["score"]) for r in rows]}


@router.post("/jobs/{job_id}/dispatch")
def dispatch(job_id: str, body: DispatchIn, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    j = db.get(Job, _id(job_id))
    if j is None:
        raise not_found("Job")
    pro = db.get(ProfessionalProfile, body.professional_id)
    if pro is None:
        raise not_found("Professional")
    lead = matching.send_lead(db, j, pro, direct=True, actor_id=user.id)
    audit(db, user.id, "job_dispatch", "job", j.id, body.reason, professional_id=str(pro.id))
    db.commit()
    return {"ok": True, "lead_id": str(lead.id)}


@router.post("/jobs/{job_id}/action")
def job_action(job_id: str, body: JobAdminActionIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    j = db.get(Job, _id(job_id))
    if j is None:
        raise not_found("Job")
    if body.action == "note":
        job_service.add_event(db, j, user.id, "admin_note", body.reason)
    elif body.action == "cancel":
        job_service.cancel_job(db, j, user, "staff", body.reason)
    elif body.action == "close":
        job_service.change_status(db, j, JobStatus.CLOSED, user.id, "admin_closed", body.reason)
    elif body.action == "expire":
        job_service.change_status(db, j, JobStatus.EXPIRED, user.id, "admin_expired", body.reason)
    audit(db, user.id, f"job_{body.action}", "job", j.id, body.reason)
    db.commit()
    return job(job_id, user, db)


# ---------- disputes ----------

@router.get("/disputes")
def disputes(status: str | None = None, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    q = select(Dispute)
    if status == "open":
        q = q.where(Dispute.status.notin_(list(DisputeStatus.RESOLVED)))
    elif status:
        q = q.where(Dispute.status == status)
    rows = db.scalars(q.order_by(Dispute.created_at.desc())).all()
    items = []
    for d in rows:
        pay = db.scalar(select(Payment).where(Payment.job_id == d.job_id))
        pro = db.get(ProfessionalProfile, d.job.assigned_professional_id) if d.job.assigned_professional_id else None
        items.append({**dispute_view(d), "amount": pay.amount if pay else None, "professional_name": pro.public_name if pro else None,
                      "age_hours": round((_now() - (d.created_at if d.created_at.tzinfo else d.created_at.replace(tzinfo=timezone.utc))).total_seconds() / 3600, 1)})
    return {"items": items}


@router.get("/disputes/{dispute_id}")
def dispute(dispute_id: str, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    d = db.get(Dispute, _id(dispute_id))
    if d is None:
        raise not_found("Dispute")
    notes = db.scalars(select(DisputeNote).where(DisputeNote.dispute_id == d.id).order_by(DisputeNote.created_at)).all()
    authors = {n.author_id: db.get(Profile, n.author_id) for n in notes}
    pay = db.scalar(select(Payment).where(Payment.job_id == d.job_id))
    return {
        **dispute_view(d),
        "job": job_detail(db, d.job, "staff", []),
        "payment": payment_view(pay, "staff") if pay else None,
        "notes": [{"id": str(n.id), "body": n.body, "is_internal": n.is_internal, "author": authors[n.author_id].full_name,
                   "author_roles": authors[n.author_id].role_codes,
                   "attachments": [signed_url("support-evidence", p) for p in n.attachments], "created_at": iso(n.created_at)}
                  for n in notes],
    }


@router.post("/disputes/{dispute_id}/status")
def dispute_status(dispute_id: str, body: DisputeStatusIn, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    d = db.get(Dispute, _id(dispute_id))
    if d is None:
        raise not_found("Dispute")
    if d.status in DisputeStatus.RESOLVED:
        raise conflict("DISPUTE_CLOSED", "This dispute is already resolved.")
    d.status = body.status
    if body.assign_to_me:
        d.assigned_to = user.id
    if body.note:
        db.add(DisputeNote(dispute_id=d.id, author_id=user.id, body=body.note, is_internal=False))
    audit(db, user.id, "dispute_status", "dispute", d.id, body.note, status=body.status)
    for uid in job_service.participants(db, d.job):
        if body.status == "EVIDENCE_REQUESTED":
            notify(db, uid, "dispute", "Evidence requested", body.note or "Please add photos or details to your dispute.", job_id=d.job_id)
    queue_event(db, job_service.participants(db, d.job), "dispute.updated", dispute_id=str(d.id))
    db.commit()
    return dispute(dispute_id, user, db)


@router.post("/disputes/{dispute_id}/notes", status_code=201)
def dispute_note(dispute_id: str, body: NoteIn, internal: bool = True, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    d = db.get(Dispute, _id(dispute_id))
    if d is None:
        raise not_found("Dispute")
    db.add(DisputeNote(dispute_id=d.id, author_id=user.id, body=body.body, is_internal=internal))
    if not internal:
        queue_event(db, job_service.participants(db, d.job), "dispute.updated", dispute_id=str(d.id))
    db.commit()
    return {"ok": True}


@router.post("/disputes/{dispute_id}/decision")
def dispute_decision(dispute_id: str, body: DisputeDecisionIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    d = db.get(Dispute, _id(dispute_id))
    if d is None:
        raise not_found("Dispute")
    if d.status in DisputeStatus.RESOLVED:
        raise conflict("DISPUTE_CLOSED", "This dispute is already resolved.")
    pay = db.scalar(select(Payment).where(Payment.job_id == d.job_id))
    if body.refund_amount:
        if pay is None:
            raise conflict("NO_PAYMENT", "There is no payment to refund for this job.")
        if body.refund_amount > pay.amount - pay.refunded_amount:
            raise ApiError(400, "REFUND_TOO_HIGH", "Refund cannot be more than what the customer paid.")
        db.add(Refund(code=new_code("RF"), payment_id=pay.id, dispute_id=d.id, amount=body.refund_amount,
                      reason=body.resolution, approved_by=user.id))
        pay.status = PaymentStatus.REFUND_PENDING
        db.add(PaymentEvent(payment_id=pay.id, event_type="refund_requested", note=body.resolution, actor_id=user.id))
    d.status = body.outcome
    d.resolution = body.resolution
    d.refund_amount = body.refund_amount
    d.resolved_at = _now()
    d.assigned_to = d.assigned_to or user.id
    job_service.change_status(db, d.job, body.job_status_after, user.id, "dispute_resolved", body.resolution, outcome=body.outcome)
    audit(db, user.id, "dispute_decision", "dispute", d.id, body.resolution, outcome=body.outcome, refund=body.refund_amount)
    for uid in job_service.participants(db, d.job):
        notify(db, uid, "dispute", "Dispute resolved", body.resolution[:140], job_id=d.job_id)
    db.commit()
    return dispute(dispute_id, user, db)


# ---------- money ----------

@router.get("/payments")
def payments(status: str | None = None, method: str | None = None, limit: int = Query(50, le=200), offset: int = 0,
             user: Profile = Depends(staff), db: Session = Depends(get_db)):
    q = select(Payment)
    if status:
        q = q.where(Payment.status.in_(status.split(",")))
    if method:
        q = q.where(Payment.method == method)
    rows = db.scalars(_page(q.order_by(Payment.created_at.desc()), limit, offset)).all()
    return {"items": [{**payment_view(p, "staff"), "customer_id": str(p.customer_id), "professional_id": str(p.professional_id)} for p in rows]}


@router.get("/payments/{payment_id}")
def payment(payment_id: str, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    p = db.get(Payment, _id(payment_id))
    if p is None:
        raise not_found("Payment")
    events = db.scalars(select(PaymentEvent).where(PaymentEvent.payment_id == p.id).order_by(PaymentEvent.created_at)).all()
    refunds = db.scalars(select(Refund).where(Refund.payment_id == p.id)).all()
    return {**payment_view(p, "staff"), "customer_id": str(p.customer_id), "professional_id": str(p.professional_id),
            "provider": p.provider, "provider_ref": p.provider_ref,
            "events": [{"event_type": e.event_type, "note": e.note, "created_at": iso(e.created_at)} for e in events],
            "refunds": [_refund(r) for r in refunds]}


def _refund(r: Refund) -> dict:
    return {"id": str(r.id), "code": r.code, "payment_id": str(r.payment_id), "dispute_id": str(r.dispute_id) if r.dispute_id else None,
            "amount": r.amount, "reason": r.reason, "status": r.status, "created_at": iso(r.created_at)}


@router.get("/refunds")
def refunds(user: Profile = Depends(staff), db: Session = Depends(get_db)):
    rows = db.scalars(select(Refund).order_by(Refund.created_at.desc())).all()
    return {"items": [_refund(r) for r in rows]}


@router.post("/refunds/{refund_id}/decision")
def refund_decision(refund_id: str, body: RefundDecisionIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    r = db.get(Refund, _id(refund_id))
    if r is None:
        raise not_found("Refund")
    pay = db.get(Payment, r.payment_id)
    r.status = body.status
    if body.status == "PAID":
        # cash refunds are handed back by the team; record it, never fake a gateway refund
        pay.refunded_amount += r.amount
        pay.status = PaymentStatus.REFUNDED if pay.refunded_amount >= pay.amount else PaymentStatus.PARTIALLY_REFUNDED
    elif body.status == "REJECTED":
        pay.status = PaymentStatus.CASH_CONFIRMED if pay.method == "CASH" else PaymentStatus.PAID
    db.add(PaymentEvent(payment_id=pay.id, event_type=f"refund_{body.status.lower()}", note=body.reason, actor_id=user.id))
    audit(db, user.id, "refund_decision", "refund", r.id, body.reason, status=body.status, amount=r.amount)
    queue_event(db, [pay.customer_id], "payment.updated", payment_id=str(pay.id), status=pay.status)
    db.commit()
    return _refund(r)


@router.get("/payouts")
def payouts(status: str | None = None, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    q = select(PayoutRequest)
    if status:
        q = q.where(PayoutRequest.status == status)
    rows = db.scalars(q.order_by(PayoutRequest.created_at.desc())).all()
    # balances built from practice payments must never be paid out with real money
    test_pros = set(db.scalars(select(Payment.professional_id).where(Payment.provider == "test", Payment.status == PaymentStatus.PAID)))
    return {"items": [{"id": str(p.id), "code": p.code, "professional": p.professional.public_name, "professional_id": str(p.professional_id),
                       "amount": p.amount, "method": p.method, "status": p.status, "note": p.note, "test_money": p.professional_id in test_pros,
                       "created_at": iso(p.created_at)} for p in rows]}


@router.post("/payouts/{payout_id}/decision")
def payout_decision(payout_id: str, body: PayoutDecisionIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    p = db.get(PayoutRequest, _id(payout_id))
    if p is None:
        raise not_found("Payout")
    if p.status != "REQUESTED":
        raise conflict("PAYOUT_DONE", "This payout was already processed.")
    p.status = body.status
    p.note = body.note
    p.processed_by = user.id
    audit(db, user.id, "payout_decision", "payout", p.id, body.note, status=body.status, amount=p.amount)
    queue_event(db, [p.professional.user_id], "payout.updated", payout_id=str(p.id), status=p.status)
    notify(db, p.professional.user_id, "payment", "Payout " + ("sent" if body.status == "PAID" else "rejected"),
           f"Rs {p.amount:,}. {body.note}".strip())
    db.commit()
    return {"id": str(p.id), "status": p.status}


# ---------- ratings ----------

@router.get("/reviews")
def reviews(state: str | None = None, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    q = select(Review)
    if state:
        q = q.where(Review.moderation_state == state)
    rows = db.scalars(q.order_by(Review.created_at.desc()).limit(200)).all()
    items = []
    for r in rows:
        pro = db.get(ProfessionalProfile, r.professional_id)
        items.append({**review_view(r), "professional": pro.public_name, "professional_id": str(pro.id),
                      "reported_reason": r.reported_reason})
    return {"items": items}


@router.post("/reviews/{review_id}/moderate")
def moderate(review_id: str, body: ReviewModerationIn, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    r = db.get(Review, _id(review_id))
    if r is None:
        raise not_found("Review")
    pro = db.get(ProfessionalProfile, r.professional_id)
    if body.state == "REMOVED" and r.moderation_state != "REMOVED" and pro.rating_count:
        # take the rating back out of the average
        total = pro.rating_avg * pro.rating_count - r.rating
        pro.rating_count -= 1
        pro.rating_avg = total / pro.rating_count if pro.rating_count else 0
    r.moderation_state = body.state
    work.update_trust(db, pro)
    audit(db, user.id, "review_moderation", "review", r.id, body.reason, state=body.state)
    queue_event(db, [pro.user_id], "review.updated", review_id=str(r.id))
    db.commit()
    return review_view(r)


# ---------- support tickets ----------

@router.get("/tickets")
def tickets(status: str | None = None, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    q = select(SupportTicket)
    if status:
        q = q.where(SupportTicket.status == status)
    rows = db.scalars(q.order_by(SupportTicket.updated_at.desc())).all()
    return {"items": [{"id": str(t.id), "code": t.code, "topic": t.topic, "subject": t.subject, "status": t.status, "priority": t.priority,
                       "user": db.get(Profile, t.user_id).full_name, "user_id": str(t.user_id), "created_at": iso(t.created_at)} for t in rows]}


@router.get("/tickets/{ticket_id}")
def ticket(ticket_id: str, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    from app.api.v1.support import ticket_view

    t = db.get(SupportTicket, _id(ticket_id))
    if t is None:
        raise not_found("Ticket")
    msgs = db.scalars(select(TicketMessage).where(TicketMessage.ticket_id == t.id).order_by(TicketMessage.created_at)).all()
    return {**ticket_view(t, msgs), "user": user_view(db.get(Profile, t.user_id))}


@router.post("/tickets/{ticket_id}/reply")
def ticket_reply(ticket_id: str, body: TicketReplyIn, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    t = db.get(SupportTicket, _id(ticket_id))
    if t is None:
        raise not_found("Ticket")
    db.add(TicketMessage(ticket_id=t.id, author_id=user.id, body=body.body, from_staff=True))
    t.status = body.status
    notify(db, t.user_id, "support", f"Reply on {t.code}", body.body[:140], ticket_id=t.id)
    queue_event(db, [t.user_id], "ticket.updated", ticket_id=str(t.id))
    db.commit()
    return ticket(ticket_id, user, db)


# ---------- content ----------

@router.get("/faqs")
def faqs(user: Profile = Depends(staff), db: Session = Depends(get_db)):
    rows = db.scalars(select(Faq).order_by(Faq.topic, Faq.sort_order)).all()
    return {"items": [_faq(f) for f in rows]}


def _faq(f: Faq) -> dict:
    return {"id": str(f.id), "audience": f.audience, "topic": f.topic, "question": f.question, "answer": f.answer,
            "sort_order": f.sort_order, "is_published": f.is_published}


@router.post("/faqs", status_code=201)
def add_faq(body: FaqIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    f = Faq(**body.model_dump())
    db.add(f)
    db.flush()
    audit(db, user.id, "faq_add", "faq", f.id, None, question=body.question[:80])
    db.commit()
    return _faq(f)


@router.put("/faqs/{faq_id}")
def edit_faq(faq_id: str, body: FaqIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    f = db.get(Faq, _id(faq_id))
    if f is None:
        raise not_found("FAQ")
    for k, v in body.model_dump().items():
        setattr(f, k, v)
    audit(db, user.id, "faq_update", "faq", f.id)
    db.commit()
    return _faq(f)


@router.delete("/faqs/{faq_id}")
def delete_faq(faq_id: str, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    f = db.get(Faq, _id(faq_id))
    if f is None:
        raise not_found("FAQ")
    f.is_published = False  # hide instead of delete so the audit trail still makes sense
    audit(db, user.id, "faq_unpublish", "faq", f.id)
    db.commit()
    return {"ok": True}


@router.get("/pages")
def pages(user: Profile = Depends(staff), db: Session = Depends(get_db)):
    rows = db.scalars(select(ContentPage).order_by(ContentPage.slug)).all()
    return {"items": [{"slug": p.slug, "title": p.title, "body": p.body, "version": p.version, "updated_at": iso(p.updated_at)} for p in rows]}


@router.put("/pages/{slug}")
def save_page(slug: str, body: PageIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    p = db.get(ContentPage, slug)
    if p is None:
        p = ContentPage(slug=slug, title=body.title, body=body.body, version=1, updated_by=user.id)
        db.add(p)
    else:
        p.title, p.body, p.version, p.updated_by = body.title, body.body, p.version + 1, user.id
    audit(db, user.id, "page_update", "page", slug, body.reason, version=p.version)
    db.commit()
    return {"slug": p.slug, "title": p.title, "version": p.version}


@router.get("/templates")
def templates(user: Profile = Depends(staff), db: Session = Depends(get_db)):
    rows = db.scalars(select(NotificationTemplate).order_by(NotificationTemplate.key)).all()
    return {"items": [{"key": t.key, "title": t.title, "title_ur": t.title_ur, "body": t.body, "is_active": t.is_active,
                       "updated_at": iso(t.updated_at)} for t in rows]}


@router.put("/templates/{key}")
def save_template(key: str, body: TemplateIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    t = db.get(NotificationTemplate, key) or NotificationTemplate(key=key, title=body.title, body=body.body)
    t.title, t.title_ur, t.body, t.is_active = body.title, body.title_ur, body.body, body.is_active
    db.add(t)
    audit(db, user.id, "template_update", "template", key)
    db.commit()
    return {"key": t.key, "title": t.title, "title_ur": t.title_ur, "body": t.body, "is_active": t.is_active}


@router.get("/broadcasts")
def broadcasts(user: Profile = Depends(staff), db: Session = Depends(get_db)):
    rows = db.scalars(select(Broadcast).order_by(Broadcast.created_at.desc())).all()
    return {"items": [{"id": str(b.id), "audience": b.audience, "title": b.title, "body": b.body, "sent_count": b.sent_count,
                       "created_at": iso(b.created_at)} for b in rows]}


@router.post("/broadcasts", status_code=201)
def send_broadcast(body: BroadcastIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    q = select(Profile.id).where(Profile.account_status == "ACTIVE")
    if body.audience != "all":
        role = Role.CUSTOMER if body.audience == "customers" else Role.PROFESSIONAL
        q = q.where(Profile.id.in_(select(UserRole.user_id).where(UserRole.role_code == role)))
    ids = db.scalars(q).all()
    for uid in ids:
        notify(db, uid, "broadcast", body.title, body.body)
    b = Broadcast(audience=body.audience, title=body.title, body=body.body, sent_count=len(ids), sent_by=user.id)
    db.add(b)
    audit(db, user.id, "broadcast", "broadcast", body.title[:50], None, audience=body.audience, count=len(ids))
    db.commit()
    return {"id": str(b.id), "sent_count": len(ids)}


# ---------- website leads ----------

@router.get("/website-leads")
def website_leads(kind: str | None = None, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    q = select(WebsiteLead)
    if kind:
        q = q.where(WebsiteLead.kind == kind)
    rows = db.scalars(q.order_by(WebsiteLead.created_at.desc())).all()
    return {"items": [{"id": str(l.id), "kind": l.kind, "name": l.name, "phone": l.phone, "email": l.email, "city": l.city,
                       "category": l.category, "company": l.company, "message": l.message, "extra": l.extra, "status": l.status,
                       "created_at": iso(l.created_at)} for l in rows]}


@router.patch("/website-leads/{lead_id}")
def website_lead_status(lead_id: str, body: LeadStatusIn, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    l = db.get(WebsiteLead, _id(lead_id))
    if l is None:
        raise not_found("Lead")
    old, l.status = l.status, body.status
    audit(db, user.id, "website_lead_status", "website_lead", l.id, None, old=old, new=l.status)
    queue_event(db, [], "website_lead.updated")
    db.commit()
    return {"id": str(l.id), "status": l.status}


# ---------- settings, matching ----------

@router.get("/settings")
def settings_list(user: Profile = Depends(staff), db: Session = Depends(get_db)):
    rows = {r.key: r for r in db.scalars(select(PlatformSetting))}
    data = all_settings(db)
    return {"items": [{"key": k, "value": v, "default": DEFAULT_SETTINGS.get(k),
                       "updated_at": iso(rows[k].updated_at) if k in rows else None} for k, v in data.items()]}


@router.patch("/settings/{key}")
def change_setting(key: str, body: SettingIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    if key not in DEFAULT_SETTINGS:
        raise not_found("Setting")
    default = DEFAULT_SETTINGS[key]
    if default is not None and not isinstance(body.value, type(default)) and not (isinstance(default, (int, float)) and isinstance(body.value, (int, float))):
        raise ApiError(400, "BAD_VALUE", f"{key} needs a value of type {type(default).__name__}.")
    problem = setting_problem(key, body.value)
    if problem:
        raise ApiError(400, "BAD_VALUE", problem)
    if key in ("ai_suggest_confidence", "ai_review_confidence"):
        other = get_setting(db, "ai_review_confidence" if key == "ai_suggest_confidence" else "ai_suggest_confidence")
        low, high = (other, body.value) if key == "ai_suggest_confidence" else (body.value, other)
        if not 0.2 <= low < high <= 0.99:
            raise ApiError(400, "BAD_VALUE", "Use 0.2 to 0.99, and keep the manual limit lower than the suggest limit.")
    row = db.get(PlatformSetting, key)
    old = row.value_json if row else default
    if row is None:
        row = PlatformSetting(key=key)
        db.add(row)
    row.value_json = body.value
    row.updated_by = user.id
    audit(db, user.id, "setting_change", "setting", key, body.reason, old=old, new=body.value)
    queue_event(db, [], "settings.updated", key=key)
    db.commit()
    return {"key": key, "value": row.value_json}


@router.post("/matching/simulate")
def simulate(body: dict, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    j = db.get(Job, _id(str(body.get("job_id", ""))))
    if j is None:
        raise not_found("Job")
    rows = matching.candidates(db, j, include_offline=bool(body.get("include_offline", True)))
    return {"job": job_card(j, "staff"), "items": [pro_card(r["pro"], r["distance_km"], r["score"]) for r in rows]}


# ---------- staff & audit ----------

@router.get("/staff")
def staff_list(user: Profile = Depends(staff), db: Session = Depends(get_db)):
    rows = db.scalars(select(Profile).where(Profile.id.in_(select(UserRole.user_id).where(UserRole.role_code.in_(list(Role.STAFF)))))).all()
    return {"items": [user_view(u) for u in rows]}


@router.post("/staff", status_code=201)
def add_staff(body: StaffIn, user: Profile = Depends(super_admin), db: Session = Depends(get_db)):
    phone = normalise_phone(body.phone)
    target = db.scalar(select(Profile).where(Profile.phone == phone))
    if target is None:
        target = accounts.create_profile(db, phone)
        target.full_name = body.full_name
    accounts.add_role(db, target, body.role, granted_by=user.id)
    audit(db, user.id, "staff_grant", "user", target.id, None, role=body.role)
    queue_event(db, [target.id], "account.updated", roles="changed")
    db.commit()
    return user_view(target)


@router.delete("/staff/{user_id}/roles/{role}")
def remove_staff(user_id: str, role: str, user: Profile = Depends(super_admin), db: Session = Depends(get_db)):
    if role not in Role.STAFF:
        raise ApiError(400, "BAD_ROLE", "Only staff roles can be removed here.")
    target_id = _id(user_id)
    if target_id == user.id:
        raise conflict("SELF_CHANGE", "You cannot remove your own role.")
    row = db.scalar(select(UserRole).where(UserRole.user_id == target_id, UserRole.role_code == role))
    if row is None:
        raise not_found("Role")
    db.delete(row)
    audit(db, user.id, "staff_revoke", "user", target_id, None, role=role)
    queue_event(db, [target_id], "account.updated", roles="changed")
    db.commit()
    return {"ok": True}


@router.get("/audit")
def audit_log(target_type: str | None = None, target_id: str | None = None, limit: int = Query(100, le=500),
              user: Profile = Depends(staff), db: Session = Depends(get_db)):
    q = select(AuditLog)
    if target_type:
        q = q.where(AuditLog.target_type == target_type)
    if target_id:
        q = q.where(AuditLog.target_id == target_id)
    rows = db.scalars(q.order_by(AuditLog.created_at.desc()).limit(limit)).all()
    names = {}
    for a in rows:
        if a.admin_id and a.admin_id not in names:
            names[a.admin_id] = db.get(Profile, a.admin_id).full_name
    return {"items": [{"id": str(a.id), "admin": names.get(a.admin_id), "action": a.action, "target_type": a.target_type,
                       "target_id": a.target_id, "reason": a.reason, "meta": a.meta, "created_at": iso(a.created_at)} for a in rows]}


@router.get("/export/jobs.csv")
def export_jobs(date_from: datetime | None = Query(None, alias="from"), date_to: datetime | None = Query(None, alias="to"),
                user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    """CSV without phone numbers or exact addresses (guide 10.3)."""
    q = select(Job)
    if date_from:
        q = q.where(Job.created_at >= date_from)
    if date_to:
        q = q.where(Job.created_at < date_to)
    rows = db.scalars(q.order_by(Job.created_at.desc())).all()
    buf = io.StringIO()
    writer = csv.writer(buf)
    writer.writerow(["code", "category", "status", "urgency", "area", "visit_fee", "created_at"])
    for j in rows:
        writer.writerow([j.code, j.category_name_snapshot, j.status, j.urgency, j.area or "", j.visit_fee, iso(j.created_at)])
    audit(db, user.id, "export", "jobs", "csv", None, rows=len(rows))
    db.commit()
    buf.seek(0)
    return StreamingResponse(iter([buf.getvalue()]), media_type="text/csv",
                             headers={"Content-Disposition": "attachment; filename=needora-jobs.csv"})


# ---------- added for the portal screens ----------

@router.post("/categories", status_code=201)
@router.post("/categories/requests", status_code=201)
def add_category(body: NewCategoryIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    slug = "-".join(body.name.lower().replace("&", "and").split())
    if db.scalar(select(ServiceCategory).where(ServiceCategory.slug == slug)):
        raise conflict("CATEGORY_EXISTS", "A category with this name already exists.")
    last = db.scalar(select(func.max(ServiceCategory.sort_order))) or 0
    # new categories start hidden so the team can fill in details before customers see them
    c = ServiceCategory(slug=slug, name=body.name, name_ur=body.name_ur, icon_key=body.icon_key, visit_fee=body.visit_fee,
                        is_active=False, sort_order=last + 1, synonyms=[], risk_tags=[])
    db.add(c)
    db.flush()
    audit(db, user.id, "category_add", "category", c.id, body.note, name=body.name)
    queue_event(db, [], "catalogue.updated", category_id=str(c.id))
    db.commit()
    db.refresh(c)
    return category_view(c)


def _category(db: Session, category_id: str) -> ServiceCategory:
    c = db.get(ServiceCategory, _id(category_id))
    if c is None:
        raise not_found("Category")
    return c


@router.put("/categories/{category_id}/pricing")
def save_pricing(category_id: str, body: PricingIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    c = _category(db, category_id)
    if body.min_price is not None and body.max_price is not None and body.min_price > body.max_price:
        raise ApiError(400, "BAD_RANGE", "Minimum price cannot be more than the maximum.")
    c.min_price, c.max_price, c.price_unit = body.min_price, body.max_price, body.unit
    audit(db, user.id, "pricing_update", "category", c.id, None, min=body.min_price, max=body.max_price, unit=body.unit)
    queue_event(db, [], "catalogue.updated", category_id=str(c.id))
    db.commit()
    return {"min_price": c.min_price, "max_price": c.max_price, "unit": c.price_unit}


@router.get("/categories/{category_id}/questions")
def questions(category_id: str, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    c = _category(db, category_id)
    return {"items": [{**q, "usedIn": c.name} for q in c.questions or []]}


@router.post("/categories/{category_id}/questions", status_code=201)
def add_question(category_id: str, body: QuestionIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    c = _category(db, category_id)
    item = {"id": uuid.uuid4().hex[:8], "question": body.question, "type": body.type, "required": body.required, "status": "Active"}
    c.questions = [*(c.questions or []), item]  # new list so SQLAlchemy sees the change
    audit(db, user.id, "question_add", "category", c.id, None, question=body.question)
    queue_event(db, [], "catalogue.updated", category_id=str(c.id))
    db.commit()
    return {**item, "usedIn": c.name}


@router.get("/categories/{category_id}/safety-rules")
def safety_rules(category_id: str, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    c = _category(db, category_id)
    if c.safety_rules:
        return {"items": c.safety_rules}
    # default rules until the team saves its own
    defaults = ["Show safety advice before booking", "Block booking on emergency words", "Ask for photos of the problem"]
    return {"items": [{"label": d, "on": True} for d in defaults]}


@router.put("/categories/{category_id}/safety-rules")
def save_safety_rules(category_id: str, body: SafetyRulesIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    c = _category(db, category_id)
    c.safety_rules = [{"label": str(r.get("label", "")), "on": bool(r.get("on"))} for r in body.rules]
    audit(db, user.id, "safety_rules_update", "category", c.id, body.reason)
    queue_event(db, [], "catalogue.updated", category_id=str(c.id))
    db.commit()
    return {"items": c.safety_rules}


@router.put("/categories/{category_id}/checklist")
def save_checklist(category_id: str, body: ChecklistIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    c = _category(db, category_id)
    c.checklist = body.items
    audit(db, user.id, "checklist_update", "category", c.id, body.reason, items=body.items)
    queue_event(db, [], "catalogue.updated", category_id=str(c.id))
    db.commit()
    return {"ok": True, "items": c.checklist}


@router.get("/skills")
def skills(user: Profile = Depends(staff), db: Session = Depends(get_db)):
    rows = db.scalars(select(ServiceCategory).order_by(ServiceCategory.sort_order)).all()
    items = []
    for c in rows:
        for sub in c.subcategories:
            items.append({"name": sub.name, "category_slug": c.slug,
                          "docs": ", ".join(c.checklist) if c.checklist else "CNIC, selfie",
                          "status": "Active" if sub.is_active and c.is_active else "Draft"})
    return {"items": items}


VERSION_FIELDS = ("name", "name_ur", "description", "visit_fee", "is_active", "safety_note", "risk_tags", "sort_order", "synonyms",
                  "checklist", "safety_rules", "questions", "min_price", "max_price", "price_unit")


@router.post("/catalogue/publish")
def publish(body: ReasonOnlyIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    """Edits are live as soon as they are saved. Publishing keeps a copy that rollback can bring back."""
    copy = {str(c.id): {**{f: getattr(c, f) for f in VERSION_FIELDS},
                        "subcategories": {str(x.id): {"name": x.name, "is_active": x.is_active} for x in c.subcategories}}
            for c in db.scalars(select(ServiceCategory))}
    audit(db, user.id, "catalogue_publish", "catalogue", "all", body.reason, copy=copy)
    queue_event(db, [], "catalogue.updated")
    db.commit()
    return {"ok": True, "message": "Catalogue is live in all apps."}


@router.post("/catalogue/rollback")
def rollback(body: ReasonOnlyIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    rows = db.scalars(select(AuditLog).where(AuditLog.action == "catalogue_publish").order_by(AuditLog.created_at.desc()))
    last = next((r for r in rows if (r.meta or {}).get("copy")), None)
    if last is None:
        raise conflict("NO_VERSIONS", "Nothing was published yet, so there is no version to go back to.")
    changed = 0
    for c in db.scalars(select(ServiceCategory)):
        old = last.meta["copy"].get(str(c.id))
        if old is None:
            # added after that version: hide it, old jobs may still point to it
            changed += c.is_active
            c.is_active = False
            continue
        before = {f: getattr(c, f) for f in old if f != "subcategories"}
        for sub in c.subcategories:
            saved = old["subcategories"].get(str(sub.id), {"name": sub.name, "is_active": False})
            changed += (sub.name, sub.is_active) != (saved["name"], saved["is_active"])
            sub.name, sub.is_active = saved["name"], saved["is_active"]
        for field in before:
            if before[field] != old[field]:
                setattr(c, field, old[field])
                changed += 1
    audit(db, user.id, "catalogue_rollback", "catalogue", "all", body.reason, to=str(last.id), changes=changed)
    queue_event(db, [], "catalogue.updated")
    db.commit()
    return {"ok": True, "changes": changed}


@router.post("/templates/{key}/test")
def test_template(key: str, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    t = db.get(NotificationTemplate, key)
    if t is None:
        raise not_found("Template")
    notify(db, user.id, "test", f"[Test] {t.title}", t.body)
    db.commit()
    return {"ok": True}


@router.put("/roles")
def save_roles(body: dict, user: Profile = Depends(super_admin)):
    raise conflict("ROLES_FIXED", "Role permissions are fixed. Change a person's role from the staff list.")


@router.get("/audit/{audit_id}")
def audit_item(audit_id: str, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    a = db.get(AuditLog, _id(audit_id))
    if a is None:
        raise not_found("Audit entry")
    admin = db.get(Profile, a.admin_id) if a.admin_id else None
    return {"id": str(a.id), "admin": admin.full_name if admin else None, "action": a.action, "target_type": a.target_type,
            "target_id": a.target_id, "reason": a.reason, "meta": a.meta, "created_at": iso(a.created_at)}


@router.get("/reviews/{review_id}")
def review(review_id: str, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    r = db.get(Review, _id(review_id))
    if r is None:
        raise not_found("Review")
    pro = db.get(ProfessionalProfile, r.professional_id)
    return {**review_view(r), "professional": pro.public_name, "professional_id": str(pro.id), "reported_reason": r.reported_reason}


@router.post("/trust/recalculate")
def recalculate_all(body: ReasonOnlyIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    pros = db.scalars(select(ProfessionalProfile)).all()
    for p in pros:
        work.update_trust(db, p)
    audit(db, user.id, "trust_recalculate", "professional", "all", body.reason, count=len(pros))
    queue_event(db, [], "pro.updated")
    db.commit()
    return {"updated": len(pros)}


@router.post("/professionals/{pro_id}/recalculate-trust")
def recalculate_one(pro_id: str, body: ReasonOnlyIn, user: Profile = Depends(admin_only), db: Session = Depends(get_db)):
    pro = db.get(ProfessionalProfile, _id(pro_id))
    if pro is None:
        raise not_found("Professional")
    old = pro.trust_score
    work.update_trust(db, pro)
    audit(db, user.id, "trust_recalculate", "professional", pro.id, body.reason, old=old, new=pro.trust_score)
    queue_event(db, [pro.user_id], "pro.updated", professional_id=str(pro.id))
    db.commit()
    return _pro_admin(db, pro)


@router.post("/professionals/invite", status_code=201)
def invite_pro(body: InviteIn, user: Profile = Depends(staff), db: Session = Depends(get_db)):
    phone = normalise_phone(body.phone)
    # no SMS provider yet, so save it as a pro lead the team can call
    db.add(WebsiteLead(kind="PRO", name=body.name or "Invited professional", phone=phone, status="INVITED",
                       message=f"Invited by {user.full_name or 'staff'}"))
    audit(db, user.id, "pro_invite", "website_lead", phone)
    queue_event(db, [], "website_lead.new")
    db.commit()
    return {"ok": True, "message": "Invite saved. SMS sending starts once the SMS provider is set up."}
