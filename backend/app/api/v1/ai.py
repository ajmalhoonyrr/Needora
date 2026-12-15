"""AI intake (guide section 7). PENDING.

The trained classifier and the Gemini follow-up questions are not built yet.
These routes exist so the apps already call the right place. Until the AI module
is ready the app should let the customer choose the category manually.
"""

from fastapi import APIRouter, Depends

from app.core.deps import current_user
from app.core.errors import ApiError
from app.db.models import Profile
from app.ai.safety import check_text

router = APIRouter(prefix="/ai", tags=["ai (pending)"])


@router.post("/intake")
def intake(body: dict, user: Profile = Depends(current_user)):
    # the safety check is plain keyword rules, so it already works
    safety = check_text(body.get("description", ""))
    if safety["emergency"]:
        return {"status": "EMERGENCY", **safety}
    raise ApiError(503, "AI_NOT_READY", "AI assistance is not available yet. Please choose the category yourself.")


@router.post("/feedback")
def feedback(body: dict, user: Profile = Depends(current_user)):
    raise ApiError(503, "AI_NOT_READY", "AI assistance is not available yet.")


@router.post("/safety-check")
def safety_check(body: dict, user: Profile = Depends(current_user)):
    return check_text(body.get("description", ""))
