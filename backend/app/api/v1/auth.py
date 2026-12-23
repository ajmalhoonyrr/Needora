from datetime import datetime, timezone

from fastapi import APIRouter, Depends, Header
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.deps import current_user
from app.core.enums import Role
from app.core.errors import ApiError
from app.core.security import check_password, hash_password, normalise_phone
from app.db.models import DeviceToken, Profile, UserSession
from app.db.session import get_db
from app.schemas.requests import OtpRequest, OtpVerify, PasswordLogin, PasswordSet, StaffLogin, StaffPasswordLogin
from app.services import accounts

router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/otp/request")
def request_code(body: OtpRequest, db: Session = Depends(get_db)):
    if settings.auth_mode == "supabase":
        raise ApiError(400, "USE_SUPABASE_AUTH", "Sign in through Supabase Auth in this environment.")
    return accounts.request_otp(db, body.phone)


@router.post("/otp/verify")
def verify_code(body: OtpVerify, x_device_name: str = Header(default=""), db: Session = Depends(get_db)):
    if settings.auth_mode == "supabase":
        raise ApiError(400, "USE_SUPABASE_AUTH", "Sign in through Supabase Auth in this environment.")
    return accounts.verify_otp(db, body.phone, body.code, body.role, x_device_name)


@router.post("/password/login")
def password_login(body: PasswordLogin, x_device_name: str = Header(default=""), db: Session = Depends(get_db)):
    """Number + password, the other way in next to OTP."""
    return accounts.password_login(db, body.phone, body.password, body.role, x_device_name)


@router.post("/password")
def set_password(body: PasswordSet, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    """Sets or changes the password of the signed in user."""
    if user.password_hash and not check_password(body.current_password or "", user.password_hash):
        raise ApiError(400, "WRONG_PASSWORD", "Your current password is not correct.")
    if user.password_hash:
        accounts.sign_out_devices(db, user, keep=user.session_id)  # a changed password signs out the other devices
    user.password_hash = hash_password(body.password)
    db.commit()
    return {"ok": True}


@router.post("/role")
def add_mode(body: dict, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    """Lets a signed in user also use the other mode (customer <-> professional)."""
    role = body.get("role")
    if role not in (Role.CUSTOMER, Role.PROFESSIONAL):
        raise ApiError(400, "BAD_ROLE", "Choose customer or professional mode.")
    accounts.add_role(db, user, role)
    if role == Role.PROFESSIONAL:
        accounts.ensure_pro_profile(db, user)
    db.commit()
    return accounts.session_payload(db, user, session_id=user.session_id)


@router.post("/staff/login")
def staff_login(body: StaffLogin, x_device_name: str = Header(default=""), db: Session = Depends(get_db)):
    """Admin portal sign-in. Same OTP check, but only staff accounts get a token."""
    phone = normalise_phone(body.phone)
    user = db.scalar(select(Profile).where(Profile.phone == phone))
    if user is None or not set(user.role_codes) & Role.STAFF:
        raise ApiError(403, "NOT_STAFF", "This number does not have admin access.")
    accounts.check_otp(db, phone, body.code)
    db.commit()
    return accounts.session_payload(db, user, device=x_device_name or "Admin portal")


@router.post("/staff/password-login")
def staff_password_login(body: StaffPasswordLogin, x_device_name: str = Header(default=""), db: Session = Depends(get_db)):
    user = accounts.password_user(db, body.phone, body.password)
    if not set(user.role_codes) & Role.STAFF:
        raise ApiError(403, "NOT_STAFF", "This number does not have admin access.")
    return accounts.session_payload(db, user, device=x_device_name or "Admin portal")


@router.post("/refresh")
def refresh(user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    return accounts.session_payload(db, user, session_id=user.session_id)


@router.post("/logout")
def logout(body: dict | None = None, user: Profile = Depends(current_user), db: Session = Depends(get_db),
           x_device_token: str | None = Header(default=None)):
    token = (body or {}).get("device_token") or x_device_token
    if token:
        row = db.scalar(select(DeviceToken).where(DeviceToken.token == token, DeviceToken.user_id == user.id))
        if row:
            db.delete(row)
    session = db.get(UserSession, user.session_id) if user.session_id else None
    if session:
        session.revoked_at = datetime.now(timezone.utc)
    db.commit()
    return {"ok": True}
