"""AI intake: safety first, sensible categories, quota, review queue and knowledge base."""

import pytest

from app.ai import classifier, gemini
from app.ai.safety import check_text
from app.db.session import SessionLocal
from app.db.models import PlatformSetting
from tests.conftest import login, staff_login

API = "/api/v1"


def _limits(daily=100, per_minute=None, monkeypatch=None):
    with SessionLocal() as db:
        db.merge(PlatformSetting(key="ai_daily_user_limit", value_json=daily))
        db.commit()


@pytest.fixture(autouse=True)
def relaxed(monkeypatch):
    monkeypatch.setattr("app.services.intake.PER_MINUTE", 100)
    _limits()


def _ask(client, headers, text, **extra):
    return client.post(f"{API}/ai/intake", headers=headers, json={"description": text, **extra})


@pytest.mark.parametrize("text", ["heater nahi jal raha", "generator spark plug change", "saag gosht ki fridge", "the AC is not cooling"])
def test_normal_requests_are_not_emergencies(text):
    assert check_text(text)["emergency"] is False


@pytest.mark.parametrize("text", ["smell of gas in the kitchen", "socket se aag nikal rahi hai", "mujhe current laga hai switch se",
                                  "there is smoke from the board", "کچن میں گیس لیک ہے", "switch board sparking"])
def test_danger_words_are_found(text):
    assert check_text(text)["emergency"] is True


def test_model_meets_the_release_gates():
    m = classifier.metrics()
    assert classifier.is_ready()
    assert m["test_macro_f1"] >= 0.80
    assert min(c["recall"] for c in m["per_class"].values()) >= 0.70
    assert "synthetic" in m["data"]


@pytest.mark.parametrize("text,slug", [("bathroom ka nalka leak kar raha hai", "plumbing"), ("AC is not cooling my room", "ac"),
                                       ("kitchen mein cockroach hain", "pest"), ("گیزر پانی گرم نہیں کر رہا", "geyser")])
def test_intake_suggests_a_category(client, text, slug):
    r = _ask(client, login(client, "0300 5550001"), text)
    assert r.status_code == 200, r.text
    data = r.json()
    assert data["suggested_slug"] == slug and data["decision"] == "SUGGEST"
    assert 2 <= len(data["questions"]) <= 3 and data["requires_customer_confirmation"]
    assert "guesses" not in data and "price" not in r.text.lower()


def test_unclear_text_is_not_forced(client):
    data = _ask(client, login(client, "0300 5550001"), "please help me quickly").json()
    assert data["suggested_category_id"] is None and data["decision"] in ("MANUAL", "CHOOSE")


def test_emergency_works_even_when_ai_is_off_or_over_limit(client):
    user = login(client, "0300 5550002")
    _limits(daily=0)
    r = _ask(client, user, "AC is not cooling")
    assert r.status_code == 429 and r.json()["error"]["code"] == "AI_QUOTA_EXCEEDED"
    r = _ask(client, user, "gas leak in the kitchen")
    assert r.status_code == 200 and r.json()["status"] == "EMERGENCY" and "1122" in r.json()["message"]


def test_missing_model_falls_back_to_manual(client, monkeypatch):
    monkeypatch.setattr(classifier, "_model", lambda: None)
    r = _ask(client, login(client, "0300 5550001"), "AC is not cooling")
    assert r.status_code == 503 and r.json()["error"]["code"] == "AI_NOT_READY"


def test_correction_goes_to_review_and_staff_resolves(client):
    user = login(client, "0300 5550003")
    result = _ask(client, user, "the kitchen tap is leaking, call me on 0300 1234567").json()
    cats = {c["slug"]: c["id"] for c in client.get(f"{API}/categories").json()["items"]}
    other = login(client, "0300 5550001")
    body = {"assessment_id": result["assessment_id"], "category_id": cats["pumps"]}
    assert client.post(f"{API}/ai/feedback", headers=other, json=body).status_code == 404  # not their result
    assert client.post(f"{API}/ai/feedback", headers=user, json=body).status_code == 200

    assert client.get(f"{API}/admin/ai/requests", headers=user).status_code == 403
    admin = staff_login(client)
    queue = client.get(f"{API}/admin/ai/requests?review=PENDING", headers=admin).json()["items"]
    row = next(r for r in queue if r["id"] == result["assessment_id"])
    assert "0300 1234567" not in row["text"] and row["customer_category"] == "Water pumps"
    done = client.post(f"{API}/admin/ai/requests/{row['id']}/review", headers=admin,
                       json={"decision": "CORRECTED", "category_id": cats["plumbing"], "note": "Tap work"}).json()
    assert done["review_status"] == "RESOLVED" and done["corrected_category"] == "Plumbing"
    assert client.get(f"{API}/admin/ai/models", headers=admin).json()["classifier"]["ready"] is True


def test_thresholds_are_checked(client):
    admin = staff_login(client)
    bad = client.patch(f"{API}/admin/settings/ai_suggest_confidence", headers=admin, json={"value": 0.3, "reason": "testing"})
    assert bad.status_code == 400
    assert client.patch(f"{API}/admin/settings/ai_suggest_confidence", headers=admin, json={"value": 0.75, "reason": "testing"}).status_code == 200


def test_knowledge_search_uses_published_items_only(client):
    admin = staff_login(client)
    item = {"title": "Tap washer visits", "body": "Ask if the tap drips from the spout or from the handle before the visit.", "tags": "tap"}
    k = client.post(f"{API}/admin/ai/knowledge", headers=admin, json=item).json()

    def found():
        return client.post(f"{API}/admin/ai/test", headers=admin, json={"text": "tap drips from the handle"}).json()["knowledge"]

    assert found() == []
    r = client.put(f"{API}/admin/ai/knowledge/{k['id']}", headers=admin, json={**item, "status": "PUBLISHED"})
    assert r.json()["approved_at"] and found()[0]["title"] == "Tap washer visits"


@pytest.mark.parametrize("reply", ["not json", '{"questions": []}', '{"questions": [{"text": "a", "options": ["one"]}], "customer_summary": "x"}'])
def test_bad_gemini_answers_are_ignored(monkeypatch, reply):
    import httpx

    monkeypatch.setattr(gemini.settings, "gemini_api_key", "test")
    body = {"candidates": [{"content": {"parts": [{"text": reply}]}}]}
    monkeypatch.setattr(httpx, "post", lambda *a, **k: httpx.Response(200, json=body, request=httpx.Request("POST", "http://x")))
    assert gemini.ask("tap leaks", "Plumbing", []) is None


def test_gemini_answer_is_used_and_numbers_are_hidden(client, monkeypatch):
    import httpx

    sent = {}
    good = '{"questions": [{"text": "Hot or cold side?", "options": ["Hot", "Cold"]}], "customer_summary": "Tap leaks."}'

    def fake(url, **kw):
        sent.update(kw["json"])
        return httpx.Response(200, json={"candidates": [{"content": {"parts": [{"text": good}]}}]}, request=httpx.Request("POST", url))

    monkeypatch.setattr(gemini.settings, "gemini_api_key", "test")
    monkeypatch.setattr(httpx, "post", fake)
    data = _ask(client, login(client, "0300 5550001"), "bathroom ka nalka leak kar raha hai, 0300 7654321").json()
    assert data["llm_used"] and data["questions"][0]["text"] == "Hot or cold side?"
    assert "7654321" not in str(sent)
