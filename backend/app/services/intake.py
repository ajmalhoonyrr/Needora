"""AI intake (guide section 7): safety rules, then our classifier, then optional Gemini."""

import time
from datetime import datetime, timedelta, timezone

from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.ai import classifier, gemini, knowledge
from app.ai.questions import questions_for
from app.ai.safety import check_text
from app.ai.text import clean, hide_personal, language_of
from app.core.errors import ApiError, not_found
from app.db.models import AiAssessment, Profile, ServiceCategory
from app.services.events import queue_event
from app.services.platform import get_setting, new_code

URGENT_WORDS = {"urgent", "urgently", "asap", "emergency", "immediately", "jaldi", "foran", "abhi", "فوری", "جلدی"}
MIN_GAP = 0.15  # first and second guess must be this far apart before we suggest one
PER_MINUTE = 3


def _category(db: Session, slug: str | None) -> ServiceCategory | None:
    if not slug:
        return None
    return db.scalar(select(ServiceCategory).where(ServiceCategory.slug == slug, ServiceCategory.is_active.is_(True)))


def _check_quota(db: Session, user: Profile):
    now = datetime.now(timezone.utc)

    def used(since):
        return db.scalar(select(func.count(AiAssessment.id)).where(
            AiAssessment.user_id == user.id, AiAssessment.created_at >= since)) or 0

    if used(now - timedelta(minutes=1)) >= PER_MINUTE:
        raise ApiError(429, "AI_QUOTA_EXCEEDED", "Please wait a minute, or choose the service yourself.", retry_after=60)
    if used(now - timedelta(days=1)) >= get_setting(db, "ai_daily_user_limit"):
        raise ApiError(429, "AI_QUOTA_EXCEEDED", "You used today's AI checks. Please choose the service yourself.", retry_after=3600)


def analyse(db: Session, text: str, chosen_slug: str | None = None, use_llm: bool = True) -> dict:
    """The decision itself, without saving. Also used by the admin test box."""
    safety = check_text(text, get_setting(db, "ai_extra_danger_words"))
    guesses = []
    for slug, score in classifier.predict(text):
        category = _category(db, slug)
        if category:
            guesses.append({"category_id": str(category.id), "slug": slug, "name": category.name, "confidence": score})

    top = guesses[0] if guesses else None
    gap = top["confidence"] - (guesses[1]["confidence"] if len(guesses) > 1 else 0) if top else 0
    if top and top["confidence"] >= get_setting(db, "ai_suggest_confidence") and gap >= MIN_GAP:
        decision = "SUGGEST"  # show one category, the customer confirms it
    elif top and top["confidence"] >= get_setting(db, "ai_review_confidence"):
        decision = "CHOOSE"  # not sure, the customer picks from the top two
    else:
        decision = "MANUAL"  # do not force a label

    chosen = _category(db, chosen_slug)
    slug = chosen.slug if chosen else top["slug"] if decision == "SUGGEST" else None
    questions, summary, llm_used = questions_for(slug), hide_personal(text).strip()[:200], False
    # no Gemini for emergencies, those get the fixed safety text only
    if use_llm and slug and not safety["emergency"] and get_setting(db, "ai_llm_enabled") and gemini.is_configured():
        category = chosen or _category(db, slug)
        notes = [item.body for item, _ in knowledge.search(db, text, category.id, limit=2)]
        better = gemini.ask(text, category.name, notes)
        if better:
            questions, summary, llm_used = better["questions"], better["customer_summary"], True

    urgent = bool(URGENT_WORDS & set(clean(text).split()))
    return {
        "status": "EMERGENCY" if safety["emergency"] else "OK",
        **safety,
        "decision": decision,
        "suggested_category_id": top["category_id"] if top and decision == "SUGGEST" else None,
        "suggested_slug": top["slug"] if top and decision == "SUGGEST" else None,
        "confidence": top["confidence"] if top else 0,
        "candidates": guesses[:2] if decision == "CHOOSE" else guesses[:1] if decision == "SUGGEST" else [],
        "guesses": guesses,
        "questions": questions,
        "customer_summary": summary,
        "urgency": "EMERGENCY" if safety["emergency"] else "URGENT" if urgent else "NORMAL",
        "safety_notice_required": safety["emergency"],
        "requires_customer_confirmation": True,
        "language": language_of(text),
        "llm_used": llm_used,
        "model_version": classifier.MODEL_VERSION,
    }


def run_intake(db: Session, user: Profile, text: str, chosen_slug: str | None) -> dict:
    # danger words are checked first and for everybody, even when AI is off or over the limit
    safety = check_text(text, get_setting(db, "ai_extra_danger_words"))
    if not safety["emergency"]:
        if not get_setting(db, "ai_enabled"):
            raise ApiError(503, "AI_OFF", "AI assistance is switched off. Please choose the service yourself.")
        _check_quota(db, user)
    if not classifier.is_ready():
        if safety["emergency"]:
            return {"status": "EMERGENCY", **safety}
        raise ApiError(503, "AI_NOT_READY", "AI assistance is not available. Please choose the service yourself.")

    started = time.time()
    result = analyse(db, text, chosen_slug)
    guesses = result.pop("guesses")
    row = AiAssessment(
        code=new_code("AI"),
        user_id=user.id,
        description=hide_personal(text),
        language=result["language"],
        model_version=result["model_version"],
        predicted_category_id=_category(db, guesses[0]["slug"]).id if guesses else None,
        confidence=result["confidence"],
        response_json={**result, "guesses": guesses},
        llm_used=result["llm_used"],
        latency_ms=round((time.time() - started) * 1000),
        review_status="PENDING" if result["decision"] == "MANUAL" or result["safety_notice_required"] else "NONE",
    )
    db.add(row)
    db.flush()
    queue_event(db, [], "ai.new", assessment_id=str(row.id))
    return {"assessment_id": str(row.id), **result}


def save_choice(db: Session, user: Profile, assessment_id, category_id, job_id=None):
    """Keeps what the customer finally picked. Different from the guess = a person looks at it."""
    row = db.get(AiAssessment, assessment_id)
    if row is None or row.user_id != user.id:
        raise not_found("AI result")
    row.customer_confirmed_category_id = category_id
    if job_id:
        row.job_id = job_id
    if row.predicted_category_id != category_id and row.review_status == "NONE":
        row.review_status = "PENDING"
    queue_event(db, [], "ai.updated", assessment_id=str(row.id))
    return row
