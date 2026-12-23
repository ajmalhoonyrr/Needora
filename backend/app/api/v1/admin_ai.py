"""Admin portal: AI requests, review queue, model numbers and knowledge base."""

import uuid
from datetime import datetime, timedelta, timezone

from fastapi import APIRouter, Depends
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.ai import classifier, gemini, knowledge
from app.ai.safety import DANGER_WORDS
from app.core.config import settings
from app.core.deps import require_admin, require_staff
from app.core.errors import conflict, not_found
from app.db.models import AiAssessment, Job, KnowledgeItem, Profile, ServiceCategory
from app.db.session import get_db
from app.schemas.requests import AiReviewIn, AiTestIn, KnowledgeIn
from app.schemas.views import iso
from app.services.events import queue_event
from app.services.intake import analyse
from app.services.platform import audit, get_setting

router = APIRouter(prefix="/admin/ai", tags=["admin ai"])


def _get(db: Session, model, value: str, what: str):
    try:
        row = db.get(model, uuid.UUID(value))
    except ValueError:
        row = None
    if row is None:
        raise not_found(what)
    return row


def _names(db: Session) -> dict:
    return {c.id: c.name for c in db.scalars(select(ServiceCategory))}


def _row(a: AiAssessment, names: dict) -> dict:
    data = a.response_json or {}
    return {
        "id": str(a.id), "code": a.code or "-", "text": a.description, "language": a.language,
        "category": names.get(a.predicted_category_id), "confidence": a.confidence,
        "decision": data.get("decision"), "risk_types": data.get("risk_types", []), "urgency": data.get("urgency"),
        "customer_category": names.get(a.customer_confirmed_category_id),
        "corrected_category": names.get(a.corrected_category_id),
        "review_status": a.review_status, "review_decision": a.review_decision, "created_at": iso(a.created_at),
    }


@router.get("/requests")
def requests(review: str | None = None, user: Profile = Depends(require_staff), db: Session = Depends(get_db)):
    q = select(AiAssessment).order_by(AiAssessment.created_at.desc()).limit(200)
    if review:
        q = q.where(AiAssessment.review_status == review)
    names = _names(db)
    return {"items": [_row(a, names) for a in db.scalars(q)]}


@router.get("/requests/{assessment_id}")
def request_detail(assessment_id: str, user: Profile = Depends(require_staff), db: Session = Depends(get_db)):
    a = _get(db, AiAssessment, assessment_id, "AI result")
    data = a.response_json or {}
    job = db.get(Job, a.job_id) if a.job_id else None
    reviewer = db.get(Profile, a.reviewed_by) if a.reviewed_by else None
    customer = db.get(Profile, a.user_id)
    return {
        **_row(a, _names(db)),
        "guesses": data.get("guesses", []), "questions": data.get("questions", []), "summary": data.get("customer_summary"),
        "model_version": a.model_version, "llm_used": a.llm_used, "latency_ms": a.latency_ms,
        "customer": {"id": str(customer.id), "name": customer.full_name or customer.phone},
        "job": {"id": str(job.id), "code": job.code, "status": job.status} if job else None,
        "review_note": a.review_note, "reviewed_by": reviewer.full_name if reviewer else None, "reviewed_at": iso(a.reviewed_at),
    }


@router.post("/requests/{assessment_id}/review")
def review(assessment_id: str, body: AiReviewIn, user: Profile = Depends(require_staff), db: Session = Depends(get_db)):
    a = _get(db, AiAssessment, assessment_id, "AI result")
    if body.decision == "QUEUE":
        a.review_status = "PENDING"
    else:
        if body.decision == "CORRECTED":
            if body.category_id is None or db.get(ServiceCategory, body.category_id) is None:
                raise not_found("Category")
            a.corrected_category_id = body.category_id
        a.review_status = "RESOLVED"
        a.review_decision = body.decision
        a.reviewed_by = user.id
        a.reviewed_at = datetime.now(timezone.utc)
    a.review_note = body.note or a.review_note
    audit(db, user.id, "ai_review", "ai_assessment", a.id, body.note, decision=body.decision)
    queue_event(db, [], "ai.updated", assessment_id=str(a.id))
    db.commit()
    return request_detail(assessment_id, user, db)


@router.get("/models")
def models(user: Profile = Depends(require_staff), db: Session = Depends(get_db)):
    week = datetime.now(timezone.utc) - timedelta(days=30)
    rows = db.scalars(select(AiAssessment).where(AiAssessment.created_at >= week)).all()
    answered = [a for a in rows if a.customer_confirmed_category_id and a.predicted_category_id]
    right = sum(a.customer_confirmed_category_id == a.predicted_category_id for a in answered)
    return {
        "classifier": {"version": classifier.MODEL_VERSION, "ready": classifier.is_ready(), "enabled": get_setting(db, "ai_enabled"),
                       "metrics": classifier.metrics()},
        "llm": {"model": settings.gemini_model, "configured": gemini.is_configured(), "enabled": get_setting(db, "ai_llm_enabled")},
        "last_30_days": {"requests": len(rows), "customer_answered": len(answered),
                         "agreed": round(right / len(answered), 3) if answered else None,
                         "llm_used": sum(a.llm_used for a in rows)},
        "pending_reviews": db.scalar(select(func.count(AiAssessment.id)).where(AiAssessment.review_status == "PENDING")) or 0,
    }


@router.get("/safety-words")
def safety_words(user: Profile = Depends(require_staff)):
    return {"items": [{"risk": k, "words": [w.rstrip("*") for w in v]} for k, v in DANGER_WORDS.items()]}


@router.post("/test")
def test_text(body: AiTestIn, user: Profile = Depends(require_staff), db: Session = Depends(get_db)):
    """What would the AI say for this text. Nothing is saved and Gemini is not called."""
    result = analyse(db, body.text, use_llm=False)
    found = knowledge.search(db, body.text)
    return {**result, "knowledge": [{"id": str(i.id), "title": i.title, "score": s} for i, s in found]}


# ---------- knowledge base ----------

def _item(k: KnowledgeItem, names: dict) -> dict:
    return {"id": str(k.id), "title": k.title, "body": k.body, "tags": k.tags, "source": k.source, "language": k.language,
            "status": k.status, "category_id": str(k.category_id) if k.category_id else None,
            "category": names.get(k.category_id, "All services"), "updated_at": iso(k.updated_at), "approved_at": iso(k.approved_at)}


def _fill(db: Session, k: KnowledgeItem, body: KnowledgeIn, user: Profile):
    if body.category_id and db.get(ServiceCategory, body.category_id) is None:
        raise not_found("Category")
    if body.status == "PUBLISHED" and k.status != "PUBLISHED":
        k.approved_by, k.approved_at = user.id, datetime.now(timezone.utc)
    for key, value in body.model_dump().items():
        setattr(k, key, value)


@router.get("/knowledge")
def knowledge_list(user: Profile = Depends(require_staff), db: Session = Depends(get_db)):
    names = _names(db)
    return {"items": [_item(k, names) for k in db.scalars(select(KnowledgeItem).order_by(KnowledgeItem.updated_at.desc()))]}


@router.get("/knowledge/{item_id}")
def knowledge_item(item_id: str, user: Profile = Depends(require_staff), db: Session = Depends(get_db)):
    return _item(_get(db, KnowledgeItem, item_id, "Knowledge item"), _names(db))


@router.post("/knowledge", status_code=201)
def add_knowledge(body: KnowledgeIn, user: Profile = Depends(require_admin), db: Session = Depends(get_db)):
    if db.scalar(select(KnowledgeItem).where(KnowledgeItem.title == body.title)):
        raise conflict("TITLE_USED", "There is already an item with this title.")
    k = KnowledgeItem(title=body.title, status="DRAFT")
    _fill(db, k, body, user)
    db.add(k)
    db.flush()
    audit(db, user.id, "knowledge_add", "knowledge", k.id, None, status=k.status)
    db.commit()
    return _item(k, _names(db))


@router.put("/knowledge/{item_id}")
def edit_knowledge(item_id: str, body: KnowledgeIn, user: Profile = Depends(require_admin), db: Session = Depends(get_db)):
    k = _get(db, KnowledgeItem, item_id, "Knowledge item")
    _fill(db, k, body, user)
    audit(db, user.id, "knowledge_edit", "knowledge", k.id, None, status=k.status)
    db.commit()
    return _item(k, _names(db))
