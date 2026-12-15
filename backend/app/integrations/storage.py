"""File storage. Local disk for development, Supabase Storage (private buckets) for real use.

Apps never get a permanent link to a private file. They ask the API, the API checks
who they are, then hands back a short-lived signed URL.
"""

from datetime import datetime, timedelta, timezone
from pathlib import Path

import httpx
import jwt

from app.core.config import settings
from app.core.errors import ApiError

BUCKETS = {"profile-avatars", "job-media", "professional-docs", "support-evidence", "portfolio"}
LOCAL_ROOT = Path(__file__).resolve().parents[2] / "storage"

ALLOWED_TYPES = {
    "image/jpeg": "jpg",
    "image/png": "png",
    "image/webp": "webp",
    "video/mp4": "mp4",
    "audio/mp4": "m4a",
    "audio/m4a": "m4a",
    "audio/aac": "aac",
    "application/pdf": "pdf",
}


def _file_token(bucket: str, path: str, action: str, minutes: int, content_type: str = "") -> str:
    exp = datetime.now(timezone.utc) + timedelta(minutes=minutes)
    return jwt.encode(
        {"b": bucket, "p": path, "a": action, "ct": content_type, "exp": exp}, settings.app_secret, algorithm="HS256"
    )


def read_file_token(token: str, action: str) -> dict:
    try:
        data = jwt.decode(token, settings.app_secret, algorithms=["HS256"])
    except jwt.PyJWTError:
        raise ApiError(403, "LINK_EXPIRED", "This file link has expired.")
    if data.get("a") != action:
        raise ApiError(403, "LINK_INVALID", "This file link is not valid.")
    return data


def _supabase_headers() -> dict:
    key = settings.supabase_service_role_key
    return {"Authorization": f"Bearer {key}", "apikey": key}


def upload_target(bucket: str, path: str, content_type: str) -> dict:
    if bucket not in BUCKETS:
        raise ApiError(400, "BAD_BUCKET", "Unknown storage bucket")
    if content_type not in ALLOWED_TYPES:
        raise ApiError(400, "FILE_TYPE_NOT_ALLOWED", "Only photos, short videos, voice notes and PDF files are allowed.")

    if settings.storage_mode == "supabase":
        url = f"{settings.supabase_url}/storage/v1/object/upload/sign/{bucket}/{path}"
        res = httpx.post(url, headers=_supabase_headers(), timeout=15)
        if res.status_code >= 400:
            raise ApiError(502, "STORAGE_ERROR", "Could not prepare the upload. Try again.")
        signed = res.json()["url"]
        return {"upload_url": f"{settings.supabase_url}/storage/v1{signed}", "method": "PUT", "headers": {"Content-Type": content_type}}

    token = _file_token(bucket, path, "upload", 15, content_type)
    return {
        "upload_url": f"{settings.public_base_url}/api/v1/files/upload/{token}",
        "method": "PUT",
        "headers": {"Content-Type": content_type},
    }


def signed_url(bucket: str, path: str | None, minutes: int = 10) -> str | None:
    if not path:
        return None
    if path.startswith("seed/"):
        return f"{settings.public_base_url}/static/{path}"
    if settings.storage_mode == "supabase":
        url = f"{settings.supabase_url}/storage/v1/object/sign/{bucket}/{path}"
        res = httpx.post(url, headers=_supabase_headers(), json={"expiresIn": minutes * 60}, timeout=15)
        if res.status_code >= 400:
            return None
        return f"{settings.supabase_url}/storage/v1{res.json()['signedURL']}"
    token = _file_token(bucket, path, "read", minutes)
    return f"{settings.public_base_url}/api/v1/files/{token}"


def local_path(bucket: str, path: str) -> Path:
    full = (LOCAL_ROOT / bucket / path).resolve()
    if LOCAL_ROOT.resolve() not in full.parents:
        raise ApiError(400, "BAD_PATH", "Invalid file path")
    return full


def file_exists(bucket: str, path: str) -> bool:
    if settings.storage_mode == "supabase":
        return True  # Supabase only signs paths it will accept; we trust the path we generated
    return local_path(bucket, path).exists()
