import uuid

from fastapi import APIRouter, Depends, Request
from fastapi.responses import FileResponse

from app.core.config import settings
from app.core.deps import current_user
from app.core.errors import ApiError, not_found
from app.db.models import Profile
from app.db.session import get_db
from app.integrations import storage
from app.schemas.requests import UploadIn
from app.services.platform import get_setting

router = APIRouter(tags=["files"])

PURPOSE_BUCKET = {
    "job": "job-media",
    "completion": "job-media",
    "chat": "job-media",
    "avatar": "profile-avatars",
    "document": "professional-docs",
    "portfolio": "portfolio",
    "dispute": "support-evidence",
}


@router.post("/uploads")
def prepare_upload(body: UploadIn, user: Profile = Depends(current_user), db=Depends(get_db)):
    """Step 1 of an upload: get a short-lived URL, PUT the file there, then send
    the returned `path` with the job / profile / document request."""
    bucket = PURPOSE_BUCKET[body.purpose]
    ext = storage.ALLOWED_TYPES.get(body.content_type)
    if ext is None:
        raise ApiError(400, "FILE_TYPE_NOT_ALLOWED", "Only photos, short videos, voice notes and PDF files are allowed.")
    path = f"{user.id}/{uuid.uuid4().hex}.{ext}"
    target = storage.upload_target(bucket, path, body.content_type)
    return {"bucket": bucket, "path": path, "max_mb": get_setting(db, "max_upload_mb"), **target}


@router.put("/files/upload/{token}")
async def local_upload(token: str, request: Request):
    """Only used when STORAGE_MODE=local. Supabase handles this itself."""
    data = storage.read_file_token(token, "upload")
    body = await request.body()
    if len(body) > settings.max_upload_mb * 1024 * 1024:
        raise ApiError(413, "FILE_TOO_LARGE", f"Files must be under {settings.max_upload_mb} MB.")
    if not body:
        raise ApiError(400, "EMPTY_FILE", "The file is empty.")
    target = storage.local_path(data["b"], data["p"])
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(body)
    return {"ok": True, "path": data["p"]}


@router.get("/files/{token}")
def local_download(token: str):
    data = storage.read_file_token(token, "read")
    target = storage.local_path(data["b"], data["p"])
    if not target.exists():
        raise not_found("File")
    return FileResponse(target)
