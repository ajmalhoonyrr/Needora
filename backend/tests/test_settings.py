"""Platform settings: a typing mistake must not break the prices or the matching."""

import pytest

from tests.conftest import staff_login

API = "/api/v1"


def _save(client, headers, key, value):
    return client.patch(f"{API}/admin/settings/{key}", headers=headers, json={"value": value, "reason": "settings test"})


@pytest.mark.parametrize("key,value", [
    ("platform_fee_percent", 150), ("platform_fee_percent", -5), ("platform_fee_percent", True),
    ("matching_radius_km", 0), ("matching_max_offers", 99), ("quote_valid_hours", 0),
    ("matching_weights", {"distance": 50, "trust": 30, "response": 20, "category": 15}),
    ("matching_weights", {"distance": 100}), ("support_email", "not an email"),
])
def test_wrong_values_are_refused(client, key, value):
    staff = staff_login(client)
    before = {s["key"]: s["value"] for s in client.get(f"{API}/admin/settings", headers=staff).json()["items"]}[key]
    assert _save(client, staff, key, value).status_code == 400
    after = {s["key"]: s["value"] for s in client.get(f"{API}/admin/settings", headers=staff).json()["items"]}[key]
    assert after == before


def test_good_values_are_saved(client):
    staff = staff_login(client)
    assert _save(client, staff, "platform_fee_percent", 12).json()["value"] == 12
    assert _save(client, staff, "platform_fee_percent", 10).status_code == 200
    assert _save(client, staff, "matching_weights", {"distance": 35, "trust": 30, "response": 20, "category": 15}).status_code == 200
