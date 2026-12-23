"""Online payment of a finished job. A job is only paid after a signed provider
message or our own status check, never because the customer came back to the app."""

import hashlib
import logging
from datetime import timedelta

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.enums import JobStatus, PaymentStatus, Role
from app.core.errors import ApiError, conflict
from app.db.base import aware
from app.db.models import Payment, PaymentCheckout, PaymentEvent, ProfessionalProfile, Profile, Refund, UserRole
from app.integrations import payments as provider_api
from app.services.events import queue_event
from app.services.jobs import change_status, now, participants
from app.services.notify import notify
from app.services.platform import new_code

log = logging.getLogger("needora.payments")
CHECKOUT_MINUTES = 30
UNPAID = (PaymentStatus.CASH_DUE, PaymentStatus.INITIATED)


def latest(db: Session, payment: Payment) -> PaymentCheckout | None:
    return db.scalar(select(PaymentCheckout).where(PaymentCheckout.payment_id == payment.id).order_by(PaymentCheckout.created_at.desc()))


def start_checkout(db: Session, payment: Payment, channel: str) -> PaymentCheckout:
    provider = provider_api.active_provider()
    if provider is None:
        raise ApiError(503, "ONLINE_PAYMENT_OFF", "Online payment is not available right now. Please pay cash.")
    if payment.status not in UNPAID:
        raise conflict("PAYMENT_NOT_DUE", "This payment is already settled.")
    refresh(db, payment)
    if payment.status not in UNPAID:
        raise conflict("PAYMENT_NOT_DUE", "This payment is already settled.")

    ref, url = provider_api.start(provider, payment.code, payment.amount, payment.currency)
    row = PaymentCheckout(payment_id=payment.id, provider=provider, ref=ref, channel=channel, amount=payment.amount,
                          currency=payment.currency, url=url, expires_at=now() + timedelta(minutes=CHECKOUT_MINUTES))
    db.add(row)
    payment.status = PaymentStatus.INITIATED
    payment.provider, payment.provider_ref = provider, ref
    db.add(PaymentEvent(payment_id=payment.id, event_type="checkout_started", note=channel, actor_id=payment.customer_id))
    _tell(db, payment)
    return row


def _tell(db: Session, payment: Payment):
    queue_event(db, participants(db, payment.job), "payment.updated", payment_id=str(payment.id), status=payment.status)


def handle_event(db: Session, event: dict, raw: bytes) -> str:
    """One verified provider message. Safe to receive twice."""
    if db.scalar(select(PaymentEvent).where(PaymentEvent.provider_event_id == event["id"])):
        return "duplicate"
    checkout = db.scalar(select(PaymentCheckout).where(PaymentCheckout.ref == event["ref"]))
    if checkout is None:
        raise ApiError(404, "UNKNOWN_CHECKOUT", "No checkout has this reference.")
    # lock the row so cash and online cannot both settle the same payment
    payment = db.scalar(select(Payment).where(Payment.id == checkout.payment_id).with_for_update(of=Payment).execution_options(populate_existing=True))
    record = PaymentEvent(payment_id=payment.id, provider_event_id=event["id"], event_type=event["type"],
                          payload_hash=hashlib.sha256(raw).hexdigest(), verified_at=now())
    db.add(record)

    if event["type"] != "paid":
        if checkout.status == "OPEN":
            checkout.status = {"cancelled": "CANCELLED", "expired": "EXPIRED"}.get(event["type"], "FAILED")
            _back_to_cash(db, payment, checkout)
        return checkout.status.lower()

    if event["amount"] != checkout.amount or event["currency"] != checkout.currency:
        record.event_type = "amount_mismatch"
        record.note = f"Expected {checkout.currency} {checkout.amount}, got {event['currency']} {event['amount']}"
        log.error("Payment %s amount mismatch", payment.code)
        _alert_staff(db, payment, "Payment amount does not match", record.note)
        return "mismatch"

    checkout.status = "PAID"
    if payment.status not in UNPAID:
        # money arrived for something that was already settled, so it has to go back
        record.note = "Paid twice, refund needed"
        db.add(Refund(code=new_code("RF"), payment_id=payment.id, amount=checkout.amount, reason="Paid online after it was already settled"))
        _alert_staff(db, payment, "Customer paid twice", f"{payment.code} needs a refund of Rs {checkout.amount:,}.")
        return "paid_twice"

    payment.method = checkout.channel
    payment.provider, payment.provider_ref = checkout.provider, checkout.ref
    payment.status = PaymentStatus.PAID
    payment.settled_at = now()
    if payment.job.status == JobStatus.COMPLETED:
        change_status(db, payment.job, JobStatus.CLOSED, payment.customer_id, "payment_settled", amount=payment.amount)
    pro = db.get(ProfessionalProfile, payment.professional_id)
    notify(db, payment.customer_id, "payment", "Payment confirmed", f"Rs {payment.amount:,} paid online. Thank you.", job_id=payment.job_id)
    notify(db, pro.user_id, "payment", "Paid online",
           f"The customer paid Rs {payment.amount:,} online. Rs {payment.pro_earning:,} was added to your balance.", job_id=payment.job_id)
    _tell(db, payment)
    return "paid"


def _back_to_cash(db: Session, payment: Payment, checkout: PaymentCheckout):
    """The try did not work. If it was the newest one the job is simply unpaid again."""
    newest = latest(db, payment)
    if payment.status == PaymentStatus.INITIATED and newest.id == checkout.id:
        payment.status = PaymentStatus.CASH_DUE
        _tell(db, payment)


def _alert_staff(db: Session, payment: Payment, title: str, body: str):
    for uid in db.scalars(select(Profile.id).where(Profile.id.in_(select(UserRole.user_id).where(UserRole.role_code == Role.ADMIN)))):
        notify(db, uid, "payment", title, body, payment_id=payment.id)


def refresh(db: Session, payment: Payment) -> PaymentCheckout | None:
    """Brings an open checkout up to date: asks Safepay, or closes one that ran out of time."""
    checkout = latest(db, payment)
    if checkout is None or checkout.status != "OPEN":
        return checkout
    if checkout.provider == "safepay":
        paid = provider_api.ask_safepay(checkout.ref)
        if paid:
            handle_event(db, {"id": f"{checkout.ref}:paid", "type": "paid", "ref": checkout.ref, **paid}, checkout.ref.encode())
            return checkout
    if aware(checkout.expires_at) < now():
        handle_event(db, {"id": f"{checkout.ref}:expired", "type": "expired", "ref": checkout.ref}, checkout.ref.encode())
    return checkout


def stop_for_cash(db: Session, payment: Payment):
    """Customer or pro chose cash while a checkout was open."""
    if payment.status != PaymentStatus.INITIATED:
        return
    checkout = refresh(db, payment)
    if payment.status == PaymentStatus.PAID:
        raise conflict("ALREADY_PAID", "This job was already paid online.")
    if checkout and checkout.status == "OPEN":
        checkout.status = "CANCELLED"
    payment.status = PaymentStatus.CASH_DUE
    db.add(PaymentEvent(payment_id=payment.id, event_type="switched_to_cash"))
