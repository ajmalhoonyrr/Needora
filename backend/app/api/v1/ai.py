"""AI intake for the customer app. The rules are in services/intake.py."""

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.ai.questions import questions_for
from app.ai.safety import check_text
from app.core.deps import current_user
from app.core.errors import not_found
from app.db.models import Profile, ServiceCategory
from app.db.session import get_db
from app.schemas.requests import AiFeedbackIn, AiIntakeIn
from app.services import intake as intake_service

router = APIRouter(prefix="/ai", tags=["ai"])


@router.post("/intake")
def intake(body: AiIntakeIn, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    result = intake_service.run_intake(db, user, body.description, body.category_slug)
    db.commit()
    return result


@router.get("/questions/{category_slug}")
def fixed_questions(category_slug: str, user: Profile = Depends(current_user)):
    """For when the customer picks another service than the one we suggested."""
    return {"questions": questions_for(category_slug)}


@router.post("/feedback")
def feedback(body: AiFeedbackIn, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    if db.get(ServiceCategory, body.category_id) is None:
        raise not_found("Category")
    intake_service.save_choice(db, user, body.assessment_id, body.category_id)
    db.commit()
    return {"ok": True}


@router.post("/safety-check")
def safety_check(body: AiIntakeIn, user: Profile = Depends(current_user)):
    return check_text(body.description)
