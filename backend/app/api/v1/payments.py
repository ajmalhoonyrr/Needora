"""Online payment routes: start, status, webhooks and the practice checkout page."""

import json
import uuid
from html import escape

from fastapi import APIRouter, Depends, Form, Request
from fastapi.responses import HTMLResponse
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.deps import require_customer
from app.core.errors import ApiError, not_found
from app.db.base import aware
from app.db.models import Payment, PaymentCheckout, Profile
from app.db.session import get_db
from app.integrations import payments as provider_api
from app.schemas.requests import CheckoutIn
from app.schemas.views import iso, payment_view
from app.services import checkout as checkout_service
from app.services.jobs import now

router = APIRouter(tags=["online payments"])


def _own(db: Session, payment_id, user: Profile) -> Payment:
    try:
        payment = db.get(Payment, uuid.UUID(str(payment_id)))
    except ValueError:
        payment = None
    if payment is None or payment.customer_id != user.id:
        raise not_found("Payment")
    return payment


def _view(payment: Payment, row: PaymentCheckout | None) -> dict:
    return {
        "payment": payment_view(payment),
        "checkout": {"status": row.status, "url": row.url, "channel": row.channel, "expires_at": iso(row.expires_at),
                     "test_mode": row.provider == "test"} if row else None,
    }


@router.get("/payments/options")
def options():
    """The app only shows card and wallets when this says online is on."""
    provider = provider_api.active_provider()
    return {"cash": True, "online": provider is not None, "test_mode": provider == "test"}


@router.post("/payments/checkout", status_code=201)
def start(body: CheckoutIn, user: Profile = Depends(require_customer), db: Session = Depends(get_db)):
    payment = _own(db, body.payment_id, user)
    row = checkout_service.start_checkout(db, payment, body.channel)
    db.commit()
    return _view(payment, row)


@router.get("/payments/{payment_id}/checkout")
def status(payment_id: str, user: Profile = Depends(require_customer), db: Session = Depends(get_db)):
    payment = _own(db, payment_id, user)
    row = checkout_service.refresh(db, payment)
    db.commit()
    return _view(payment, row)


# ---------- messages from the provider ----------

@router.post("/payments/webhook/test")
async def test_webhook(request: Request, db: Session = Depends(get_db)):
    raw = await request.body()
    event = provider_api.read_test_event(raw, request.headers.get("x-needora-signature"))
    result = checkout_service.handle_event(db, event, raw)
    db.commit()
    return {"ok": True, "result": result}


@router.post("/payments/webhook/safepay")
def safepay_webhook(body: dict, db: Session = Depends(get_db)):
    # The body is only a hint that something changed. We ask Safepay ourselves before
    # trusting anything, so a fake webhook can never mark a job as paid.
    ref = provider_api.find_tracker(body)
    row = db.scalar(select(PaymentCheckout).where(PaymentCheckout.ref == ref, PaymentCheckout.provider == "safepay")) if ref else None
    if row:
        checkout_service.refresh(db, db.get(Payment, row.payment_id))
        db.commit()
    return {"ok": True}


# ---------- practice checkout page (test provider) ----------

PAGE = """<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1"><meta name="robots" content="noindex"><title>Needora test payment</title>
<style>
body{{margin:0;background:#f4f7fc;font-family:system-ui,sans-serif;color:#0b1f3a}}
main{{max-width:420px;margin:0 auto;padding:24px 18px}}
.test{{background:#fff4dc;color:#7a4a00;border-radius:12px;padding:12px 14px;font-size:14px;line-height:1.45}}
.card{{background:#fff;border:1px solid #e3eaf5;border-radius:18px;padding:20px;margin-top:16px}}
h1{{font-size:20px;margin:0 0 4px}} .amount{{font-size:30px;font-weight:700;margin:14px 0 2px}} p{{margin:0;color:#5a6b85;font-size:14px}}
button{{width:100%;padding:15px;border-radius:12px;font-size:15px;font-weight:600;margin-top:10px;cursor:pointer;border:1px solid #d5deef;background:#fff;color:#0b1f3a}}
button.pay{{background:#0062f0;border-color:#0062f0;color:#fff;margin-top:20px}}
</style></head><body><main><div class="test"><b>Test mode.</b> This is a practice page. No real money moves and no card is needed.</div>
<div class="card">{content}</div></main></body></html>"""


def _page(content: str, code: int = 200) -> HTMLResponse:
    return HTMLResponse(PAGE.format(content=content), status_code=code, headers={"Cache-Control": "no-store", "X-Frame-Options": "DENY"})


def _test_checkout(db: Session, ref: str) -> PaymentCheckout | None:
    if provider_api.active_provider() != "test":
        return None
    return db.scalar(select(PaymentCheckout).where(PaymentCheckout.ref == ref, PaymentCheckout.provider == "test"))


@router.get("/pay/test/{ref}", response_class=HTMLResponse, include_in_schema=False)
def test_page(ref: str, db: Session = Depends(get_db)):
    row = _test_checkout(db, ref)
    if row is None:
        return _page("<h1>Payment not found</h1><p>Go back to the Needora app and try again.</p>", 404)
    if row.status != "OPEN" or aware(row.expires_at) < now():
        return _page("<h1>This page is closed</h1><p>Go back to the Needora app to see the payment.</p>")
    payment = db.get(Payment, row.payment_id)
    channel = {"CARD": "Card", "JAZZCASH": "JazzCash", "EASYPAISA": "Easypaisa"}[row.channel]
    return _page(f"""<h1>{escape(payment.job.title)}</h1><p>{payment.code} by {channel}</p>
<div class="amount">Rs {row.amount:,}</div>
<form method="post"><button class="pay" name="outcome" value="paid">Pay (test)</button>
<button name="outcome" value="failed">Make it fail</button><button name="outcome" value="cancelled">Cancel</button></form>""")


@router.post("/pay/test/{ref}", response_class=HTMLResponse, include_in_schema=False)
def test_pay(ref: str, outcome: str = Form(...), db: Session = Depends(get_db)):
    row = _test_checkout(db, ref)
    if row is None or outcome not in ("paid", "failed", "cancelled"):
        raise ApiError(404, "UNKNOWN_CHECKOUT", "This payment was not found.")
    if row.status == "OPEN" and aware(row.expires_at) >= now():
        # goes through the same signed message a real provider would send
        raw = json.dumps({"id": f"{ref}:{outcome}", "type": outcome, "ref": ref, "amount": row.amount, "currency": row.currency}).encode()
        checkout_service.handle_event(db, provider_api.read_test_event(raw, provider_api.sign_test_event(raw)), raw)
        db.commit()
    text = {"PAID": "Payment done", "FAILED": "Payment failed", "CANCELLED": "Payment cancelled"}.get(row.status, "This page is closed")
    return _page(f"<h1>{text}</h1><p>You can go back to the Needora app now.</p>")


@router.get("/pay/done", response_class=HTMLResponse, include_in_schema=False)
def done():
    return HTMLResponse("""<!doctype html><meta name="viewport" content="width=device-width, initial-scale=1"><title>Needora</title>
<body style="font-family:system-ui,sans-serif;padding:32px;text-align:center;color:#0b1f3a"><h1 style="font-size:20px">Go back to the Needora app</h1>
<p>We are checking your payment. The app shows the result in a moment.</p></body>""")
