from typing import Any

from fastapi.testclient import TestClient

from app.auth import AuthenticatedUser, get_current_user
from app.main import app
from app.services.demo_service import build_demo_seed_data, build_demo_weather
from app.services.gemini_service import get_gemini_service
from app.services.irrigation_engine import compute_plot_recommendation
from app.supabase_client import get_supabase_client


class RecordingSupabase:
    """Tracks every table read/written to prove demo/real isolation."""

    def __init__(self, *, demo_user_id: str = "demo-user-1") -> None:
        self.calls: list[tuple[str, str]] = []
        seed = build_demo_seed_data(demo_user_id)
        self.demo_tables: dict[str, list[dict[str, Any]]] = {
            "demo_farms": [seed["farm"]],
            "demo_plots": list(seed["plots"]),
            "demo_irrigation_settings": [seed["settings"]],
            "demo_irrigation_logs": list(seed["logs"]),
            "demo_irrigation_reminders": list(seed["reminders"]),
            "demo_scans": list(seed["scans"]),
            "demo_chat_messages": [],
        }
        self.real_tables: dict[str, list[dict[str, Any]]] = {
            "farms": [{"id": "real-f1", "user_id": "real-1", "name": "Real Farm"}],
            "plots": [],
            "irrigation_settings": [],
            "irrigation_logs": [],
            "irrigation_reminders": [],
            "scans": [],
            "chat_messages": [],
            "weather_alert_dismissals": [],
        }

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
        self.calls.append((method, table))
        store = self.demo_tables if table.startswith("demo_") else self.real_tables
        rows = store.setdefault(table, [])

        if method == "GET":
            return list(rows)
        if method == "POST" and json_body:
            item = {"id": json_body.get("id") or f"id-{len(rows) + 1}", **json_body}
            rows.append(item)
            return [item]
        if method == "PATCH" and json_body:
            for r in rows:
                r.update(json_body)
            return rows[:1]
        if method == "DELETE":
            rows.clear()
            return []
        return []


def _demo_user() -> AuthenticatedUser:
    return AuthenticatedUser(
        user_id="demo-user-1",
        email="demo@cropilot.in",
        role="authenticated",
        access_token="demo-jwt",
        claims={"sub": "demo-user-1", "is_demo": True},
        is_demo=True,
    )


def _real_user() -> AuthenticatedUser:
    return AuthenticatedUser(
        user_id="real-1",
        email="farmer@cropilot.in",
        role="authenticated",
        access_token="real-jwt",
        claims={"sub": "real-1"},
        is_demo=False,
    )


def test_demo_scenarios_produce_expected_recommendations() -> None:
    seed = build_demo_seed_data("demo-user-1")
    tomato_plot = seed["plots"][0]

    dry_weather = build_demo_weather("dry_spell")
    assert dry_weather["source"] == "Demo"
    dry_rec = compute_plot_recommendation(plot=tomato_plot, soil_type="loam", weather=dry_weather)
    assert dry_rec["status"] == "today"
    assert dry_rec["depth_range_mm"] is not None

    rainy_weather = build_demo_weather("rainy_week")
    assert rainy_weather["source"] == "Demo"
    rainy_rec = compute_plot_recommendation(
        plot=tomato_plot, soil_type="loam", weather=rainy_weather
    )
    assert rainy_rec["status"] == "not_needed"


def test_demo_isolation_real_user_never_sees_demo_and_demo_never_writes_real() -> None:
    db = RecordingSupabase()
    app.dependency_overrides[get_supabase_client] = lambda: db
    client = TestClient(app)

    try:
        # 1. Real user queries farms -> only real 'farms' table touched, never demo_farms
        app.dependency_overrides[get_current_user] = _real_user
        real_farms = client.get("/farms")
        assert real_farms.status_code == 200
        assert real_farms.json()[0]["name"] == "Real Farm"
        assert all(not tbl.startswith("demo_") for _, tbl in db.calls)

        # Real user cannot call demo-only scenario/reset endpoints
        scen_forbidden = client.post(
            "/api/v1/demo/scenario", json={"scenario": "dry_spell"}
        )
        assert scen_forbidden.status_code == 403
        assert client.post("/api/v1/demo/reset").status_code == 403

        # 2. Demo user reads/writes -> only demo_* tables touched, real tables untouched
        db.calls.clear()
        app.dependency_overrides[get_current_user] = _demo_user

        class FakeGemini:
            def __init__(self) -> None:
                self.last_context = ""

            async def generate_reply(self, *, farm_context: str, **_: Any) -> str:
                self.last_context = farm_context
                return "Simulated demo reply."

        gemini = FakeGemini()
        app.dependency_overrides[get_gemini_service] = lambda: gemini

        # Switch to dry_spell and verify irrigation overview + weather + alerts
        scen_ok = client.post("/api/v1/demo/scenario", json={"scenario": "dry_spell"})
        assert scen_ok.status_code == 200
        w_res = client.get("/api/v1/weather")
        assert w_res.status_code == 200
        assert w_res.json()["source"] == "Demo"

        alerts_res = client.get("/api/v1/weather/alerts")
        assert alerts_res.status_code == 200
        assert alerts_res.json()["alerts"] == []

        irr_res = client.get("/api/v1/irrigation/overview")
        assert irr_res.status_code == 200
        irr = irr_res.json()
        assert irr["weather_source"] == "Demo"
        assert irr["soil_source"] == "Demo"
        assert irr["log_summary"]["source"] == "Demo"
        assert irr["recommendations"][0]["status"] == "today"
        assert irr["recommendations"][0]["source"] == "Demo"

        # Log irrigation & chat in demo mode -> writes only to demo_* tables
        log_res = client.post(
            "/api/v1/irrigation/logs",
            json={"farm_id": irr["farm"]["id"], "litres": 150.0, "method": "drip"},
        )
        assert log_res.status_code == 201

        chat_res = client.post("/api/v1/farmbrain/chat", json={"message": "Should I irrigate?"})
        assert chat_res.status_code == 200
        assert "SIMULATED demo data" in gemini.last_context

        assert all(tbl.startswith("demo_") for _, tbl in db.calls)

        # Reset demo restores clean seed data
        reset_res = client.post("/api/v1/demo/reset")
        assert reset_res.status_code == 200
        assert reset_res.json()["reset"] is True
        assert len(db.demo_tables["demo_irrigation_logs"]) == 14
        assert len(db.demo_tables["demo_scans"]) == 2
        assert len(db.demo_tables["demo_chat_messages"]) == 0
    finally:
        app.dependency_overrides.clear()
