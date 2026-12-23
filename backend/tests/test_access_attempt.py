from tests.conftest import login
from tests.test_flow import API, _category


def test_no_answer_is_saved_and_customer_is_told(client):
    customer = login(client, "0300 1234567")
    pro = login(client, "+923011111111", "professional")
    address = client.get(f"{API}/addresses", headers=customer).json()["items"][0]
    job = client.post(f"{API}/jobs", headers=customer, json={
        "category_id": _category(client, "plumbing")["id"], "title": "Tap leaks", "description": "Tap leaks",
        "address_id": address["id"], "customer_confirmed_category": True,
    }).json()
    bilal = next(m for m in client.get(f"{API}/jobs/{job['id']}/matches", headers=customer).json()["items"] if m["name"] == "Bilal Ahmed")
    client.post(f"{API}/jobs/{job['id']}/request-pro", headers=customer, json={"professional_id": bilal["id"]})
    url = f"{API}/pro/jobs/{job['id']}/access-attempt"
    assert client.post(url, headers=pro, json={}).status_code in (403, 404)  # not his job yet

    lead = client.get(f"{API}/pro/leads", headers=pro).json()["items"][0]
    client.post(f"{API}/pro/leads/{lead['id']}/accept", headers=pro)
    r = client.post(url, headers=pro, json={"reason": "Gate locked"})
    assert r.status_code == 200, r.text
    assert [e["note"] for e in r.json()["events"] if e["event_type"] == "access_attempt"] == ["Gate locked"]
    titles = [n["title"] for n in client.get(f"{API}/notifications", headers=customer).json()["items"]]
    assert "Your professional is at the door" in titles
    assert client.post(url, headers=customer, json={}).status_code == 403
