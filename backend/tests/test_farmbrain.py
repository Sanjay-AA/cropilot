from typing import Any

from fastapi import HTTPException, status
from fastapi.testclient import TestClient

from app.auth import AuthenticatedUser, get_current_user
from app.main import app
from app.services.gemini_service import get_gemini_service
from app.services.weather_service import WeatherCache, get_open_meteo_client, get_weather_cache
from app.supabase_client import get_supabase_client


class FakeSupabaseForChat:
    def __init__(
        self,
        *,
        has_farm: bool = True,
        with_coords: bool = False,
        scans: list[dict[str, Any]] | None = None,
        irrigation_logs: list[dict[str, Any]] | None = None,
        irrigation_settings: list[dict[str, Any]] | None = None,
        stored_image: tuple[bytes, str] | None = None,
    ) -> None:
        self.has_farm = has_farm
        self.with_coords = with_coords
        self.scans = scans or []
        self.irrigation_logs = irrigation_logs or []
        self.irrigation_settings = irrigation_settings or []
        self.stored_image = stored_image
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
            farm: dict[str, Any] = {
                "id": "farm-1",
                "name": "Green Valley Farm",
                "location": "Nashik",
                "total_area": 4.5,
                "area_unit": "acres",
            }
            if self.with_coords:
                farm["latitude"] = 20.0
                farm["longitude"] = 73.8
            return [farm]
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
        if method == "GET" and table == "scans":
            return self.scans
        if method == "GET" and table == "irrigation_logs":
            return self.irrigation_logs
        if method == "GET" and table == "irrigation_settings":
            return self.irrigation_settings
        if method == "GET" and table == "chat_messages":
            return self.history_rows
        if method == "POST" and table == "chat_messages" and json_body:
            self.saved_messages.append(json_body)
            return [json_body]
        return []

    async def download_storage_object(
        self,
        bucket: str,
        object_path: str,
        *,
        access_token: str,
    ) -> tuple[bytes, str] | None:
        return self.stored_image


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
        image_bytes: bytes | None = None,
        image_mime_type: str = "image/jpeg",
        response_style: str = "default",
    ) -> str:
        self.last_call = {
            "user_message": user_message,
            "farm_context": farm_context,
            "history": history,
            "image_bytes": image_bytes,
            "image_mime_type": image_mime_type,
            "response_style": response_style,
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


def test_farmbrain_context_includes_scans_weather_irrigation() -> None:
    class FakeProvider:
        async def fetch_forecast(self, latitude: float, longitude: float) -> dict[str, Any]:
            return {
                "timezone": "Asia/Kolkata",
                "current": {
                    "temperature_c": 30.0,
                    "humidity_pct": 60.0,
                    "precipitation_mm": 0.0,
                    "wind_speed_kmh": 11.0,
                    "condition": "Clear Sky",
                    "et0_today_mm": 6.5,
                },
                "hourly": [
                    {
                        "time": "2026-12-02T10:00",
                        "temperature_c": 30.0,
                        "precipitation_mm": 0.0,
                        "precipitation_probability_pct": 5.0,
                        "wind_speed_kmh": 11.0,
                    }
                ],
                "daily": [
                    {
                        "date": "2026-12-02",
                        "temp_max_c": 32.0,
                        "temp_min_c": 21.0,
                        "precipitation_sum_mm": 0.0,
                        "wind_speed_max_kmh": 14.0,
                        "et0_mm": 6.5,
                    }
                ],
                "past_3_days_rain_mm": 0.0,
            }

    db = FakeSupabaseForChat(
        has_farm=True,
        with_coords=True,
        scans=[
            {
                "id": "scan-1",
                "crop": "Tomato",
                "created_at": "2026-12-01T08:00:00Z",
                "is_plant_leaf": True,
                "image_quality": "good",
                "visible_symptoms": ["Yellowing lower leaves"],
                "possible_issues": ["Early blight"],
                "general_care_tips": ["Prune affected leaves"],
                "see_expert": True,
            }
        ],
        irrigation_logs=[
            {
                "irrigated_at": "2026-11-30T07:00:00Z",
                "litres": 200.0,
                "minutes": 20.0,
                "method": "drip",
            }
        ],
        irrigation_settings=[
            {"farm_id": "farm-1", "plot_id": None, "soil_type": "loam", "irrigation_method": "drip"}
        ],
    )
    gemini = FakeGeminiService(reply="Check weather and soil.")
    cache = WeatherCache()

    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: db
    app.dependency_overrides[get_gemini_service] = lambda: gemini
    app.dependency_overrides[get_open_meteo_client] = lambda: FakeProvider()
    app.dependency_overrides[get_weather_cache] = lambda: cache
    client = TestClient(app)

    try:
        res = client.post(
            "/api/v1/farmbrain/chat",
            json={"message": "Should I spray today?"},
        )
        assert res.status_code == 200
        ctx = gemini.last_call["farm_context"]
        assert "Crop Doctor Scans (AI-suggested, not a confirmed diagnosis)" in ctx
        assert "Yellowing lower leaves" in ctx
        assert "Weather Context: source=live" in ctx
        assert "Next 24h:" in ctx
        assert "7-Day Outlook:" in ctx
        assert "Irrigation Context (model estimates are NOT sensor readings)" in ctx
        assert "Last Irrigation (source: your log)" in ctx
        assert "[source: model estimate]" in ctx
        assert gemini.last_call["image_bytes"] is None
    finally:
        app.dependency_overrides.clear()


def test_farmbrain_scan_id_first_and_explicit_reinspection() -> None:
    db = FakeSupabaseForChat(
        has_farm=True,
        with_coords=False,
        scans=[
            {
                "id": "scan-latest",
                "crop": "Rice",
                "created_at": "2026-12-02T09:00:00Z",
                "is_plant_leaf": True,
                "image_quality": "good",
                "visible_symptoms": ["Brown tips"],
                "possible_issues": [],
                "general_care_tips": [],
                "see_expert": False,
                "image_path": "user-1/scan-latest.jpg",
            },
            {
                "id": "scan-target",
                "crop": "Tomato",
                "created_at": "2026-12-01T08:00:00Z",
                "is_plant_leaf": True,
                "image_quality": "good",
                "visible_symptoms": ["Concentric rings"],
                "possible_issues": ["Fungal spot"],
                "general_care_tips": ["Avoid overhead watering"],
                "see_expert": True,
                "image_path": "user-1/scan-target.jpg",
            },
        ],
        stored_image=(b"\xff\xd8\xff\xe0fake-jpeg", "image/jpeg"),
    )
    gemini = FakeGeminiService()

    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: db
    app.dependency_overrides[get_gemini_service] = lambda: gemini
    client = TestClient(app)

    try:
        # 1. Normal follow-up with scan_id -> target scan first, no image sent
        res1 = client.post(
            "/api/v1/farmbrain/chat",
            json={"message": "What does this mean for my Tomato?", "scan_id": "scan-target"},
        )
        assert res1.status_code == 200
        ctx1 = gemini.last_call["farm_context"]
        assert "[ASKING ABOUT THIS SCAN] date=2026-12-01, crop=Tomato" in ctx1
        assert ctx1.index("scan-target" if "scan-target" in ctx1 else "Tomato") < ctx1.index("Rice")
        assert "source=unavailable (farm coordinates not set)" in ctx1
        assert gemini.last_call["image_bytes"] is None

        # 2. Explicit request to look at the photo again -> image attached
        res2 = client.post(
            "/api/v1/farmbrain/chat",
            json={"message": "Please look at the photo again", "scan_id": "scan-target"},
        )
        assert res2.status_code == 200
        assert gemini.last_call["image_bytes"] == b"\xff\xd8\xff\xe0fake-jpeg"
        assert "re-examined the stored scan photo" in gemini.last_call["farm_context"]
    finally:
        app.dependency_overrides.clear()


def test_farmbrain_stale_weather_is_labelled() -> None:
    from datetime import datetime, timedelta, timezone

    cache = WeatherCache()
    old_time = datetime.now(timezone.utc) - timedelta(hours=5)
    cache.set(
        20.0,
        73.8,
        {
            "timezone": "Asia/Kolkata",
            "current": {"temperature_c": 29.0, "condition": "Clear Sky", "et0_today_mm": 5.0},
            "hourly": [],
            "daily": [{"date": "2026-12-01", "et0_mm": 5.0}],
        },
        old_time,
    )

    class FailingProvider:
        async def fetch_forecast(self, latitude: float, longitude: float) -> dict[str, Any]:
            raise RuntimeError("Upstream down")

    db = FakeSupabaseForChat(has_farm=True, with_coords=True)
    gemini = FakeGeminiService()

    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: db
    app.dependency_overrides[get_gemini_service] = lambda: gemini
    app.dependency_overrides[get_open_meteo_client] = lambda: FailingProvider()
    app.dependency_overrides[get_weather_cache] = lambda: cache
    client = TestClient(app)

    try:
        res = client.post("/api/v1/farmbrain/chat", json={"message": "Should I irrigate?"})
        assert res.status_code == 200
        ctx = gemini.last_call["farm_context"]
        assert "Weather Context: source=cached" in ctx
        assert "stale=True" in ctx
        assert "Weather is cached/stale" in ctx
    finally:
        app.dependency_overrides.clear()


def test_farmbrain_chat_spoken_response_style() -> None:
    db = FakeSupabaseForChat(has_farm=True)
    gemini = FakeGeminiService(reply="Water your Tomato plot today.")

    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: db
    app.dependency_overrides[get_gemini_service] = lambda: gemini
    client = TestClient(app)

    try:
        res = client.post(
            "/api/v1/farmbrain/chat",
            json={"message": "Should I irrigate today?", "response_style": "spoken"},
        )
        assert res.status_code == 200
        assert gemini.last_call["response_style"] == "spoken"
    finally:
        app.dependency_overrides.clear()
