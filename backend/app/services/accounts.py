import logging
import uuid
from datetime import datetime, timedelta, timezone

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.enums import AccountStatus, ProStatus, Role
from app.core.errors import ApiError
from app.core.security import check_password, hash_code, make_access_token, new_otp, normalise_phone
from app.db.base import aware
from app.db.models import OtpCode, ProfessionalProfile, Profile, UserRole, UserSession

log = logging.getLogger("needora.auth")

OTP_MINUTES = 5
OTP_MAX_ATTEMPTS = 5


def create_profile(db: Session, phone: str, user_id: uuid.UUID | None = None) -> Profile:
    user = Profile(phone=phone, full_name="")
    if user_id:
        user.id = user_id
    db.add(user)
    db.flush()
    return user


def add_role(db: Session, user: Profile, role: str, granted_by=None):
    if role not in user.role_codes:
        db.add(UserRole(user_id=user.id, role_code=role, granted_by=granted_by))
        db.flush()
        db.refresh(user)


def request_otp(db: Session, raw_phone: str) -> dict:
    phone = normalise_phone(raw_phone)
    hour_ago = datetime.now(timezone.utc) - timedelta(hours=1)
    recent = db.scalars(select(OtpCode).where(OtpCode.phone == phone, OtpCode.created_at >= hour_ago)).all()
    if len(recent) >= settings.otp_per_hour:
        raise ApiError(429, "OTP_LIMIT", "Too many codes requested. Try again in an hour.", retry_after=3600)
    latest = max(recent, key=lambda r: r.created_at, default=None)
    if latest and aware(latest.created_at) > datetime.now(timezone.utc) - timedelta(seconds=settings.otp_cooldown_seconds):
        raise ApiError(429, "OTP_COOLDOWN", "Please wait a few seconds before asking for a new code.", retry_after=30)

    code = settings.otp_dev_code if settings.is_dev else new_otp()
    db.add(OtpCode(phone=phone, code_hash=hash_code(phone, code), expires_at=datetime.now(timezone.utc) + timedelta(minutes=OTP_MINUTES)))
    db.commit()
    # SMS is sent by Supabase Auth in production. In development the code is only logged.
    log.info("OTP for %s***: %s", phone[:6], code if settings.is_dev else "sent")
    return {"phone": phone, "expires_in": OTP_MINUTES * 60, "resend_after": 30}


def check_otp(db: Session, phone: str, code: str):
    otp = db.scalar(
        select(OtpCode).where(OtpCode.phone == phone, OtpCode.used.is_(False)).order_by(OtpCode.created_at.desc())
    )
    if otp is None or aware(otp.expires_at) < datetime.now(timezone.utc):
        raise ApiError(400, "OTP_EXPIRED", "This code has expired. Request a new one.")
    if otp.attempts >= OTP_MAX_ATTEMPTS:
        raise ApiError(429, "OTP_LOCKED", "Too many wrong tries. Request a new code.")
    if otp.code_hash != hash_code(phone, code.strip()):
        otp.attempts += 1
        db.commit()
        raise ApiError(400, "OTP_WRONG", "The code is not correct.")
    otp.used = True


def verify_otp(db: Session, raw_phone: str, code: str, role: str, device: str = "") -> dict:
    if role not in (Role.CUSTOMER, Role.PROFESSIONAL):
        raise ApiError(400, "BAD_ROLE", "Choose customer or professional mode.")
    phone = normalise_phone(raw_phone)
    check_otp(db, phone, code)

    user = db.scalar(select(Profile).where(Profile.phone == phone))
    is_new = user is None
    if is_new:
        user = create_profile(db, phone)
    wake_up(user)
    add_role(db, user, role)
    if role == Role.PROFESSIONAL:
        ensure_pro_profile(db, user)
    user.last_seen_at = datetime.now(timezone.utc)
    db.commit()
    return session_payload(db, user, is_new, device)


def wake_up(user: Profile):
    """Signing in again brings back an account its owner had deactivated."""
    if user.account_status == AccountStatus.DEACTIVATED:
        user.account_status = AccountStatus.ACTIVE


def sign_out_devices(db: Session, user: Profile, keep=None):
    for row in db.scalars(select(UserSession).where(UserSession.user_id == user.id, UserSession.revoked_at.is_(None))):
        if row.id != keep:
            row.revoked_at = datetime.now(timezone.utc)


def password_user(db: Session, raw_phone: str, password: str) -> Profile:
    """The account for this number if the password matches. Same error for a wrong
    number and a wrong password so nobody can test which numbers have accounts."""
    phone = normalise_phone(raw_phone)
    user = db.scalar(select(Profile).where(Profile.phone == phone))
    if user is None or not check_password(password, user.password_hash):
        raise ApiError(400, "WRONG_PASSWORD", "The number or password is not correct.")
    wake_up(user)
    if user.account_status != "ACTIVE":
        raise ApiError(403, "ACCOUNT_BLOCKED", "This account is not active. Contact Needora support.")
    return user


def password_login(db: Session, raw_phone: str, password: str, role: str, device: str = "") -> dict:
    if role not in (Role.CUSTOMER, Role.PROFESSIONAL):
        raise ApiError(400, "BAD_ROLE", "Choose customer or professional mode.")
    user = password_user(db, raw_phone, password)
    add_role(db, user, role)
    if role == Role.PROFESSIONAL:
        ensure_pro_profile(db, user)
    user.last_seen_at = datetime.now(timezone.utc)
    db.commit()
    return session_payload(db, user, device=device)


def ensure_pro_profile(db: Session, user: Profile) -> ProfessionalProfile:
    pro = db.scalar(select(ProfessionalProfile).where(ProfessionalProfile.user_id == user.id))
    if pro is None:
        pro = ProfessionalProfile(user_id=user.id, public_name=user.full_name or "", verification_status=ProStatus.DRAFT)
        db.add(pro)
        db.flush()
    return pro


def session_payload(db: Session, user: Profile, is_new: bool = False, device: str = "", session_id=None) -> dict:
    """Token + user. Keeps the given session, or opens a new one for this device."""
    if session_id is None:
        row = UserSession(user_id=user.id, device=device[:80])
        db.add(row)
        db.commit()
        session_id = row.id
    return {
        "access_token": make_access_token(user.id, user.role_codes, session_id),
        "token_type": "bearer",
        "expires_in": settings.access_token_minutes * 60,
        "is_new_user": is_new or not user.full_name,
        "user": {"id": str(user.id), "phone": user.phone, "full_name": user.full_name, "roles": user.role_codes},
    }

