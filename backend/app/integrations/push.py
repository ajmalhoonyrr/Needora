"""Firebase Cloud Messaging (HTTP v1). Skipped quietly until FCM is configured."""

import json
import logging
import threading
import time

import httpx
import jwt

from app.core.config import settings

log = logging.getLogger("needora.push")
_token_cache = {"value": None, "expires": 0}


def fcm_ready() -> bool:
    return bool(settings.fcm_project_id and settings.fcm_service_account_file)


def _access_token() -> str:
    if _token_cache["value"] and _token_cache["expires"] > time.time() + 60:
        return _token_cache["value"]
    with open(settings.fcm_service_account_file, encoding="utf-8") as f:
        account = json.load(f)
    now = int(time.time())
    assertion = jwt.encode(
        {
            "iss": account["client_email"],
            "scope": "https://www.googleapis.com/auth/firebase.messaging",
            "aud": "https://oauth2.googleapis.com/token",
            "iat": now,
            "exp": now + 3600,
        },
        account["private_key"],
        algorithm="RS256",
    )
    res = httpx.post(
        "https://oauth2.googleapis.com/token",
        data={"grant_type": "urn:ietf:params:oauth:grant-type:jwt-bearer", "assertion": assertion},
        timeout=10,
    )
    res.raise_for_status()
    data = res.json()
    _token_cache.update(value=data["access_token"], expires=now + data.get("expires_in", 3600))
    return data["access_token"]


def _send_all(jobs: list):
    from sqlalchemy import select

    from app.db.models import DeviceToken
    from app.db.session import SessionLocal

    db = SessionLocal()
    try:
        url = f"https://fcm.googleapis.com/v1/projects/{settings.fcm_project_id}/messages:send"
        headers = {"Authorization": f"Bearer {_access_token()}"}
        for user_id, title, body, data in jobs:
            tokens = db.scalars(select(DeviceToken).where(DeviceToken.user_id == user_id)).all()
            for t in tokens:
                msg = {"message": {"token": t.token, "notification": {"title": title, "body": body}, "data": data}}
                res = httpx.post(url, json=msg, headers=headers, timeout=10)
                if res.status_code == 404 or "UNREGISTERED" in res.text:
                    db.delete(t)  # app was uninstalled, clean up the token
                elif res.status_code >= 400:
                    log.warning("push failed %s %s", res.status_code, res.text[:200])
        db.commit()
    except Exception:
        log.exception("push sending failed")
    finally:
        db.close()


def send_push_batch(jobs: list):
    if not fcm_ready():
        return
    threading.Thread(target=_send_all, args=(jobs,), daemon=True).start()
