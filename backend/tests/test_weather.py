from datetime import datetime, timedelta, timezone
from typing import Any

import pytest
from fastapi.testclient import TestClient

from app.auth import AuthenticatedUser, get_current_user
from app.main import app
from app.services.weather_service import (
    CACHE_SCHEMA_VERSION,
    CachedWeatherEntry,
    WeatherCache,
    _format_met_no_symbol,
    evaluate_weather_alerts,
    get_open_meteo_client,
    get_weather_cache,
    get_weather_with_cache,
    normalize_open_meteo_payload,
)
from app.supabase_client import get_supabase_client


class FakeWeatherProvider:
    def __init__(self, *, payload: dict[str, Any] | None = None, should_fail: bool = False) -> None:
        self.payload = payload or {
            "timezone": "Asia/Kolkata",
            "current": {
                "temperature_2m": None,
                "temperature_c": 28.5,
                "humidity_pct": 62.0,
                "precipitation_mm": 0.0,
                "wind_speed_kmh": 12.0,
                "condition": "Clear Sky",
                "observed_at": "2026-12-01T10:00",
            },
            "hourly": [
                {
                    "time": "2026-12-01T10:00",
                    "temperature_c": 28.5,
                    "precipitation_probability_pct": 10.0,
                    "precipitation_mm": 0.0,
                    "wind_speed_kmh": 12.0,
                    "condition": "Clear Sky",
                }
            ],
            "daily": [
                {
                    "date": "2026-12-01",
                    "temp_max_c": 31.0,
                    "temp_min_c": 21.0,
                    "precipitation_sum_mm": 0.0,
                    "precipitation_probability_pct": 10.0,
                    "wind_speed_max_kmh": 14.0,
                    "condition": "Clear Sky",
                }
            ],
        }
        self.should_fail = should_fail

    async def geocode(self, query: str) -> list[dict[str, Any]]:
        return [
            {
                "name": "Nashik",
                "display_name": "Nashik, Maharashtra, India",
                "latitude": 19.9975,
                "longitude": 73.7898,
            }
        ]

    async def fetch_forecast(self, latitude: float, longitude: float) -> dict[str, Any]:
        if self.should_fail:
            raise RuntimeError("Upstream Open-Meteo down")
        return self.payload


class FakeSupabaseForWeather:
    def __init__(self, *, farm: dict[str, Any] | None, dismissed: list[str] | None = None) -> None:
        self.farm = farm
        self.dismissed = list(dismissed or [])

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
        if table == "farms" and method == "GET":
            return [self.farm] if self.farm else []
        if table == "weather_alert_dismissals" and method == "GET":
            return [{"alert_key": k} for k in self.dismissed]
        if table == "weather_alert_dismissals" and method == "POST" and json_body:
            self.dismissed.append(str(json_body.get("alert_key", "")))
            return [json_body]
        return []


def _fake_user() -> AuthenticatedUser:
    return AuthenticatedUser(
        user_id="user-w-1",
        email="farmer@cropilot.in",
        role="authenticated",
        access_token="jwt-w",
        claims={"sub": "user-w-1"},
    )


@pytest.mark.anyio
async def test_weather_cache_live_cached_stale_unavailable() -> None:
    cache = WeatherCache()
    t0 = datetime(2026, 12, 1, 10, 0, tzinfo=timezone.utc)

    # 1. Live fetch
    res_live = await get_weather_with_cache(
        latitude=20.0,
        longitude=73.8,
        provider=FakeWeatherProvider(),  # type: ignore[arg-type]
        cache=cache,
        now=t0,
    )
    assert res_live["source"] == "live"
    assert res_live["stale"] is False

    # 2. Within 15 min -> cache hit reported as 'live' with original fetched_at
    res_fresh_hit = await get_weather_with_cache(
        latitude=20.0,
        longitude=73.8,
        provider=FakeWeatherProvider(should_fail=True),  # type: ignore[arg-type]
        cache=cache,
        now=t0 + timedelta(minutes=7),
    )
    assert res_fresh_hit["source"] == "live"
    assert res_fresh_hit["stale"] is False
    assert res_fresh_hit["fetched_at"] == t0.isoformat()

    # 3. > 15 min (< 3h) and upstream fails -> cached, not stale
    res_cached = await get_weather_with_cache(
        latitude=20.0,
        longitude=73.8,
        provider=FakeWeatherProvider(should_fail=True),  # type: ignore[arg-type]
        cache=cache,
        now=t0 + timedelta(minutes=20),
    )
    assert res_cached["source"] == "cached"
    assert res_cached["stale"] is False

    # 3. > 3 hours and upstream fails -> cached + stale=True
    res_stale = await get_weather_with_cache(
        latitude=20.0,
        longitude=73.8,
        provider=FakeWeatherProvider(should_fail=True),  # type: ignore[arg-type]
        cache=cache,
        now=t0 + timedelta(hours=4),
    )
    assert res_stale["source"] == "cached"
    assert res_stale["stale"] is True

    # 4. Different coords, upstream fails, no cache -> unavailable
    res_unavail = await get_weather_with_cache(
        latitude=10.0,
        longitude=77.0,
        provider=FakeWeatherProvider(should_fail=True),  # type: ignore[arg-type]
        cache=cache,
        now=t0,
    )
    assert res_unavail["source"] == "unavailable"
    assert res_unavail["current"] is None


def test_weather_missing_coordinates() -> None:
    db = FakeSupabaseForWeather(farm={"id": "f1", "name": "My Farm", "location": "Nashik"})
    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: db
    client = TestClient(app)
    try:
        res = client.get("/api/v1/weather")
        assert res.status_code == 200
        body = res.json()
        assert body["has_farm"] is True
        assert body["has_coordinates"] is False
        assert body["source"] == "unavailable"
    finally:
        app.dependency_overrides.clear()


def test_weather_alert_thresholds_and_no_stale_alerts() -> None:
    extreme_weather = {
        "source": "live",
        "stale": False,
        "current": {"temperature_c": 40.0, "humidity_pct": 92.0, "wind_speed_kmh": 40.0},
        "hourly": [{"temperature_c": 6.0, "precipitation_mm": 30.0, "wind_speed_kmh": 40.0}],
        "daily": [{"date": "2026-12-01"}],
    }
    alerts = evaluate_weather_alerts(extreme_weather, farm_id="f1")
    types = {a["alert_type"] for a in alerts}
    assert types == {
        "low_temperature",
        "high_temperature",
        "heavy_rain",
        "strong_wind",
        "high_humidity",
    }

    # Never generate alerts from cached or stale data
    assert evaluate_weather_alerts({**extreme_weather, "source": "cached"}, farm_id="f1") == []
    assert evaluate_weather_alerts({**extreme_weather, "stale": True}, farm_id="f1") == []
    assert evaluate_weather_alerts({**extreme_weather, "source": "unavailable"}, farm_id="f1") == []


def test_weather_alerts_endpoint_and_dismiss() -> None:
    cache = WeatherCache()
    db = FakeSupabaseForWeather(
        farm={"id": "f1", "name": "Green Valley", "latitude": 20.0, "longitude": 73.8}
    )
    provider = FakeWeatherProvider(
        payload={
            "timezone": "Asia/Kolkata",
            "current": {
                "temperature_c": 41.0,
                "humidity_pct": 50.0,
                "precipitation_mm": 0.0,
                "wind_speed_kmh": 10.0,
                "condition": "Clear Sky",
            },
            "hourly": [],
            "daily": [{"date": "2026-12-01"}],
        }
    )

    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: db
    app.dependency_overrides[get_open_meteo_client] = lambda: provider
    app.dependency_overrides[get_weather_cache] = lambda: cache
    client = TestClient(app)

    try:
        res = client.get("/api/v1/weather/alerts")
        assert res.status_code == 200
        body = res.json()
        assert body["threshold_notice"] == "prototype thresholds, not agronomically validated"
        assert len(body["alerts"]) == 1
        key = body["alerts"][0]["alert_key"]

        dismiss_res = client.post(f"/api/v1/weather/alerts/{key}/dismiss")
        assert dismiss_res.status_code == 200

        # Clear cache so next call evaluates live again; dismissed alert is filtered out
        cache.clear()
        res_after = client.get("/api/v1/weather/alerts")
        assert res_after.json()["alerts"] == []
    finally:
        app.dependency_overrides.clear()


def test_normalize_open_meteo_extracts_soil_and_et0_fields() -> None:
    raw = {
        "timezone": "Asia/Kolkata",
        "current": {
            "time": "2026-12-01T12:00",
            "temperature_2m": 29.0,
            "relative_humidity_2m": 58.0,
            "precipitation": 0.0,
            "wind_speed_10m": 10.0,
            "cloud_cover": 20.0,
            "weather_code": 1,
        },
        "hourly": {
            "time": ["2026-12-01T00:00", "2026-12-01T01:00"],
            "temperature_2m": [22.0, 21.5],
            "precipitation_probability": [5, 5],
            "precipitation": [0.0, 0.0],
            "wind_speed_10m": [6.0, 5.0],
            "weather_code": [1, 1],
            "soil_temperature_0cm": [21.9, 21.6],
            "soil_moisture_0_to_1cm": [0.266, 0.264],
        },
        "daily": {
            "time": ["2026-12-01"],
            "temperature_2m_max": [31.0],
            "temperature_2m_min": [21.0],
            "precipitation_sum": [0.0],
            "precipitation_probability_max": [10],
            "wind_speed_10m_max": [12.0],
            "weather_code": [1],
            "et0_fao_evapotranspiration": [4.23],
        },
    }
    normalized = normalize_open_meteo_payload(raw, air_quality_index=42.0)
    assert normalized["current"]["soil_moisture_pct"] == 26.6
    assert normalized["current"]["soil_temperature_c"] == 21.9
    assert normalized["current"]["et0_today_mm"] == 4.23
    assert normalized["daily"][0]["et0_mm"] == 4.23
    assert normalized["soil_moisture_trend"] == [{"date": "2026-12-01", "moisture_pct": 26.5}]


def test_cache_key_is_versioned_and_ignores_legacy_entries() -> None:
    cache = WeatherCache()
    t0 = datetime(2026, 12, 1, 10, 0, tzinfo=timezone.utc)
    # Inject a legacy unversioned entry directly into _store
    cache._store["11.343,77.727"] = CachedWeatherEntry(
        payload={"current": {}},
        fetched_at=t0,
    )
    assert cache.get(11.3428, 77.72741) is None
    assert WeatherCache._key(11.3428, 77.72741).startswith(f"{CACHE_SCHEMA_VERSION}:")


def test_format_met_no_symbol_spacing() -> None:
    assert _format_met_no_symbol("partlycloudy_night") == "Partly cloudy night"
    assert _format_met_no_symbol("clearsky_day") == "Clear sky day"
