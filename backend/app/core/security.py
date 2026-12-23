import hashlib
import hmac
import secrets
import uuid
from datetime import datetime, timedelta, timezone

import jwt

from app.core.config import settings
from app.core.errors import ApiError


def make_access_token(user_id: uuid.UUID, roles: list[str], session_id: uuid.UUID) -> str:
    now = datetime.now(timezone.utc)
    payload = {
        "sub": str(user_id),
        "roles": roles,
        "sid": str(session_id),
        "iss": "needora-api",
        "aud": "needora",
        "iat": now,
        "exp": now + timedelta(minutes=settings.access_token_minutes),
    }
    return jwt.encode(payload, settings.app_secret, algorithm="HS256")


def read_token(token: str) -> dict:
    """Returns the claims or raises 401. Works for our dev tokens and Supabase tokens."""
    try:
        if settings.auth_mode == "supabase":
            return jwt.decode(token, settings.supabase_jwt_secret, algorithms=["HS256"], audience="authenticated")
        return jwt.decode(token, settings.app_secret, algorithms=["HS256"], audience="needora", issuer="needora-api")
    except jwt.ExpiredSignatureError:
        raise ApiError(401, "TOKEN_EXPIRED", "Your session has expired. Please sign in again.")
    except jwt.PyJWTError:
        raise ApiError(401, "UNAUTHENTICATED", "Please sign in again.")


def hash_code(phone: str, code: str) -> str:
    return hmac.new(settings.app_secret.encode(), f"{phone}:{code}".encode(), hashlib.sha256).hexdigest()


def new_otp() -> str:
    return f"{secrets.randbelow(10000):04d}"


def new_arrival_code() -> str:
    return f"{secrets.randbelow(10000):04d}"


def normalise_phone(raw: str) -> str:
    """Stores Pakistani numbers as +923XXXXXXXXX."""
    digits = "".join(ch for ch in raw if ch.isdigit())
    if digits.startswith("0092"):
        digits = digits[2:]
    if digits.startswith("92"):
        digits = digits[2:]
    if digits.startswith("0"):
        digits = digits[1:]
    if len(digits) != 10 or not digits.startswith("3"):
        raise ApiError(400, "INVALID_PHONE", "Enter a valid mobile number like 300 1234567")
    return "+92" + digits


# Passwords: PBKDF2 from the standard library, stored as "pbkdf2$rounds$salt$hash".
PASSWORD_ROUNDS = 200_000


def hash_password(password: str) -> str:
    salt = secrets.token_hex(16)
    digest = hashlib.pbkdf2_hmac("sha256", password.encode(), salt.encode(), PASSWORD_ROUNDS).hex()
    return f"pbkdf2${PASSWORD_ROUNDS}${salt}${digest}"


def check_password(password: str, stored: str | None) -> bool:
    if not stored:
        return False
    try:
        _, rounds, salt, digest = stored.split("$")
    except ValueError:
        return False
    test = hashlib.pbkdf2_hmac("sha256", password.encode(), salt.encode(), int(rounds)).hex()
    return hmac.compare_digest(test, digest)
