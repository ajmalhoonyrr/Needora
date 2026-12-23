"""Support: tickets from the app and website messages reach the staff, answers reach the user."""

from tests.conftest import login, staff_login

API = "/api/v1"


def test_ticket_is_answered_and_closed(client):
    pro, staff = login(client, "+923011111111", "professional"), staff_login(client)
    ticket = client.post(f"{API}/support/tickets", headers=pro, json={"topic": "Safety", "subject": "Unsafe wiring", "body": "Open wires"}).json()
    row = next(t for t in client.get(f"{API}/admin/tickets", headers=staff).json()["items"] if t["id"] == ticket["id"])
    assert (row["status"], row["priority"]) == ("OPEN", "HIGH")

    url = f"{API}/admin/tickets/{ticket['id']}/reply"
    assert client.post(url, headers=staff, json={"body": "Please leave the site"}).status_code == 200
    seen = client.get(f"{API}/support/tickets/{ticket['id']}", headers=pro).json()
    assert seen["status"] == "ANSWERED" and seen["messages"][-1]["body"] == "Please leave the site"
    note = client.get(f"{API}/notifications", headers=pro).json()["items"][0]
    assert note["kind"] == "support" and note["data"]["ticket_id"] == ticket["id"]

    client.post(url, headers=staff, json={"body": "Closing this", "status": "CLOSED"})
    assert client.post(f"{API}/support/tickets/{ticket['id']}/messages", headers=pro, json={"body": "one more"}).status_code == 409
    assert client.get(f"{API}/admin/tickets", headers=pro).status_code == 403


def test_website_message_can_be_followed_up(client):
    staff = staff_login(client)
    sent = client.post(f"{API}/public/enquiries", json={"name": "Usman", "email": "usman@example.com", "topic": "General question", "message": "Do you cover my area?"})
    assert sent.status_code in (200, 201), sent.text
    lead = next(l for l in client.get(f"{API}/admin/website-leads", headers=staff).json()["items"] if l["name"] == "Usman")
    assert client.patch(f"{API}/admin/website-leads/{lead['id']}", headers=staff, json={"status": "CONTACTED"}).json()["status"] == "CONTACTED"
