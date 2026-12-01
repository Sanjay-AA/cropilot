import time
from types import SimpleNamespace

import jwt
from cryptography.hazmat.primitives.asymmetric import rsa
from fastapi.testclient import TestClient

from app.config import Settings, get_settings
from app.main import app

TEST_HS256_SECRET = "test-super-secret-jwt-key-at-least-32-bytes"


def _make_settings(**overrides: str) -> Settings:
    defaults = {
        "app_name": "CROPILOT API",
        "environment": "test",
        "cors_origins": "*",
        "supabase_url": "https://example.supabase.co",
        "supabase_jwt_secret": TEST_HS256_SECRET,
        "supabase_jwt_audience": "authenticated",
        "gemini_api_key": "test-key",
        "gemini_model": "gemini-3.5-flash-lite",
    }
    defaults.update(overrides)
    return Settings(**defaults)


def test_health_is_public() -> None:
    client = TestClient(app)
    res = client.get("/health")
    assert res.status_code == 200
    body = res.json()
    assert body["status"] == "ok"
    assert "service" in body


def test_me_requires_bearer_token() -> None:
    client = TestClient(app)
    res = client.get("/me")
    assert res.status_code == 401
    body = res.json()
    assert body["error"]["code"] == "unauthorized"
    assert "Missing" in body["error"]["message"]


def test_me_rejects_expired_hs256_token() -> None:
    app.dependency_overrides[get_settings] = lambda: _make_settings()
    try:
        expired_token = jwt.encode(
            {
                "sub": "user-123",
                "aud": "authenticated",
                "exp": int(time.time()) - 60,
            },
            TEST_HS256_SECRET,
            algorithm="HS256",
        )
        client = TestClient(app)
        res = client.get("/me", headers={"Authorization": f"Bearer {expired_token}"})
        assert res.status_code == 401
        assert res.json()["error"]["code"] == "invalid_token"
    finally:
        app.dependency_overrides.clear()


def test_me_accepts_valid_hs256_token() -> None:
    app.dependency_overrides[get_settings] = lambda: _make_settings()
    try:
        token = jwt.encode(
            {
                "sub": "farmer-001",
                "email": "farmer@cropilot.in",
                "role": "authenticated",
                "aud": "authenticated",
                "exp": int(time.time()) + 300,
            },
            TEST_HS256_SECRET,
            algorithm="HS256",
        )
        client = TestClient(app)
        res = client.get("/me", headers={"Authorization": f"Bearer {token}"})
        assert res.status_code == 200
        assert res.json() == {
            "user_id": "farmer-001",
            "email": "farmer@cropilot.in",
            "role": "authenticated",
        }
    finally:
        app.dependency_overrides.clear()


def test_me_accepts_valid_rs256_jwks_token(monkeypatch) -> None:
    private_key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
    public_key = private_key.public_key()

    class FakeJWKClient:
        def get_signing_key_from_jwt(self, _token: str) -> SimpleNamespace:
            return SimpleNamespace(key=public_key)

    monkeypatch.setattr("app.auth._get_jwks_client", lambda _url: FakeJWKClient())
    app.dependency_overrides[get_settings] = lambda: _make_settings(supabase_jwt_secret="")
    try:
        token = jwt.encode(
            {
                "sub": "farmer-jwks-002",
                "email": "jwks@cropilot.in",
                "role": "authenticated",
                "aud": "authenticated",
                "exp": int(time.time()) + 300,
            },
            private_key,
            algorithm="RS256",
        )
        client = TestClient(app)
        res = client.get("/me", headers={"Authorization": f"Bearer {token}"})
        assert res.status_code == 200
        assert res.json()["user_id"] == "farmer-jwks-002"
    finally:
        app.dependency_overrides.clear()


def test_404_returns_structured_error() -> None:
    client = TestClient(app)
    res = client.get("/does-not-exist")
    assert res.status_code == 404
    body = res.json()
    assert body["error"]["code"] == "http_404"
    assert "message" in body["error"]
