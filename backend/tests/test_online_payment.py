"""Online payment: only a signed message for the right amount closes a job."""

import json
from datetime import timedelta

import pytest

from app.db.models import PaymentCheckout
from app.db.session import SessionLocal
from app.integrations import payments as provider_api
from app.services.jobs import now
from tests.conftest import login, staff_login

API = "/api/v1"


@pytest.fixture
def due(client):
    """A finished job that still has to be paid."""
    customer = login(client, "0300 1234567")
    pro = login(client, "+923011111111", "professional")
    address = client.get(f"{API}/addresses", headers=customer).json()["items"][0]
    cat = next(c for c in client.get(f"{API}/categories").json()["items"] if c["slug"] == "plumbing")
    job = client.post(f"{API}/jobs", headers=customer, json={"category_id": cat["id"], "address_id": address["id"], "customer_confirmed_category": True}).json()
    pro_id = client.get(f"{API}/pro/me", headers=pro).json()["id"]
    assert client.post(f"{API}/jobs/{job['id']}/request-pro", headers=customer, json={"professional_id": pro_id}).status_code == 200
    lead = next(l for l in client.get(f"{API}/pro/leads", headers=pro).json()["items"] if l["job"]["id"] == job["id"])
    base = f"{API}/pro/jobs/{job['id']}"
    assert client.post(f"{API}/pro/leads/{lead['id']}/accept", headers=pro).status_code == 200
    client.post(f"{base}/depart", headers=pro)
    client.post(f"{base}/arrive", headers=pro, json={})
    quote = client.post(f"{base}/quotes", headers=pro, json={"items": [{"label": "Work", "kind": "labour", "amount": 1500}], "scope": "Work"}).json()
    client.post(f"{API}/quotes/{quote['id']}/accept", headers=customer)
    client.post(f"{base}/start", headers=pro)
    client.post(f"{base}/request-completion", headers=pro, json={"note": "Done"})
    done = client.post(f"{API}/jobs/{job['id']}/completion/confirm", headers=customer).json()
    return {"customer": customer, "pro": pro, "job": job["id"], "payment": done["payment"]}


def _start(client, due, channel="CARD"):
    r = client.post(f"{API}/payments/checkout", headers=due["customer"], json={"payment_id": due["payment"]["id"], "channel": channel})
    assert r.status_code == 201, r.text
    return r.json()["checkout"]["url"].rsplit("/", 1)[1]


def _event(client, ref, amount, kind="paid", event_id=None, signature=None):
    raw = json.dumps({"id": event_id or f"{ref}:{kind}", "type": kind, "ref": ref, "amount": amount, "currency": "PKR"}).encode()
    return client.post(f"{API}/payments/webhook/test", content=raw, headers={"X-Needora-Signature": signature or provider_api.sign_test_event(raw)})


def _status(client, due):
    return client.get(f"{API}/payments/{due['payment']['id']}/checkout", headers=due["customer"]).json()


def test_paid_on_the_practice_page(client, due):
    before = client.get(f"{API}/pro/earnings", headers=due["pro"]).json()["available_balance"]
    ref = _start(client, due, "JAZZCASH")
    page = client.get(f"{API}/pay/test/{ref}")
    assert "No real money" in page.text
    assert _status(client, due)["payment"]["status"] == "INITIATED"  # opening the page is not paying
    assert "Payment done" in client.post(f"{API}/pay/test/{ref}", data={"outcome": "paid"}).text
    pay = _status(client, due)["payment"]
    assert pay["status"] == "PAID" and pay["method"] == "JAZZCASH" and pay["test_mode"]
    assert client.get(f"{API}/jobs/{due['job']}", headers=due["customer"]).json()["status"] == "CLOSED"
    after = client.get(f"{API}/pro/earnings", headers=due["pro"]).json()["available_balance"]
    assert after - before == round(due["payment"]["amount"] * 0.9)
    r = client.post(f"{API}/payments/checkout", headers=due["customer"], json={"payment_id": due["payment"]["id"]})
    assert r.status_code == 409


def test_bad_signature_wrong_amount_and_duplicate(client, due):
    ref, amount = _start(client, due), due["payment"]["amount"]
    assert _event(client, ref, amount, signature="0" * 64).status_code == 401
    assert _event(client, ref, 1, event_id="low").json()["result"] == "mismatch"
    assert _status(client, due)["payment"]["status"] == "INITIATED"
    assert _event(client, ref, amount).json()["result"] == "paid"
    assert _event(client, ref, amount).json()["result"] == "duplicate"


@pytest.mark.parametrize("outcome", ["failed", "cancelled"])
def test_failed_try_leaves_cash_open(client, due, outcome):
    ref = _start(client, due)
    client.post(f"{API}/pay/test/{ref}", data={"outcome": outcome})
    state = _status(client, due)
    assert state["payment"]["status"] == "CASH_DUE" and state["checkout"]["status"] == outcome.upper()
    _start(client, due)  # can try again


def test_expired_checkout_and_late_money(client, due):
    ref = _start(client, due)
    with SessionLocal() as db:
        row = db.query(PaymentCheckout).filter_by(ref=ref).one()
        row.expires_at = now() - timedelta(minutes=1)
        db.commit()
    assert _status(client, due)["checkout"]["status"] == "EXPIRED"
    assert _event(client, ref, due["payment"]["amount"]).json()["result"] == "paid"  # late, but the money did arrive


def test_cash_first_then_online_creates_a_refund(client, due):
    ref = _start(client, due)
    r = client.post(f"{API}/payments/{due['payment']['id']}/confirm-cash", headers=due["pro"])
    assert r.json()["status"] == "CASH_CONFIRMED"
    assert _event(client, ref, due["payment"]["amount"]).json()["result"] == "paid_twice"
    refunds = client.get(f"{API}/admin/refunds", headers=staff_login(client)).json()["items"]
    assert any(x["payment_id"] == due["payment"]["id"] and x["status"] == "PENDING" for x in refunds)


def test_other_customers_cannot_use_it(client, due):
    other = login(client, "0300 5550009")
    assert client.post(f"{API}/payments/checkout", headers=other, json={"payment_id": due["payment"]["id"]}).status_code == 404


def test_off_without_a_provider(client, due, monkeypatch):
    monkeypatch.setattr(provider_api.settings, "payment_provider", "")
    assert client.get(f"{API}/payments/options").json()["online"] is False
    r = client.post(f"{API}/payments/checkout", headers=due["customer"], json={"payment_id": due["payment"]["id"]})
    assert r.status_code == 503


def test_safepay_webhook_is_never_trusted_alone(client, due, monkeypatch):
    """A fake webhook changes nothing until our own status check says paid."""
    monkeypatch.setattr(provider_api, "active_provider", lambda: "safepay")
    monkeypatch.setattr(provider_api, "start", lambda *a: ("track_" + due["payment"]["id"], "https://example.test"))
    answer = {"paid": None}
    monkeypatch.setattr(provider_api, "ask_safepay", lambda ref: answer["paid"])
    client.post(f"{API}/payments/checkout", headers=due["customer"], json={"payment_id": due["payment"]["id"]})
    hook = {"data": {"tracker": "track_" + due["payment"]["id"], "state": "PAID"}}
    assert client.post(f"{API}/payments/webhook/safepay", json=hook).status_code == 200
    assert _status(client, due)["payment"]["status"] == "INITIATED"
    answer["paid"] = {"amount": due["payment"]["amount"], "currency": "PKR"}
    client.post(f"{API}/payments/webhook/safepay", json=hook)
    assert _status(client, due)["payment"]["status"] == "PAID"
