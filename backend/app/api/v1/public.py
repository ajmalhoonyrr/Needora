"""Open endpoints: catalogue, FAQs, policy pages and the website forms."""

from fastapi import APIRouter, Depends
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.enums import ProStatus
from app.core.errors import not_found
from app.db.base import aware
from app.db.models import ContentPage, Faq, JobLead, ProfessionalProfile, Review, ServiceCategory, ServiceZone, WebsiteLead
from app.db.session import get_db
from app.schemas.requests import BusinessLeadIn, ContactIn, ProLeadIn
from app.schemas.views import category_view, iso, pro_card, review_view
from app.services.events import queue_event
from app.services.platform import get_setting

router = APIRouter(tags=["public"])


@router.get("/categories")
def categories(db: Session = Depends(get_db)):
    rows = db.scalars(select(ServiceCategory).where(ServiceCategory.is_active.is_(True)).order_by(ServiceCategory.sort_order)).all()
    return {"items": [category_view(c) for c in rows]}


# the website asks for /cms/categories (guide 4.4)
router.add_api_route("/cms/categories", categories, methods=["GET"])


@router.get("/categories/{slug}")
def category(slug: str, db: Session = Depends(get_db)):
    c = db.scalar(select(ServiceCategory).where(ServiceCategory.slug == slug))
    if c is None or not c.is_active:
        raise not_found("Category")
    return category_view(c)


@router.get("/zones")
def zones(db: Session = Depends(get_db)):
    rows = db.scalars(select(ServiceZone).where(ServiceZone.is_active.is_(True)).order_by(ServiceZone.city, ServiceZone.name)).all()
    return {"items": [{"id": str(z.id), "city": z.city, "name": z.name, "latitude": z.latitude, "longitude": z.longitude} for z in rows]}


@router.get("/faqs")
def faqs(audience: str | None = None, db: Session = Depends(get_db)):
    q = select(Faq).where(Faq.is_published.is_(True))
    if audience:
        q = q.where(Faq.audience.in_(["all", audience]))
    rows = db.scalars(q.order_by(Faq.topic, Faq.sort_order)).all()
    return {"items": [{"id": str(f.id), "topic": f.topic, "audience": f.audience, "question": f.question, "answer": f.answer} for f in rows]}


@router.get("/pages/{slug}")
def page(slug: str, db: Session = Depends(get_db)):
    p = db.get(ContentPage, slug)
    if p is None:
        raise not_found("Page")
    return {"slug": p.slug, "title": p.title, "body": p.body, "version": p.version, "updated_at": iso(p.updated_at)}


@router.get("/public/config")
def public_config(db: Session = Depends(get_db)):
    """Contact numbers and banners the apps and website show."""
    return {
        "support_phone": get_setting(db, "support_phone"),
        "support_email": get_setting(db, "support_email"),
        "emergency_numbers": get_setting(db, "emergency_numbers"),
        "maintenance_banner": get_setting(db, "maintenance_banner"),
        "payment_methods": get_setting(db, "payment_methods"),
        "ai_enabled": get_setting(db, "ai_enabled"),
        "max_photos_per_job": get_setting(db, "max_photos_per_job"),
        "platform_fee_percent": get_setting(db, "platform_fee_percent"),
    }


@router.get("/public/stats")
def public_stats(db: Session = Depends(get_db)):
    """Numbers for the strip on the customer home screen (C-08)."""
    verified = db.scalar(select(func.count(ProfessionalProfile.id))
                         .where(ProfessionalProfile.verification_status == ProStatus.APPROVED)) or 0
    rating = db.scalar(select(func.avg(Review.rating)).where(Review.moderation_state == "PUBLISHED"))

    # average time from a lead reaching a pro to his answer, over the last 200 answers
    leads = db.execute(select(JobLead.created_at, JobLead.responded_at)
                       .where(JobLead.responded_at.is_not(None))
                       .order_by(JobLead.responded_at.desc()).limit(200)).all()
    gaps = [(aware(r) - aware(c)).total_seconds() / 60 for c, r in leads]
    reply = round(sum(gaps) / len(gaps)) if gaps else None

    return {
        "verified_pros": verified,
        "avg_reply_minutes": reply,
        "avg_rating": round(float(rating), 1) if rating else None,
    }


@router.get("/professionals/{pro_id}/public")
def public_pro(pro_id: str, db: Session = Depends(get_db)):
    import uuid

    try:
        pro = db.get(ProfessionalProfile, uuid.UUID(pro_id))
    except ValueError:
        pro = None
    if pro is None or pro.verification_status != "APPROVED":
        raise not_found("Professional")
    reviews = db.scalars(select(Review).where(Review.professional_id == pro.id, Review.moderation_state == "PUBLISHED")
                         .order_by(Review.created_at.desc()).limit(10)).all()
    return {**pro_card(pro), "bio": pro.bio, "reviews": [review_view(r) for r in reviews]}


def _save_lead(db: Session, kind: str, **fields) -> dict:
    lead = WebsiteLead(kind=kind, **fields)
    db.add(lead)
    db.flush()
    queue_event(db, [], "website_lead.new", lead_id=str(lead.id), kind=kind)
    db.commit()
    return {"ok": True, "id": str(lead.id)}


@router.post("/public/pro-leads", status_code=201)
def pro_lead(body: ProLeadIn, db: Session = Depends(get_db)):
    return _save_lead(db, "PRO", name=body.name, phone=body.phone, city=body.city, category=body.category or body.trade,
                      message=body.message, extra={"experience": body.experience})


@router.post("/public/business-leads", status_code=201)
def business_lead(body: BusinessLeadIn, db: Session = Depends(get_db)):
    return _save_lead(db, "BUSINESS", name=body.name, company=body.company, email=body.email, phone=body.phone,
                      city=body.city, message=body.message)


@router.post("/public/contact", status_code=201)
@router.post("/public/enquiries", status_code=201)  # name used by the website contact form
def contact(body: ContactIn, db: Session = Depends(get_db)):
    return _save_lead(db, "CONTACT", name=body.name, email=body.email, phone=body.phone, message=body.message,
                      extra={"topic": body.topic})
