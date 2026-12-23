"""Turns DB rows into the JSON the apps receive. Kept in one place so the
customer app, pro app and admin portal all see the same field names."""

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.db.base import aware
from app.db.models import (
    Booking,
    Dispute,
    Job,
    JobEvent,
    JobLead,
    JobMedia,
    JobMessage,
    Payment,
    ProfessionalProfile,
    Profile,
    Quote,
    Review,
    ServiceCategory,
)
from app.integrations.storage import signed_url


def iso(dt):
    # sqlite gives back naive datetimes; they are stored in UTC, so say so
    return aware(dt).isoformat() if dt else None


def user_view(u: Profile) -> dict:
    return {
        "id": str(u.id),
        "phone": u.phone,
        "email": u.email,
        "full_name": u.full_name,
        "has_password": bool(u.password_hash),
        "city": u.city,
        "language": u.language,
        "avatar_url": signed_url("profile-avatars", u.avatar_path, 60),
        "roles": u.role_codes,
        "account_status": u.account_status,
        "consents": u.consents or {},
        "notification_prefs": u.notification_prefs or {},
        "created_at": iso(u.created_at),
    }


def category_view(c: ServiceCategory, with_subs: bool = True) -> dict:
    data = {
        "id": str(c.id),
        "slug": c.slug,
        "name": c.name,
        "name_ur": c.name_ur,
        "description": c.description,
        "icon_key": c.icon_key,
        "risk_tags": c.risk_tags,
        "safety_note": c.safety_note,
        "visit_fee": c.visit_fee,
        "is_active": c.is_active,
        "sort_order": c.sort_order,
        "min_price": c.min_price,
        "max_price": c.max_price,
        "price_unit": c.price_unit,
    }
    if with_subs:
        data["subcategories"] = [
            {"id": str(s.id), "slug": s.slug, "name": s.name, "is_active": s.is_active} for s in c.subcategories
        ]
    return data


def pro_card(p: ProfessionalProfile, distance_km=None, score=None) -> dict:
    """What a customer may see about a professional."""
    return {
        "id": str(p.id),
        "name": p.public_name,
        "avatar_url": signed_url("profile-avatars", p.user.avatar_path, 60),
        "city": p.city,
        "experience_years": p.experience_years,
        "vehicle": p.vehicle,
        "rating": round(p.rating_avg, 1),
        "rating_count": p.rating_count,
        "jobs_completed": p.jobs_completed,
        "verified": p.verification_status == "APPROVED",
        "is_online": p.is_online,
        "distance_km": distance_km,
        "score": score,
        "top_rated": p.rating_count >= 5 and p.rating_avg >= 4.7,
    }


def pro_view(p: ProfessionalProfile, db: Session) -> dict:
    cats = {c.id: c for c in db.scalars(select(ServiceCategory))}
    return {
        **pro_card(p),
        "user_id": str(p.user_id),
        "phone": p.user.phone,
        "bio": p.bio,
        "verification_status": p.verification_status,
        "review_reason": p.review_reason,
        "submitted_at": iso(p.submitted_at),
        "approved_at": iso(p.approved_at),
        "working_hours": p.working_hours,
        "max_concurrent_jobs": p.max_concurrent_jobs,
        "payout_method": p.payout_method,
        "sub_skills": p.sub_skills,
        "equipment": p.equipment,
        "asked_visit_fee": p.asked_visit_fee,
        "hourly_rate": p.hourly_rate,
        "trust_score": p.trust_score,
        "jobs_cancelled": p.jobs_cancelled,
        "leads_received": p.leads_received,
        "leads_answered": p.leads_answered,
        "skills": [
            {"category_id": str(s.category_id), "category": cats[s.category_id].name if s.category_id in cats else None,
             "status": s.skill_status}
            for s in p.skills
        ],
        "areas": [
            {"id": str(a.id), "city": a.city, "area_name": a.area_name, "radius_km": a.radius_km,
             "latitude": a.latitude, "longitude": a.longitude, "is_active": a.is_active}
            for a in p.areas
        ],
    }


def media_view(m: JobMedia) -> dict:
    bucket = "support-evidence" if m.purpose == "DISPUTE" else "job-media"
    return {
        "id": str(m.id),
        "url": signed_url(bucket, m.storage_path),
        "media_type": m.media_type,
        "purpose": m.purpose,
        "duration_seconds": m.duration_seconds,
    }


def quote_view(q: Quote) -> dict:
    return {
        "id": str(q.id),
        "job_id": str(q.job_id),
        "professional": pro_card(q.professional),
        "version": q.version,
        "visit_fee": q.visit_fee,
        "labour_amount": q.labour_amount,
        "parts_amount": q.parts_amount,
        "total": q.total,
        "items": q.items,
        "scope": q.scope,
        "exclusions": q.exclusions,
        "note": q.note,
        "estimated_minutes": q.estimated_minutes,
        "valid_until": iso(q.valid_until),
        "status": q.status,
        "created_at": iso(q.created_at),
    }


def event_view(e: JobEvent) -> dict:
    return {
        "id": str(e.id),
        "event_type": e.event_type,
        "from_status": e.from_status,
        "to_status": e.to_status,
        "note": e.note,
        "data": e.data,
        "created_at": iso(e.created_at),
    }


def booking_view(b: Booking, side: str) -> dict:
    data = {
        "id": str(b.id),
        "status": b.status,
        "start_at": iso(b.start_at),
        "end_at": iso(b.end_at),
        "departed_at": iso(b.departed_at),
        "arrived_at": iso(b.arrived_at),
        "started_at": iso(b.started_at),
        "completion_requested_at": iso(b.completion_requested_at),
        "completed_at": iso(b.completed_at),
        "completion_note": b.completion_note,
        "quote_id": str(b.quote_id),
    }
    if side in ("customer", "staff"):
        data["arrival_code"] = b.arrival_code
    return data


def payment_view(p: Payment, side: str = "customer") -> dict:
    data = {
        "id": str(p.id),
        "code": p.code,
        "job_id": str(p.job_id),
        "job_title": p.job.title,
        "job_code": p.job.code,
        "method": p.method,
        "amount": p.amount,
        "currency": p.currency,
        "status": p.status,
        "customer_confirmed_at": iso(p.customer_confirmed_at),
        "pro_confirmed_at": iso(p.pro_confirmed_at),
        "settled_at": iso(p.settled_at),
        "refunded_amount": p.refunded_amount,
        "test_mode": p.provider == "test",
        "created_at": iso(p.created_at),
    }
    if side in ("pro", "staff"):
        data["platform_fee"] = p.platform_fee
        data["pro_earning"] = p.pro_earning
    return data


def address_for(job: Job, side: str) -> dict:
    snap = dict(job.address_snapshot or {})
    if side == "lead":
        # before accepting, a pro only sees the area, not the exact house
        return {"area": snap.get("area"), "city": snap.get("city")}
    return snap


def job_card(job: Job, side: str = "customer") -> dict:
    return {
        "id": str(job.id),
        "code": job.code,
        "title": job.title,
        "category": {"id": str(job.category_id), "name": job.category_name_snapshot, "icon_key": job.category.icon_key},
        "status": job.status,
        "urgency": job.urgency,
        "area": job.area,
        "visit_fee": job.visit_fee,
        "preferred_from": iso(job.preferred_from),
        "created_at": iso(job.created_at),
        "updated_at": iso(job.updated_at),
    }


def job_detail(db: Session, job: Job, side: str, actions: list[str]) -> dict:
    booking = db.scalar(select(Booking).where(Booking.job_id == job.id))
    quotes = db.scalars(select(Quote).where(Quote.job_id == job.id).order_by(Quote.created_at)).all()
    media = db.scalars(select(JobMedia).where(JobMedia.job_id == job.id, JobMedia.purpose.in_(["ISSUE", "COMPLETION"]))).all()
    events = db.scalars(select(JobEvent).where(JobEvent.job_id == job.id).order_by(JobEvent.created_at)).all()
    payment = db.scalar(select(Payment).where(Payment.job_id == job.id).order_by(Payment.created_at.desc()))
    review = db.scalar(select(Review).where(Review.job_id == job.id))
    dispute = db.scalar(select(Dispute).where(Dispute.job_id == job.id).order_by(Dispute.created_at.desc()))
    pro = db.get(ProfessionalProfile, job.assigned_professional_id) if job.assigned_professional_id else None

    data = {
        **job_card(job, side),
        "description": job.description,
        "answers": job.answers,
        "language": job.language,
        "address": address_for(job, side),
        "latitude": job.latitude if side != "lead" else None,
        "longitude": job.longitude if side != "lead" else None,
        "preferred_to": iso(job.preferred_to),
        "cancel_reason": job.cancel_reason,
        "media": [media_view(m) for m in media],
        "events": [event_view(e) for e in events],
        "my_side": side,
        "allowed_actions": actions,
        "professional": None,
        "booking": booking_view(booking, side) if booking else None,
        "quotes": [quote_view(q) for q in quotes] if side != "lead" else [],
        "payment": payment_view(payment, side) if payment else None,
        "review": review_view(review) if review else None,
        "dispute": {"id": str(dispute.id), "code": dispute.code, "status": dispute.status} if dispute else None,
        "unread_messages": 0,
    }
    if pro:
        card = pro_card(pro)
        if side in ("customer", "staff"):
            card["live_location"] = (
                {"lat": pro.live_latitude, "lng": pro.live_longitude, "updated_at": iso(pro.live_updated_at)}
                if pro.live_latitude else None
            )
        data["professional"] = card
    elif side == "customer":
        # customer picked a pro but he has not answered yet, so show who we are waiting for
        lead = db.scalar(select(JobLead).where(JobLead.job_id == job.id, JobLead.is_direct.is_(True),
                                               JobLead.status == "SENT").order_by(JobLead.created_at.desc()))
        if lead:
            data["requested_professional"] = pro_card(db.get(ProfessionalProfile, lead.professional_id))
    if side in ("pro", "staff"):
        c = job.customer
        data["customer"] = {"id": str(c.id), "name": (c.full_name or "Customer").split(" ")[0] if side == "pro" else c.full_name,
                            "avatar_url": signed_url("profile-avatars", c.avatar_path, 60)}
        if side == "staff":
            data["customer"]["phone"] = c.phone
    if side in ("customer", "pro"):
        me = job.customer_id if side == "customer" else (pro.user_id if pro else None)
        data["unread_messages"] = db.query(JobMessage).filter(
            JobMessage.job_id == job.id, JobMessage.sender_id != me, JobMessage.read_at.is_(None)).count()
    return data


def lead_view(lead: JobLead) -> dict:
    job = lead.job
    return {
        "id": str(lead.id),
        "status": lead.status,
        "is_direct": lead.is_direct,
        "distance_km": lead.distance_km,
        "expires_at": iso(lead.expires_at),
        "created_at": iso(lead.created_at),
        "job": {**job_card(job, "lead"), "description": job.description, "address": address_for(job, "lead")},
    }


def review_view(r: Review) -> dict:
    return {
        "id": str(r.id),
        "job_id": str(r.job_id),
        "rating": r.rating,
        "text": r.text,
        "tags": r.tags,
        "reply_text": r.reply_text,
        "moderation_state": r.moderation_state,
        "customer_name": (r.job.customer.full_name or "Customer").split(" ")[0],
        "job_title": r.job.title,
        "created_at": iso(r.created_at),
    }


def message_view(m: JobMessage, media: JobMedia | None) -> dict:
    return {
        "id": str(m.id),
        "sender_id": str(m.sender_id),
        "body": m.body,
        "media": media_view(media) if media else None,
        "read_at": iso(m.read_at),
        "created_at": iso(m.created_at),
    }


def dispute_view(d: Dispute) -> dict:
    return {
        "id": str(d.id),
        "code": d.code,
        "job_id": str(d.job_id),
        "job_code": d.job.code,
        "job_title": d.job.title,
        "customer_name": d.job.customer.full_name,
        "opened_by_role": d.opened_by_role,
        "reason": d.reason,
        "details": d.details,
        "evidence": [{"url": signed_url("support-evidence", p), "path": p} for p in d.evidence],
        "status": d.status,
        "resolution": d.resolution,
        "refund_amount": d.refund_amount,
        "created_at": iso(d.created_at),
        "resolved_at": iso(d.resolved_at),
    }
