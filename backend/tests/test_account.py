"""Devices, number change, pausing the account and the waitlist."""

from sqlalchemy import select

from app.db.models import ProfessionalProfile, Profile
from app.db.session import SessionLocal
from tests.conftest import login

API = "/api/v1"


def test_sign_out_another_device(client):
    phone_a, phone_b = login(client, "0300 5550020"), login(client, "0300 5550020")
    items = client.get(f"{API}/me/sessions", headers=phone_a).json()["items"]
    assert len(items) == 2
    other = next(s for s in items if not s["current"])
    stranger = login(client, "0300 5550021")
    assert client.delete(f"{API}/me/sessions/{other['id']}", headers=stranger).status_code == 404
    assert client.delete(f"{API}/me/sessions/{other['id']}", headers=phone_a).status_code == 200
    assert client.get(f"{API}/me", headers=phone_b).json()["error"]["code"] == "SIGNED_OUT"
    assert client.get(f"{API}/me", headers=phone_a).status_code == 200


def test_logout_and_refresh(client):
    user = login(client, "0300 5550022")
    fresh = client.post(f"{API}/auth/refresh", headers=user).json()["access_token"]
    assert len(client.get(f"{API}/me/sessions", headers=user).json()["items"]) == 1  # refresh keeps the same device
    client.post(f"{API}/auth/logout", headers=user)
    assert client.get(f"{API}/me", headers={"Authorization": f"Bearer {fresh}"}).status_code == 401


def test_change_number(client):
    user = login(client, "0300 5550023")
    login(client, "0300 5550024")
    for number, code in (("0300 5550024", 409), ("0300 5550025", 200)):
        assert client.post(f"{API}/me/phone/request", headers=user, json={"phone": number}).status_code == 200
        assert client.post(f"{API}/me/phone/verify", headers=user, json={"phone": number, "code": "1234"}).status_code == code
    assert client.get(f"{API}/me", headers=user).json()["phone"] == "+923005550025"
    assert client.post(f"{API}/me/phone/verify", headers=user, json={"phone": "0300 5550026", "code": "1234"}).status_code == 400


def test_pause_and_come_back(client):
    user = login(client, "0300 5550027")
    assert client.post(f"{API}/me/deactivate", headers=user).status_code == 200
    assert client.get(f"{API}/me", headers=user).status_code in (401, 403)
    assert client.get(f"{API}/me", headers=login(client, "0300 5550027")).status_code == 200


def test_waitlist(client):
    user = login(client, "0300 5550028")
    for _ in range(2):
        assert client.post(f"{API}/me/waitlist", headers=user, json={"category_slug": "pest"}).status_code == 200
    assert client.get(f"{API}/me/waitlist", headers=user).json()["items"] == ["pest"]


def test_bank_details_need_a_real_code(client):
    pro = login(client, "0300 5550030", "professional")
    bank = {"payout_method": {"method": "Bank account", "title": "Test", "account": "PK00TEST0000000000000000"}}
    # the first details come with the application, later changes need the code
    r = client.patch(f"{API}/pro/me", headers=pro, json={**bank, "equipment": ["Drill"]})
    assert r.status_code == 200 and r.json()["equipment"] == ["Drill"]
    with SessionLocal() as db:
        user = db.scalar(select(Profile).where(Profile.phone == "+923005550030"))
        db.scalar(select(ProfessionalProfile).where(ProfessionalProfile.user_id == user.id)).verification_status = "APPROVED"
        db.commit()
    bank["payout_method"]["title"] = "Someone else"
    assert client.patch(f"{API}/pro/me", headers=pro, json=bank).json()["error"]["code"] == "CODE_REQUIRED"
    assert client.post(f"{API}/me/code", headers=pro).status_code == 200
    assert client.patch(f"{API}/pro/me", headers=pro, json={**bank, "code": "9999"}).json()["error"]["code"] == "OTP_WRONG"
    assert client.patch(f"{API}/pro/me", headers=pro, json={**bank, "code": "1234"}).status_code == 200
    assert client.patch(f"{API}/pro/me", headers=pro, json={"bio": "Plumber"}).status_code == 200
