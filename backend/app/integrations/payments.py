"""Online payment providers (guide 5.6). Card details never reach our server.

test     Needora's own practice checkout page. No real money, always marked as a test.
safepay  Hosted Safepay checkout, needs PAYMENT_PUBLIC_KEY and PAYMENT_SECRET_KEY.
"""

import hashlib
import hmac
import json
import logging
import secrets
from urllib.parse import urlencode

import httpx

from app.core.config import settings
from app.core.errors import ApiError

log = logging.getLogger("needora.payments")


def active_provider() -> str | None:
    """None = online payment is off and the apps only offer cash."""
    if settings.payment_provider == "test" and settings.app_env != "production":
        return "test"
    if settings.payment_provider == "safepay" and settings.payment_secret_key and settings.payment_public_key:
        return "safepay"
    return None


# ---------- test provider ----------

def _test_secret() -> bytes:
    if settings.payment_webhook_secret:
        return settings.payment_webhook_secret.encode()
    return hmac.new(settings.app_secret.encode(), b"needora-test-payments", hashlib.sha256).digest()


def sign_test_event(raw: bytes) -> str:
    return hmac.new(_test_secret(), raw, hashlib.sha256).hexdigest()


def read_test_event(raw: bytes, signature: str | None) -> dict:
    if not signature or not hmac.compare_digest(sign_test_event(raw), signature):
        raise ApiError(401, "BAD_SIGNATURE", "The payment message could not be verified.")
    try:
        event = json.loads(raw)
        return {"id": str(event["id"]), "type": str(event["type"]), "ref": str(event["ref"]),
                "amount": int(event["amount"]), "currency": str(event["currency"])}
    except (ValueError, KeyError, TypeError):
        raise ApiError(400, "BAD_EVENT", "The payment message is not complete.")


# ---------- Safepay ----------
# Written from the public Safepay docs. It has not been run against a real sandbox account yet.

def _safepay_host() -> str:
    return "https://api.getsafepay.com" if settings.payment_mode == "live" else "https://sandbox.api.getsafepay.com"


def _safepay(method: str, path: str, body: dict | None = None) -> dict:
    try:
        res = httpx.request(method, _safepay_host() + path, json=body, timeout=15,
                            headers={"X-SFPY-MERCHANT-SECRET": settings.payment_secret_key})
        res.raise_for_status()
        return res.json()
    except (httpx.HTTPError, ValueError) as e:
        log.error("Safepay call failed: %s %s", path.split("/track_")[0], type(e).__name__)
        raise ApiError(502, "PAYMENT_PROVIDER_DOWN", "The payment service did not answer. Try again or pay cash.")


def start(provider: str, order_id: str, amount: int, currency: str) -> tuple[str, str]:
    """Creates the checkout at the provider. Returns (reference, page the customer opens)."""
    base = settings.public_base_url.rstrip("/") + "/api/v1/pay"
    if provider == "test":
        ref = "test_" + secrets.token_urlsafe(24)
        return ref, f"{base}/test/{ref}"

    data = _safepay("POST", "/order/payments/v3/", {
        "merchant_api_key": settings.payment_public_key, "intent": "CYBERSOURCE", "mode": "payment", "currency": currency,
        "amount": amount * 100,  # Safepay counts in paisa
        "metadata": {"source": "hosted", "order_id": order_id},
    })
    token = _safepay("POST", "/client/passport/v1/token")
    try:
        tracker, tbt = data["data"]["tracker"]["token"], token["data"]
    except (KeyError, TypeError):
        raise ApiError(502, "PAYMENT_PROVIDER_DOWN", "The payment service gave an unexpected answer. Please pay cash.")
    query = urlencode({"environment": "production" if settings.payment_mode == "live" else "sandbox", "tracker": tracker, "tbt": tbt,
                       "source": "hosted", "redirect_url": f"{base}/done", "cancel_url": f"{base}/done"})
    return tracker, f"{_safepay_host()}/embedded/?{query}"


def ask_safepay(tracker: str) -> dict | None:
    """Server to server status check. Returns the paid amount, or None while it is not paid."""
    data = _safepay("GET", f"/reporter/api/v1/payments/{tracker}").get("data") or {}
    info = data.get("tracker") if isinstance(data.get("tracker"), dict) else data
    if info.get("state") != "TRACKER_ENDED":
        return None
    totals = (data.get("purchase_totals") or info.get("purchase_totals") or {}).get("quote_amount") or {}
    # a missing amount stays None and is refused later, we never assume it was right
    paid = totals.get("amount")
    return {"amount": None if paid is None else int(paid) // 100, "currency": totals.get("currency")}


def find_tracker(value) -> str | None:
    """The tracker id anywhere inside a Safepay webhook body."""
    if isinstance(value, str):
        return value if value.startswith("track_") else None
    children = value.values() if isinstance(value, dict) else value if isinstance(value, list) else []
    return next((t for t in map(find_tracker, children) if t), None)
