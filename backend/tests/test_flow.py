"""End to end: customer request -> pro accepts -> visit -> quote -> work -> completion -> cash -> review,
with live events reaching the right people."""

from app.core.realtime import hub
from tests.conftest import login, staff_login

API = "/api/v1"


def _category(client, slug):
    items = client.get(f"{API}/categories").json()["items"]
    return next(c for c in items if c["slug"] == slug)


def test_catalogue_has_16_categories(client):
    r = client.get(f"{API}/categories")
    assert r.status_code == 200
    assert len(r.json()["items"]) == 16
    assert client.get(f"{API}/cms/categories").json() == r.json()


def test_full_job_flow(client):
    customer = login(client, "0300 1234567")
    me = client.get(f"{API}/me", headers=customer).json()
    address = client.get(f"{API}/addresses", headers=customer).json()["items"][0]
    plumbing = _category(client, "plumbing")

    # upload a photo the way the app does
    up = client.post(f"{API}/uploads", headers=customer, json={"purpose": "job", "content_type": "image/jpeg"}).json()
    put = client.put(up["upload_url"].replace("http://localhost:8000", ""), content=b"fake-jpeg", headers={"Content-Type": "image/jpeg"})
    assert put.status_code == 200

    r = client.post(f"{API}/jobs", headers=customer, json={
        "category_id": plumbing["id"], "title": "Leaking kitchen tap", "description": "Tap under the sink leaks",
        "address_id": address["id"], "media": [{"path": up["path"], "media_type": "photo"}],
        "customer_confirmed_category": True,
    })
    assert r.status_code == 201, r.text
    job = r.json()
    assert job["status"] == "PENDING_MATCH"
    assert job["visit_fee"] == 500
    assert len(job["media"]) == 1 and job["media"][0]["url"]

    matches = client.get(f"{API}/jobs/{job['id']}/matches", headers=customer).json()["items"]
    names = [m["name"] for m in matches]
    assert "Bilal Ahmed" in names and "Sana Raza" not in names  # Sana does cleaning only
    bilal = next(m for m in matches if m["name"] == "Bilal Ahmed")

    hub.sent.clear()
    r = client.post(f"{API}/jobs/{job['id']}/request-pro", headers=customer, json={"professional_id": bilal["id"]})
    assert r.status_code == 200, r.text
    # before he answers, the customer already sees who the request went to
    waiting = client.get(f"{API}/jobs/{job['id']}", headers=customer).json()
    assert waiting["professional"] is None
    assert waiting["requested_professional"]["name"] == "Bilal Ahmed"

    pro = login(client, "+923011111111", "professional")
    pro_me = client.get(f"{API}/pro/me", headers=pro).json()
    # the pro got a live notification
    assert any(ch == f"user:{pro_me['user_id']}" and e["type"] == "notification.new" for ch, e in hub.sent)

    leads = client.get(f"{API}/pro/leads", headers=pro).json()["items"]
    lead = next(l for l in leads if l["job"]["id"] == job["id"])
    assert lead["is_direct"] is True
    assert "address_text" not in lead["job"]["address"]  # exact address hidden before accepting

    hub.sent.clear()
    r = client.post(f"{API}/pro/leads/{lead['id']}/accept", headers=pro, headers_extra=None) if False else \
        client.post(f"{API}/pro/leads/{lead['id']}/accept", headers={**pro, "Idempotency-Key": "k1"})
    assert r.status_code == 200, r.text
    pj = r.json()
    assert pj["status"] == "BOOKED"
    assert "arrival_code" not in pj["booking"]
    # customer screen gets a live job.updated event
    assert any(ch == f"user:{me['id']}" and e["type"] == "job.updated" for ch, e in hub.sent)
    # same idempotency key does not double book
    again = client.post(f"{API}/pro/leads/{lead['id']}/accept", headers={**pro, "Idempotency-Key": "k1"})
    assert again.status_code == 200

    cj = client.get(f"{API}/jobs/{job['id']}", headers=customer).json()
    assert cj["professional"]["name"] == "Bilal Ahmed"
    code = cj["booking"]["arrival_code"]

    # cannot start before quote
    assert client.post(f"{API}/pro/jobs/{job['id']}/start", headers=pro).status_code == 409
    assert client.post(f"{API}/pro/jobs/{job['id']}/depart", headers=pro).status_code == 200
    assert client.post(f"{API}/pro/jobs/{job['id']}/location", headers=pro).status_code in (404, 405)
    assert client.post(f"{API}/pro/location", headers=pro, json={"latitude": 30.662, "longitude": 73.109}).status_code == 200
    wrong = client.post(f"{API}/pro/jobs/{job['id']}/arrive", headers=pro, json={"code": "0000" if code != "0000" else "1111"})
    assert wrong.status_code == 400
    assert client.post(f"{API}/pro/jobs/{job['id']}/arrive", headers=pro, json={"code": code}).status_code == 200

    q = client.post(f"{API}/pro/jobs/{job['id']}/quotes", headers=pro, json={
        "items": [{"label": "Washer replacement", "kind": "labour", "amount": 800}, {"label": "Washer", "kind": "parts", "amount": 350}],
        "scope": "Replace tap washer", "estimated_minutes": 45,
    })
    assert q.status_code == 201, q.text
    quote = q.json()
    assert quote["total"] == 1650
    assert client.post(f"{API}/pro/jobs/{job['id']}/start", headers=pro).status_code == 409  # still waiting approval

    r = client.post(f"{API}/quotes/{quote['id']}/accept", headers=customer)
    assert r.status_code == 200, r.text
    assert client.post(f"{API}/pro/jobs/{job['id']}/start", headers=pro).json()["status"] == "IN_PROGRESS"

    # chat both ways
    assert client.post(f"{API}/jobs/{job['id']}/messages", headers=customer, json={"body": "Gate is open"}).status_code == 201
    msgs = client.get(f"{API}/jobs/{job['id']}/messages", headers=pro).json()["items"]
    assert msgs[-1]["body"] == "Gate is open"

    r = client.post(f"{API}/pro/jobs/{job['id']}/request-completion", headers=pro, json={"note": "Washer replaced"})
    assert r.json()["status"] == "COMPLETION_REQUESTED"
    r = client.post(f"{API}/jobs/{job['id']}/completion/confirm", headers=customer)
    assert r.status_code == 200, r.text
    done = r.json()
    assert done["status"] == "COMPLETED"
    payment = done["payment"]
    assert payment["amount"] == 1650 and payment["status"] == "CASH_DUE"
    assert "platform_fee" not in payment

    assert client.post(f"{API}/payments/{payment['id']}/confirm-cash", headers=customer).json()["status"] == "CASH_DUE"
    r = client.post(f"{API}/payments/{payment['id']}/confirm-cash", headers=pro).json()
    assert r["status"] == "CASH_CONFIRMED" and r["platform_fee"] == 165 and r["pro_earning"] == 1485
    assert client.get(f"{API}/jobs/{job['id']}", headers=customer).json()["status"] == "CLOSED"

    r = client.post(f"{API}/jobs/{job['id']}/reviews", headers=customer, json={"rating": 5, "text": "Quick and clean"})
    assert r.status_code == 201
    assert client.post(f"{API}/jobs/{job['id']}/reviews", headers=customer, json={"rating": 4}).status_code == 409

    earnings = client.get(f"{API}/pro/earnings", headers=pro).json()
    assert earnings["total_earned"] >= 1485
    events = [e["event_type"] for e in client.get(f"{API}/jobs/{job['id']}/events", headers=customer).json()["items"]]
    for step in ("created", "pro_accepted", "pro_arrived", "quote_sent", "quote_approved", "work_started", "completion_confirmed", "payment_settled"):
        assert step in events

    # admin sees it all
    admin = staff_login(client)
    dash = client.get(f"{API}/admin/dashboard", headers=admin).json()
    assert dash["revenue_week"] >= 1650
    aj = client.get(f"{API}/admin/jobs/{job['id']}", headers=admin).json()
    assert aj["customer"]["phone"] == "+923001234567"


def test_other_users_cannot_see_job(client):
    customer = login(client, "+923001234567")
    plumbing = _category(client, "plumbing")
    address = client.get(f"{API}/addresses", headers=customer).json()["items"][0]
    job = client.post(f"{API}/jobs", headers=customer, json={
        "category_id": plumbing["id"], "address_id": address["id"], "customer_confirmed_category": True}).json()

    stranger = login(client, "+923009999999")
    assert client.get(f"{API}/jobs/{job['id']}", headers=stranger).status_code == 404
    other_pro = login(client, "+923022222222", "professional")
    assert client.get(f"{API}/pro/jobs/{job['id']}", headers=other_pro).status_code == 404
    assert client.get(f"{API}/admin/dashboard", headers=customer).status_code == 403
    assert client.get(f"{API}/jobs", headers={"Authorization": "Bearer nope"}).status_code == 401

    # cancel before anyone accepts
    r = client.post(f"{API}/jobs/{job['id']}/cancel", headers=customer, json={"reason": "Fixed it myself"})
    assert r.json()["status"] == "CANCELLED"


def test_pro_application_and_admin_approval(client):
    pro = login(client, "+923216666666", "professional")
    cat = _category(client, "carpentry")
    r = client.post(f"{API}/pro/application", headers=pro, json={
        "public_name": "Kashif Mehmood", "city": "Sahiwal", "experience_years": 3, "category_ids": [cat["id"]],
        "areas": [{"city": "Sahiwal", "area_name": "Model Town", "latitude": 30.66, "longitude": 73.11}], "submit": True})
    assert r.status_code == 400 and r.json()["error"]["code"] == "DOCUMENTS_MISSING"

    for doc in ("CNIC_FRONT", "CNIC_BACK", "SELFIE"):
        up = client.post(f"{API}/uploads", headers=pro, json={"purpose": "document", "content_type": "image/jpeg"}).json()
        client.put(up["upload_url"].replace("http://localhost:8000", ""), content=b"img", headers={"Content-Type": "image/jpeg"})
        assert client.post(f"{API}/pro/documents", headers=pro, json={"document_type": doc, "path": up["path"]}).status_code == 201
    assert client.post(f"{API}/pro/application/submit", headers=pro).json()["verification_status"] == "SUBMITTED"
    assert client.patch(f"{API}/pro/me", headers=pro, json={"is_online": True}).status_code == 403

    admin = staff_login(client)
    queue = client.get(f"{API}/admin/verification", headers=admin).json()["items"]
    case = next(p for p in queue if p["name"] == "Kashif Mehmood")
    assert client.post(f"{API}/admin/professionals/{case['id']}/start-review", headers=admin).status_code == 200
    detail = client.get(f"{API}/admin/professionals/{case['id']}", headers=admin).json()
    assert len(detail["documents"]) == 3 and detail["documents"][0]["url"]
    r = client.post(f"{API}/admin/professionals/{case['id']}/decision", headers=admin, json={"decision": "APPROVE"})
    assert r.json()["verification_status"] == "APPROVED"
    assert client.patch(f"{API}/pro/me", headers=pro, json={"is_online": True}).json()["is_online"] is True
    audit = client.get(f"{API}/admin/audit?target_type=professional", headers=admin).json()["items"]
    assert any(a["action"] == "verification_approve" for a in audit)


def test_dispute_and_refund(client):
    customer = login(client, "+923007777777")
    elec = _category(client, "electrical")
    job = client.post(f"{API}/jobs", headers=customer, json={
        "category_id": elec["id"], "customer_confirmed_category": True,
        "address": {"address_text": "House 5, Civil Lines", "area": "Civil Lines", "city": "Sahiwal", "latitude": 30.6676, "longitude": 73.1003},
    }).json()
    usman = next(m for m in client.get(f"{API}/jobs/{job['id']}/matches", headers=customer).json()["items"] if m["name"] == "Usman Tariq")
    client.post(f"{API}/jobs/{job['id']}/request-pro", headers=customer, json={"professional_id": usman["id"]})
    pro = login(client, "+923033333333", "professional")
    lead = next(l for l in client.get(f"{API}/pro/leads", headers=pro).json()["items"] if l["job"]["id"] == job["id"])
    client.post(f"{API}/pro/leads/{lead['id']}/accept", headers=pro)
    client.post(f"{API}/pro/jobs/{job['id']}/arrive", headers=pro, json={})
    quote = client.post(f"{API}/pro/jobs/{job['id']}/quotes", headers=pro, json={"items": [{"label": "Rewiring", "amount": 2000}]}).json()
    client.post(f"{API}/quotes/{quote['id']}/accept", headers=customer)
    client.post(f"{API}/pro/jobs/{job['id']}/start", headers=pro)
    client.post(f"{API}/pro/jobs/{job['id']}/request-completion", headers=pro, json={})
    pay = client.post(f"{API}/jobs/{job['id']}/completion/confirm", headers=customer).json()["payment"]
    client.post(f"{API}/payments/{pay['id']}/confirm-cash", headers=pro)

    d = client.post(f"{API}/jobs/{job['id']}/disputes", headers=customer, json={"reason": "Switch still sparks"})
    assert d.status_code == 201, d.text
    assert client.get(f"{API}/jobs/{job['id']}", headers=customer).json()["status"] == "DISPUTED"

    admin = staff_login(client)
    dsp = d.json()
    r = client.post(f"{API}/admin/disputes/{dsp['id']}/decision", headers=admin, json={
        "outcome": "PARTIAL_REFUND", "resolution": "Part of the work was not done", "refund_amount": 1000, "job_status_after": "CLOSED"})
    assert r.status_code == 200, r.text
    refund = client.get(f"{API}/admin/refunds", headers=admin).json()["items"][0]
    client.post(f"{API}/admin/refunds/{refund['id']}/decision", headers=admin, json={"status": "PAID", "reason": "Cash returned"})
    p = client.get(f"{API}/admin/payments/{pay['id']}", headers=admin).json()
    assert p["status"] == "PARTIALLY_REFUNDED" and p["refunded_amount"] == 1000


def test_website_forms_and_settings(client):
    r = client.post(f"{API}/public/pro-leads", json={"name": "Imran", "phone": "03001112233", "city": "Sahiwal", "category": "Plumbing"})
    assert r.status_code == 201
    assert client.post(f"{API}/public/contact", json={"name": "Ayesha", "message": "Hello"}).status_code == 201
    assert client.post(f"{API}/public/contact", json={"name": "A"}).status_code == 422
    admin = staff_login(client)
    leads = client.get(f"{API}/admin/website-leads", headers=admin).json()["items"]
    assert {l["kind"] for l in leads} >= {"PRO", "CONTACT"}

    r = client.patch(f"{API}/admin/settings/support_phone", headers=admin, json={"value": "+92 300 0000000", "reason": "Pilot number"})
    assert r.status_code == 200
    assert client.get(f"{API}/public/config").json()["support_phone"] == "+92 300 0000000"
    assert client.patch(f"{API}/admin/settings/ai_enabled", headers=admin, json={"value": True, "reason": "try"}).status_code == 200
    assert len(client.get(f"{API}/faqs").json()["items"]) >= 5
    assert client.get(f"{API}/pages/privacy").json()["title"] == "Privacy Policy"


def test_websocket_receives_events(client):
    customer = login(client, "+923008888888")
    token = customer["Authorization"].split(" ")[1]
    with client.websocket_connect(f"{API}/ws?token={token}") as ws:
        hello = ws.receive_json()
        assert hello["type"] == "connected"
        ws.send_text("ping")
        assert ws.receive_text() == "pong"
        client.post(f"{API}/support/tickets", headers=customer, json={"topic": "App", "subject": "Help", "body": "Need help"})
        admin = staff_login(client)
        t = client.get(f"{API}/admin/tickets", headers=admin).json()["items"][0]
        client.post(f"{API}/admin/tickets/{t['id']}/reply", headers=admin, json={"body": "We are on it"})
        event = ws.receive_json()
        assert event["type"] in ("notification.new", "ticket.updated")


def test_catalogue_rollback(client):
    admin = staff_login(client)
    cat = _category(client, "painting")
    assert client.post(f"{API}/admin/catalogue/publish", headers=admin, json={"reason": "First version"}).status_code == 200
    client.patch(f"{API}/admin/categories/{cat['id']}", headers=admin, json={"visit_fee": 999, "reason": "Wrong fee"})
    assert _category(client, "painting")["visit_fee"] == 999
    r = client.post(f"{API}/admin/catalogue/rollback", headers=admin, json={"reason": "Undo"})
    assert r.status_code == 200 and r.json()["changes"] == 1
    assert _category(client, "painting")["visit_fee"] == cat["visit_fee"]


def test_admin_catalogue_extras(client):
    admin = staff_login(client)
    cat = _category(client, "plumbing")
    base = f"{API}/admin/categories/{cat['id']}"
    assert client.put(f"{base}/pricing", headers=admin, json={"min_price": 800, "max_price": 300}).status_code == 400
    assert client.put(f"{base}/pricing", headers=admin, json={"min_price": 300, "max_price": 3000, "unit": "per job"}).status_code == 200
    assert client.post(f"{base}/questions", headers=admin, json={"question": "Where is the leak?", "type": "Choice"}).status_code == 201
    assert client.get(f"{base}/questions", headers=admin).json()["items"][0]["usedIn"] == "Plumbing"
    rules = client.get(f"{base}/safety-rules", headers=admin).json()["items"]
    rules[0]["on"] = False
    assert client.put(f"{base}/safety-rules", headers=admin, json={"rules": rules, "reason": "test"}).json()["items"][0]["on"] is False
    assert len(client.get(f"{API}/admin/skills", headers=admin).json()["items"]) > 16
    new = client.post(f"{API}/admin/categories", headers=admin, json={"name": "Glass work"})
    assert new.status_code == 201 and new.json()["is_active"] is False
    assert client.post(f"{API}/admin/trust/recalculate", headers=admin, json={"reason": "test"}).json()["updated"] >= 5
    assert client.post(f"{API}/admin/professionals/invite", headers=admin, json={"phone": "03211234567"}).status_code == 201
    audit_id = client.get(f"{API}/admin/audit", headers=admin).json()["items"][0]["id"]
    assert client.get(f"{API}/admin/audit/{audit_id}", headers=admin).status_code == 200
    assert client.get(f"{API}/admin/jobs?from=2020-01-01T00:00:00", headers=admin).status_code == 200


def test_reschedule(client):
    customer = login(client, "+923001234567")
    cat = _category(client, "painting")
    address = client.get(f"{API}/addresses", headers=customer).json()["items"][0]
    job = client.post(f"{API}/jobs", headers=customer, json={
        "category_id": cat["id"], "address_id": address["id"], "customer_confirmed_category": True}).json()
    r = client.post(f"{API}/jobs/{job['id']}/reschedule", headers=customer, json={"preferred_from": "2030-01-05T10:00:00Z"})
    assert r.status_code == 200, r.text
    assert client.post(f"{API}/jobs/{job['id']}/reschedule", headers=customer, json={"preferred_from": "2020-01-05T10:00:00Z"}).status_code == 400


def test_saved_pros_and_payout_cancel(client):
    customer = login(client, "+923121111111")
    stats = client.get(f"{API}/public/stats").json()
    assert stats["verified_pros"] >= 1

    bilal = login(client, "+923011111111", "professional")
    bilal_id = client.get(f"{API}/pro/me", headers=bilal).json()["id"]

    # saving twice keeps one copy, the list shows the pro card
    client.post(f"{API}/me/saved-pros/{bilal_id}", headers=customer)
    client.post(f"{API}/me/saved-pros/{bilal_id}", headers=customer)
    items = client.get(f"{API}/me/saved-pros", headers=customer).json()["items"]
    assert [p["id"] for p in items] == [bilal_id]
    client.delete(f"{API}/me/saved-pros/{bilal_id}", headers=customer)
    assert client.get(f"{API}/me/saved-pros", headers=customer).json()["items"] == []
    assert client.post(f"{API}/me/saved-pros/not-an-id", headers=customer).status_code == 404

    # a payout that staff have not picked up can be taken back
    from app.db.models import PayoutRequest, ProfessionalProfile
    from app.db.session import SessionLocal
    db = SessionLocal()
    pro = db.get(ProfessionalProfile, __import__("uuid").UUID(bilal_id))
    payout = PayoutRequest(code="PO-TEST1", professional_id=pro.id, amount=1500, method={"method": "Bank"})
    db.add(payout)
    db.commit()
    payout_id = str(payout.id)
    db.close()

    r = client.post(f"{API}/pro/payouts/{payout_id}/cancel", headers=bilal)
    assert r.json()["status"] == "CANCELLED"
    r = client.post(f"{API}/pro/payouts/{payout_id}/cancel", headers=bilal)
    assert r.status_code == 409


def test_password_sign_in(client):
    # numbers without a password can only use OTP
    r = client.post(f"{API}/auth/password/login", json={"phone": "03219990000", "password": "1122Qwert"})
    assert r.status_code == 400 and r.json()["error"]["code"] == "WRONG_PASSWORD"

    user = login(client, "+923219990000")
    assert client.get(f"{API}/me", headers=user).json()["has_password"] is False
    assert client.post(f"{API}/auth/password", headers=user, json={"password": "short"}).status_code == 422
    assert client.post(f"{API}/auth/password", headers=user, json={"password": "1122Qwert"}).json()["ok"]

    r = client.post(f"{API}/auth/password/login", json={"phone": "0321 9990000", "password": "1122Qwert"})
    assert r.status_code == 200 and r.json()["access_token"]
    r = client.post(f"{API}/auth/password/login", json={"phone": "03219990000", "password": "wrong-one"})
    assert r.json()["error"]["code"] == "WRONG_PASSWORD"

    # changing it needs the old one
    token = {"Authorization": f"Bearer {client.post(f'{API}/auth/password/login', json={'phone': '03219990000', 'password': '1122Qwert'}).json()['access_token']}"}
    assert client.post(f"{API}/auth/password", headers=token, json={"password": "NewPass123"}).status_code == 400
    assert client.post(f"{API}/auth/password", headers=token, json={"password": "NewPass123", "current_password": "1122Qwert"}).json()["ok"]

    # only staff get into the admin portal with a password
    r = client.post(f"{API}/auth/staff/password-login", json={"phone": "03219990000", "password": "NewPass123"})
    assert r.status_code == 403
