from typing import Any

from fastapi import HTTPException, status
from fastapi.testclient import TestClient

from app.auth import AuthenticatedUser, get_current_user
from app.main import app
from app.services.gemini_service import get_gemini_service
from app.supabase_client import get_supabase_client


class FakeSupabaseForChat:
    def __init__(self, *, has_farm: bool = True) -> None:
        self.has_farm = has_farm
        self.saved_messages: list[dict[str, Any]] = []
        self.history_rows: list[dict[str, Any]] = []

    async def request(
        self,
        method: str,
        table: str,
        *,
        access_token: str,
        params: dict[str, str] | None = None,
        json_body: dict[str, Any] | None = None,
        prefer: str | None = None,
    ) -> list[dict[str, Any]]:
        if method == "GET" and table == "farms":
            if not self.has_farm:
                return []
            return [
                {
                    "id": "farm-1",
                    "name": "Green Valley Farm",
                    "location": "Nashik",
                    "total_area": 4.5,
                    "area_unit": "acres",
                }
            ]
        if method == "GET" and table == "plots":
            return [
                {
                    "id": "plot-1",
                    "name": "North Field",
                    "crop": "Tomato",
                    "area": 2.0,
                    "area_unit": "acres",
                    "growth_stage": "Flowering",
                    "sowing_date": "2025-10-12",
                }
            ]
        if method == "GET" and table == "chat_messages":
            return self.history_rows
        if method == "POST" and table == "chat_messages" and json_body:
            self.saved_messages.append(json_body)
            return [json_body]
        return []


class FakeGeminiService:
    def __init__(
        self,
        *,
        reply: str = "Water lightly in the morning.",
        error: HTTPException | None = None,
    ) -> None:
        self.reply = reply
        self.error = error
        self.last_call: dict[str, Any] | None = None

    async def generate_reply(
        self,
        *,
        user_message: str,
        farm_context: str,
        history: list[dict[str, Any]],
    ) -> str:
        self.last_call = {
            "user_message": user_message,
            "farm_context": farm_context,
            "history": history,
        }
        if self.error is not None:
            raise self.error
        return self.reply


def _fake_user() -> AuthenticatedUser:
    return AuthenticatedUser(
        user_id="user-1",
        email="farmer@cropilot.in",
        role="authenticated",
        access_token="jwt-123",
        claims={"sub": "user-1"},
    )


def test_farmbrain_chat_success() -> None:
    db = FakeSupabaseForChat(has_farm=True)
    db.history_rows = [{"role": "user", "content": "Hi"}]
    gemini = FakeGeminiService(reply="Check soil moisture before watering Tomato.")

    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: db
    app.dependency_overrides[get_gemini_service] = lambda: gemini
    client = TestClient(app)

    try:
        res = client.post(
            "/api/v1/farmbrain/chat",
            json={"message": "Should I irrigate today?", "conversation_id": "conv-1"},
        )
        assert res.status_code == 200
        body = res.json()
        assert body["reply"] == "Check soil moisture before watering Tomato."
        assert body["conversation_id"] == "conv-1"
        assert body["source"] == "gemini"
        assert "Tomato" in gemini.last_call["farm_context"]
        assert len(db.saved_messages) == 2
        assert db.saved_messages[0]["role"] == "user"
        assert db.saved_messages[1]["role"] == "assistant"
        assert db.saved_messages[1]["source_label"] == "gemini"
    finally:
        app.dependency_overrides.clear()


def test_farmbrain_chat_empty_farm() -> None:
    db = FakeSupabaseForChat(has_farm=False)
    gemini = FakeGeminiService(reply="You have no farm registered yet. Here is general advice.")

    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: db
    app.dependency_overrides[get_gemini_service] = lambda: gemini
    client = TestClient(app)

    try:
        res = client.post("/api/v1/farmbrain/chat", json={"message": "Hello"})
        assert res.status_code == 200
        assert "no registered farm or plots yet" in gemini.last_call["farm_context"]
    finally:
        app.dependency_overrides.clear()


def test_farmbrain_chat_timeout() -> None:
    db = FakeSupabaseForChat()
    gemini = FakeGeminiService(
        error=HTTPException(
            status_code=status.HTTP_504_GATEWAY_TIMEOUT,
            detail={
                "code": "gemini_timeout",
                "message": "AI took too long to respond. Please retry.",
            },
        )
    )

    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: db
    app.dependency_overrides[get_gemini_service] = lambda: gemini
    client = TestClient(app)

    try:
        res = client.post("/api/v1/farmbrain/chat", json={"message": "Hello"})
        assert res.status_code == 504
        assert res.json()["error"]["code"] == "gemini_timeout"
        assert len(db.saved_messages) == 0
    finally:
        app.dependency_overrides.clear()


def test_farmbrain_chat_rate_limit() -> None:
    db = FakeSupabaseForChat()
    gemini = FakeGeminiService(
        error=HTTPException(
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            detail={"code": "gemini_rate_limit", "message": "AI is busy, try again"},
        )
    )

    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: db
    app.dependency_overrides[get_gemini_service] = lambda: gemini
    client = TestClient(app)

    try:
        res = client.post("/api/v1/farmbrain/chat", json={"message": "Hello"})
        assert res.status_code == 429
        assert res.json()["error"]["code"] == "gemini_rate_limit"
        assert res.json()["error"]["message"] == "AI is busy, try again"
    finally:
        app.dependency_overrides.clear()
