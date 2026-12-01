from datetime import datetime, timedelta, timezone
from typing import Any

from fastapi.testclient import TestClient

from app.auth import AuthenticatedUser, get_current_user
from app.main import app
from app.routers.irrigation import compute_log_totals
from app.services.irrigation_engine import compute_plot_recommendation
from app.supabase_client import get_supabase_client


def test_recommendation_engine_dry_rainy_missing_stale() -> None:
    plot = {"id": "p1", "name": "Zone A", "crop": "Tomato", "growth_stage": "flowering"}

    # Dry -> today + depth range, never exact hour
    dry_weather = {
        "has_coordinates": True,
        "source": "live",
        "stale": False,
        "past_3_days_rain_mm": 0.0,
        "current": {"et0_today_mm": 7.5},
        "daily": [{"precipitation_sum_mm": 0.0, "et0_mm": 7.5}],
    }
    dry_rec = compute_plot_recommendation(plot=plot, soil_type="loam", weather=dry_weather)
    assert dry_rec["status"] == "today"
    assert dry_rec["depth_range_mm"] is not None
    assert "hours" not in dry_rec["reason"].lower()

    # Rainy -> not_needed
    rainy_weather = {
        "has_coordinates": True,
        "source": "live",
        "stale": False,
        "past_3_days_rain_mm": 20.0,
        "current": {"et0_today_mm": 4.0},
        "daily": [{"precipitation_sum_mm": 12.0, "et0_mm": 4.0}],
    }
    rainy_rec = compute_plot_recommendation(plot=plot, soil_type="loam", weather=rainy_weather)
    assert rainy_rec["status"] == "not_needed"
    assert rainy_rec["depth_range_mm"] is None

    # Stale weather -> insufficient_data
    stale_rec = compute_plot_recommendation(
        plot=plot,
        soil_type="loam",
        weather={**dry_weather, "stale": True},
    )
    assert stale_rec["status"] == "insufficient_data"
    assert "fresh_weather_data" in stale_rec["missing_inputs"]

    # Missing crop & coordinates -> insufficient_data
    missing_rec = compute_plot_recommendation(
        plot=None,
        soil_type="loam",
        weather={"has_coordinates": False, "source": "unavailable", "stale": False},
    )
    assert missing_rec["status"] == "insufficient_data"
    assert "crop" in missing_rec["missing_inputs"]
    assert "farm_coordinates" in missing_rec["missing_inputs"]


def test_compute_log_totals_empty_and_filled() -> None:
    empty = compute_log_totals([])
    assert empty["has_logs"] is False
    assert empty["water_today_litres"] is None
    assert empty["water_week_litres"] is None

    now = datetime(2026, 12, 1, 12, 0, tzinfo=timezone.utc)
    logs = [
        {"irrigated_at": now.isoformat(), "litres": 500.0},
        {"irrigated_at": (now - timedelta(days=2)).isoformat(), "litres": 700.0},
    ]
    filled = compute_log_totals(logs, now=now)
    assert filled["has_logs"] is True
    assert filled["water_today_litres"] == 500.0
    assert filled["water_week_litres"] == 1200.0


def test_create_log_converts_minutes_using_flow_rate() -> None:
    class FakeDB:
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
            if table == "irrigation_settings" and method == "GET":
                return [{"farm_id": "f1", "plot_id": None, "flow_rate_lpm": 10.0}]
            if table == "irrigation_logs" and method == "POST" and json_body:
                return [{"id": "log-1", **json_body}]
            return []

    app.dependency_overrides[get_current_user] = lambda: AuthenticatedUser(
        user_id="u1",
        email="f@c.in",
        role="authenticated",
        access_token="jwt",
        claims={"sub": "u1"},
    )
    app.dependency_overrides[get_supabase_client] = lambda: FakeDB()
    client = TestClient(app)
    try:
        res = client.post(
            "/api/v1/irrigation/logs",
            json={"farm_id": "f1", "minutes": 30, "method": "drip"},
        )
        assert res.status_code == 201
        body = res.json()
        assert body["litres"] == 300.0
        assert body["converted_from_flow_rate"] is True
    finally:
        app.dependency_overrides.clear()
