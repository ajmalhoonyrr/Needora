import os
import tempfile

_db = os.path.join(tempfile.mkdtemp(), "test.db")
os.environ["DATABASE_URL"] = f"sqlite:///{_db}"
os.environ["APP_ENV"] = "development"
os.environ["AUTH_MODE"] = "dev"
os.environ["STORAGE_MODE"] = "local"
os.environ["OTP_COOLDOWN_SECONDS"] = "0"
os.environ["OTP_PER_HOUR"] = "100"
os.environ["PAYMENT_PROVIDER"] = "test"
os.environ["GEMINI_API_KEY"] = ""

import pytest  # noqa: E402
from fastapi.testclient import TestClient  # noqa: E402

from app.db.base import Base  # noqa: E402
from app.db.session import engine  # noqa: E402
from app.main import app  # noqa: E402
from scripts.seed import seed  # noqa: E402

Base.metadata.create_all(engine)
seed(demo=True)


@pytest.fixture(scope="session")
def client():
    with TestClient(app) as c:
        yield c


def login(client, phone: str, role: str = "customer") -> dict:
    r = client.post("/api/v1/auth/otp/request", json={"phone": phone})
    assert r.status_code == 200, r.text
    r = client.post("/api/v1/auth/otp/verify", json={"phone": phone, "code": "1234", "role": role})
    assert r.status_code == 200, r.text
    return {"Authorization": f"Bearer {r.json()['access_token']}"}


def staff_login(client, phone: str = "+923000000001") -> dict:
    client.post("/api/v1/auth/otp/request", json={"phone": phone})
    r = client.post("/api/v1/auth/staff/login", json={"phone": phone, "code": "1234"})
    assert r.status_code == 200, r.text
    return {"Authorization": f"Bearer {r.json()['access_token']}"}
