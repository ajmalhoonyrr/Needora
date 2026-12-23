from datetime import date

from tests.conftest import login, staff_login
from tests.test_flow import API


def test_identity_details_reach_the_admin(client):
    pro = login(client, "+923029990001", "professional")
    url = f"{API}/pro/me"
    assert client.patch(url, headers=pro, json={"cnic_number": "123"}).status_code == 422
    young = date.today().replace(year=date.today().year - 17, day=1).isoformat()
    assert client.patch(url, headers=pro, json={"date_of_birth": young}).json()["error"]["code"] == "TOO_YOUNG"
    r = client.patch(url, headers=pro, json={"cnic_number": "35201-1234567-1", "date_of_birth": "1994-03-14",
                                            "asked_visit_fee": 600, "hourly_rate": 900})
    assert r.status_code == 200, r.text
    assert "cnic_number" not in r.json()

    admin = staff_login(client)
    seen = client.get(f"{API}/admin/professionals/{r.json()['id']}", headers=admin).json()
    assert (seen["cnic_number"], seen["date_of_birth"], seen["asked_visit_fee"], seen["hourly_rate"]) == ("35201-1234567-1", "1994-03-14", 600, 900)
    # customers never see them
    assert "cnic_number" not in client.get(f"{API}/professionals/{r.json()['id']}/public").text


def test_verified_identity_cannot_be_changed_in_the_app(client):
    pro = login(client, "+923022222222", "professional")
    assert client.patch(f"{API}/pro/me", headers=pro, json={"cnic_number": "35201-1234567-2"}).status_code == 200
    r = client.patch(f"{API}/pro/me", headers=pro, json={"cnic_number": "35201-1234567-3"})
    assert r.status_code == 409
