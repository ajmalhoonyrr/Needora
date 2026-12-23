import secrets

from sqlalchemy.orm import Session

from app.db.models import AuditLog, PlatformSetting

# Defaults for every admin controlled setting (guide 4.5). Admin can change them from the portal.
DEFAULT_SETTINGS = {
    "matching_radius_km": 15,
    "matching_max_offers": 5,
    "matching_weights": {"distance": 35, "trust": 30, "response": 20, "category": 15},
    "auto_broadcast_leads": False,
    "lead_response_minutes": 10,
    "arrival_code_required": False,
    "quote_valid_hours": 24,
    "platform_fee_percent": 10,
    "max_photos_per_job": 6,
    "max_upload_mb": 10,
    "pro_verification_required": True,
    "payment_methods": ["CASH"],
    "cancellation_policy_version": "1.0",
    "free_cancel_before_arrival": True,
    "dispute_window_hours": 72,
    "ai_enabled": True,
    "ai_llm_enabled": True,
    "ai_daily_user_limit": 5,
    "ai_suggest_confidence": 0.75,
    "ai_review_confidence": 0.5,
    "ai_extra_danger_words": [],
    "support_phone": "",
    "support_email": "",
    "emergency_numbers": {"rescue": "1122", "police": "15", "fire": "16"},
    "maintenance_banner": "",
    "min_payout_amount": 1000,
}

# smallest and largest value the admin can save for the number settings
NUMBER_LIMITS = {
    "matching_radius_km": (1, 50),
    "matching_max_offers": (1, 10),
    "lead_response_minutes": (1, 120),
    "quote_valid_hours": (1, 168),
    "platform_fee_percent": (0, 50),
    "max_photos_per_job": (1, 10),
    "max_upload_mb": (1, 25),
    "dispute_window_hours": (1, 720),
    "ai_daily_user_limit": (1, 100),
    "min_payout_amount": (0, 100000),
}


def setting_problem(key: str, value) -> str | None:
    """Why this value can not be saved, or None when it is fine."""
    if key in NUMBER_LIMITS:
        low, high = NUMBER_LIMITS[key]
        if isinstance(value, bool) or not low <= value <= high:
            return f"{key.replace('_', ' ').capitalize()} must be between {low} and {high}."
    if key == "matching_weights":
        parts = [value.get(k) for k in ("distance", "trust", "response", "category")]
        if any(isinstance(p, bool) or not isinstance(p, (int, float)) or p < 0 for p in parts) or sum(parts) != 100:
            return "The four matching weights must add up to 100."
    if key == "support_email" and value and ("@" not in value or " " in value):
        return "Enter a valid support email."
    return None


def get_setting(db: Session, key: str):
    row = db.get(PlatformSetting, key)
    if row is None:
        return DEFAULT_SETTINGS.get(key)
    return row.value_json


def all_settings(db: Session) -> dict:
    data = dict(DEFAULT_SETTINGS)
    for row in db.query(PlatformSetting).all():
        data[row.key] = row.value_json
    return data


def new_code(prefix: str) -> str:
    return f"{prefix}-{secrets.randbelow(900000) + 100000}"


def audit(db: Session, admin_id, action: str, target_type: str, target_id, reason: str | None = None, **meta):
    db.add(
        AuditLog(
            admin_id=admin_id,
            action=action,
            target_type=target_type,
            target_id=str(target_id),
            reason=reason,
            meta=meta,
        )
    )
