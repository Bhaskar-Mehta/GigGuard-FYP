"""Tests for Feature 0: register, login and /auth/me.

Each test gets a fresh, empty SQLite database in memory. We swap the app's
get_db dependency for one that uses this test database (a dependency override),
so the tests run without PostgreSQL.
"""
import pytest
from fastapi.testclient import TestClient
from jose import jwt
from sqlalchemy import create_engine, select
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.core.config import settings
from app.core.database import Base, get_db
from app.core.security import create_access_token, verify_password
from app.main import app
from app.models.user import User

# StaticPool keeps one shared connection, so every session sees the same
# in-memory database.
test_engine = create_engine(
    "sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool
)
TestingSessionLocal = sessionmaker(bind=test_engine, autoflush=False, autocommit=False)

NEW_USER = {
    "full_name": "Asha Rai",
    "email": "asha@example.com",
    "password": "StrongPass123",
}


def override_get_db():
    db = TestingSessionLocal()
    try:
        yield db
    finally:
        db.close()


@pytest.fixture
def client():
    """A test client backed by a brand-new empty database."""
    Base.metadata.create_all(bind=test_engine)
    app.dependency_overrides[get_db] = override_get_db
    yield TestClient(app)
    app.dependency_overrides.clear()
    Base.metadata.drop_all(bind=test_engine)


def register(client, **changes):
    """Helper: register NEW_USER, with any fields changed."""
    return client.post("/auth/register", json={**NEW_USER, **changes})


def login_token(client):
    """Helper: register NEW_USER, log in and return the token."""
    register(client)
    response = client.post(
        "/auth/login", json={"email": NEW_USER["email"], "password": NEW_USER["password"]}
    )
    return response.json()["access_token"]


def assert_no_password(response):
    """No response may contain the password or its hash."""
    body = response.text.lower()
    assert "password" not in body
    assert NEW_USER["password"].lower() not in body
    assert "$2b$" not in body  # the start of a bcrypt hash


# ---------- Register ----------

def test_register_success(client):
    response = register(client)
    assert response.status_code == 201
    data = response.json()
    assert data["email"] == NEW_USER["email"]
    assert data["full_name"] == NEW_USER["full_name"]
    assert float(data["tax_rate"]) == 10.0  # default when not given
    assert "id" in data and "created_at" in data
    assert_no_password(response)


def test_register_custom_tax_rate(client):
    response = register(client, tax_rate=15.5)
    assert response.status_code == 201
    assert float(response.json()["tax_rate"]) == 15.5


def test_register_duplicate_email_returns_400(client):
    assert register(client).status_code == 201
    response = register(client)
    assert response.status_code == 400
    assert response.json()["detail"] == "Email already registered"


def test_register_duplicate_email_different_case_returns_400(client):
    assert register(client).status_code == 201
    response = register(client, email="ASHA@Example.com")
    assert response.status_code == 400


def test_register_invalid_email_returns_422(client):
    response = register(client, email="not-an-email")
    assert response.status_code == 422


def test_register_missing_password_returns_422(client):
    data = {"full_name": "Asha Rai", "email": "asha@example.com"}
    response = client.post("/auth/register", json=data)
    assert response.status_code == 422


def test_register_short_password_returns_422(client):
    response = register(client, password="short")
    assert response.status_code == 422


def test_register_password_over_72_bytes_returns_422(client):
    # 40 characters but 80 bytes: bcrypt can't hash it, so it must be a 422, not a crash.
    response = register(client, password="é" * 40)
    assert response.status_code == 422


def test_password_is_stored_hashed(client):
    register(client)
    with TestingSessionLocal() as db:
        user = db.scalar(select(User).where(User.email == NEW_USER["email"]))
    assert user.password_hash != NEW_USER["password"]
    assert user.password_hash.startswith("$2b$")  # bcrypt format
    assert verify_password(NEW_USER["password"], user.password_hash)


# ---------- Login ----------

def test_login_success_returns_token(client):
    register(client)
    response = client.post(
        "/auth/login", json={"email": NEW_USER["email"], "password": NEW_USER["password"]}
    )
    assert response.status_code == 200
    data = response.json()
    assert data["token_type"] == "bearer"
    # The token really belongs to this user.
    payload = jwt.decode(data["access_token"], settings.jwt_secret, algorithms=["HS256"])
    assert payload["sub"] == "1"
    assert "exp" in payload
    assert_no_password(response)


def test_login_wrong_password_returns_401(client):
    register(client)
    response = client.post(
        "/auth/login", json={"email": NEW_USER["email"], "password": "WrongPass999"}
    )
    assert response.status_code == 401
    assert response.json()["detail"] == "Incorrect email or password"


def test_login_unknown_email_returns_401(client):
    response = client.post(
        "/auth/login", json={"email": "nobody@example.com", "password": "Whatever123"}
    )
    assert response.status_code == 401
    assert response.json()["detail"] == "Incorrect email or password"


def test_login_password_over_72_bytes_returns_422(client):
    register(client)
    response = client.post(
        "/auth/login", json={"email": NEW_USER["email"], "password": "é" * 40}
    )
    assert response.status_code == 422


# ---------- /auth/me ----------

def test_me_with_valid_token(client):
    token = login_token(client)
    response = client.get("/auth/me", headers={"Authorization": f"Bearer {token}"})
    assert response.status_code == 200
    assert response.json()["email"] == NEW_USER["email"]
    assert_no_password(response)


def test_me_without_token_returns_401(client):
    response = client.get("/auth/me")
    assert response.status_code == 401


def test_me_with_fake_token_returns_401(client):
    register(client)
    response = client.get("/auth/me", headers={"Authorization": "Bearer not.a.real.token"})
    assert response.status_code == 401


def test_me_with_token_signed_by_wrong_secret_returns_401(client):
    register(client)
    forged = jwt.encode({"sub": "1"}, "someone-elses-secret", algorithm="HS256")
    response = client.get("/auth/me", headers={"Authorization": f"Bearer {forged}"})
    assert response.status_code == 401


def test_me_with_expired_token_returns_401(client):
    register(client)
    expired = create_access_token(user_id=1, expires_minutes=-1)  # expired a minute ago
    response = client.get("/auth/me", headers={"Authorization": f"Bearer {expired}"})
    assert response.status_code == 401


def test_me_for_deleted_user_returns_401(client):
    token = login_token(client)
    with TestingSessionLocal() as db:
        db.delete(db.get(User, 1))
        db.commit()
    response = client.get("/auth/me", headers={"Authorization": f"Bearer {token}"})
    assert response.status_code == 401


# ---------- Health ----------

def test_health_still_ok(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "ok"
