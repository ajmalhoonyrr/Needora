import uuid
from datetime import datetime, timedelta, timezone

from fastapi import Depends, Header
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.enums import AccountStatus, Role
from app.core.errors import ApiError, forbidden
from app.core.security import read_token
from app.db.base import aware
from app.db.models import ProfessionalProfile, Profile, UserSession
from app.db.session import get_db


def _bearer(authorization: str | None) -> str:
    if not authorization or not authorization.lower().startswith("bearer "):
        raise ApiError(401, "UNAUTHENTICATED", "Please sign in first.")
    return authorization.split(" ", 1)[1].strip()


def user_from_token(db: Session, token: str) -> Profile:
    claims = read_token(token)
    try:
        user_id = uuid.UUID(claims["sub"])
    except (KeyError, ValueError):
        raise ApiError(401, "UNAUTHENTICATED", "Please sign in again.")
    user = db.get(Profile, user_id)
    if user is None and settings.auth_mode == "supabase" and claims.get("phone"):
        # first request after Supabase sign-in: create our profile row with the same id
        from app.services.accounts import create_profile

        user = create_profile(db, "+" + claims["phone"].lstrip("+"), user_id=user_id)
    if user is None:
        raise ApiError(401, "UNAUTHENTICATED", "Account not found. Please sign in again.")
    if user.account_status != AccountStatus.ACTIVE:
        raise ApiError(403, "ACCOUNT_SUSPENDED", "This account is not active. Contact Needora support.")
    _check_session(db, user, claims.get("sid"))
    return user


def _check_session(db: Session, user: Profile, sid: str | None):
    user.session_id = None
    if not sid:
        return  # Supabase tokens and tokens from before this feature have no session row
    row = db.get(UserSession, uuid.UUID(sid))
    if row is None or row.revoked_at or row.user_id != user.id:
        raise ApiError(401, "SIGNED_OUT", "You were signed out on this device. Please sign in again.")
    user.session_id = row.id
    now = datetime.now(timezone.utc)
    if now - aware(row.last_seen_at) > timedelta(minutes=10):
        row.last_seen_at = now
        db.commit()


def current_user(authorization: str | None = Header(default=None), db: Session = Depends(get_db)) -> Profile:
    # roles always come from our database, never from the request
    return user_from_token(db, _bearer(authorization))


def require_roles(*roles: str):
    def checker(user: Profile = Depends(current_user)) -> Profile:
        if not set(roles) & set(user.role_codes):
            raise forbidden()
        return user

    return checker


require_customer = require_roles(Role.CUSTOMER)
require_staff = require_roles(Role.SUPPORT, Role.ADMIN, Role.SUPER_ADMIN)
require_admin = require_roles(Role.ADMIN, Role.SUPER_ADMIN)


def current_pro(user: Profile = Depends(require_roles(Role.PROFESSIONAL)), db: Session = Depends(get_db)) -> ProfessionalProfile:
    pro = db.scalar(select(ProfessionalProfile).where(ProfessionalProfile.user_id == user.id))
    if pro is None:
        raise ApiError(404, "PRO_PROFILE_MISSING", "Create your professional profile first.")
    return pro
