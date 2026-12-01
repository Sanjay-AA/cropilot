"""Open-Meteo geocoding, weather normalization, 15-min caching, and alert evaluation."""

from __future__ import annotations

import asyncio
import logging
import math
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from typing import Any

import httpx

from app import weather_thresholds as thresholds

logger = logging.getLogger("cropilot.weather")

OPEN_METEO_FORECAST_URL = "https://api.open-meteo.com/v1/forecast"
OPEN_METEO_AIR_QUALITY_URL = "https://air-quality-api.open-meteo.com/v1/air-quality"
OPEN_METEO_GEOCODING_URL = "https://geocoding-api.open-meteo.com/v1/search"
MET_NO_FORECAST_URL = "https://api.met.no/weatherapi/locationforecast/2.0/compact"

CACHE_TTL = timedelta(minutes=15)
STALE_AGE = timedelta(hours=3)
CACHE_SCHEMA_VERSION = "v2"
_inflight_locks: dict[str, asyncio.Lock] = {}


def _format_met_no_symbol(symbol: str | None) -> str:
    """Format met.no symbol codes like 'partlycloudy_night' into 'Partly cloudy night'."""
    if not isinstance(symbol, str) or not symbol.strip():
        return "Clear"
    text = symbol.strip().lower().replace("_", " ")
    replacements = (
        ("heavyrainshowers", "heavy rain showers"),
        ("lightrainshowers", "light rain showers"),
        ("rainshowers", "rain showers"),
        ("heavysleetshowers", "heavy sleet showers"),
        ("lightsleetshowers", "light sleet showers"),
        ("sleetshowers", "sleet showers"),
        ("heavysnowshowers", "heavy snow showers"),
        ("lightsnowshowers", "light snow showers"),
        ("snowshowers", "snow showers"),
        ("partlycloudy", "partly cloudy"),
        ("clearsky", "clear sky"),
        ("heavyrain", "heavy rain"),
        ("lightrain", "light rain"),
        ("heavysleet", "heavy sleet"),
        ("lightsleet", "light sleet"),
        ("heavysnow", "heavy snow"),
        ("lightsnow", "light snow"),
        ("andthunder", "and thunder"),
        ("polartwilight", "polar twilight"),
    )
    for src, dst in replacements:
        text = text.replace(src, dst)
    text = " ".join(text.split())
    return text[0].upper() + text[1:] if text else "Clear"


def wmo_code_to_condition(code: int | None) -> str:
    """Map WMO weather interpretation codes to concise human-readable labels."""
    if code is None:
        return "Unknown"
    if code == 0:
        return "Clear Sky"
    if code in (1, 2):
        return "Partly Cloudy"
    if code == 3:
        return "Overcast"
    if code in (45, 48):
        return "Foggy"
    if code in (51, 53, 55, 56, 57):
        return "Drizzle"
    if code in (61, 63, 65, 66, 67, 80, 81, 82):
        return "Rain"
    if code in (71, 73, 75, 77, 85, 86):
        return "Snow"
    if code in (95, 96, 99):
        return "Thunderstorm"
    return "Mixed Conditions"


def _finite_float(val: Any) -> float | None:
    if val is None or isinstance(val, bool):
        return None
    try:
        f = float(val)
    except (TypeError, ValueError):
        return None
    return f if math.isfinite(f) else None


def _int_val(val: Any) -> int | None:
    if val is None or isinstance(val, bool):
        return None
    try:
        return int(val)
    except (TypeError, ValueError):
        return None


@dataclass
class CachedWeatherEntry:
    payload: dict[str, Any]
    fetched_at: datetime


class WeatherCache:
    """In-memory weather cache keyed by rounded (lat, lon)."""

    def __init__(self) -> None:
        self._store: dict[str, CachedWeatherEntry] = {}

    @staticmethod
    def _key(lat: float, lon: float) -> str:
        return f"{CACHE_SCHEMA_VERSION}:{round(lat, 3):.3f},{round(lon, 3):.3f}"

    def get(self, lat: float, lon: float) -> CachedWeatherEntry | None:
        return self._store.get(self._key(lat, lon))

    def set(self, lat: float, lon: float, payload: dict[str, Any], fetched_at: datetime) -> None:
        self._store[self._key(lat, lon)] = CachedWeatherEntry(
            payload=payload,
            fetched_at=fetched_at,
        )

    def clear(self) -> None:
        self._store.clear()


_weather_cache = WeatherCache()


class OpenMeteoClient:
    """Calls Open-Meteo Geocoding and Forecast APIs with strict timeouts."""

    async def geocode(self, query: str) -> list[dict[str, Any]]:
        async with httpx.AsyncClient(timeout=10.0) as client:
            resp = await client.get(
                OPEN_METEO_GEOCODING_URL,
                params={"name": query, "count": 6, "language": "en", "format": "json"},
            )
            resp.raise_for_status()
            data = resp.json()

        results = data.get("results") if isinstance(data, dict) else None
        if not isinstance(results, list):
            return []

        cleaned: list[dict[str, Any]] = []
        for item in results:
            if not isinstance(item, dict):
                continue
            lat = _finite_float(item.get("latitude"))
            lon = _finite_float(item.get("longitude"))
            name = item.get("name")
            if lat is None or lon is None or not isinstance(name, str) or not name.strip():
                continue
            parts = [
                p.strip()
                for p in (name, item.get("admin1"), item.get("country"))
                if isinstance(p, str) and p.strip()
            ]
            cleaned.append(
                {
                    "name": name.strip(),
                    "display_name": ", ".join(parts),
                    "latitude": lat,
                    "longitude": lon,
                    "country": item.get("country"),
                    "admin1": item.get("admin1"),
                }
            )
        return cleaned

    async def fetch_forecast(self, latitude: float, longitude: float) -> dict[str, Any]:
        params = {
            "latitude": latitude,
            "longitude": longitude,
            "current": (
                "temperature_2m,relative_humidity_2m,precipitation,"
                "wind_speed_10m,cloud_cover,weather_code"
            ),
            "hourly": (
                "temperature_2m,relative_humidity_2m,wind_speed_10m,"
                "precipitation,precipitation_probability,weather_code,"
                "soil_temperature_0cm,soil_moisture_0_to_1cm"
            ),
            "daily": (
                "temperature_2m_max,temperature_2m_min,precipitation_sum,"
                "precipitation_probability_max,wind_speed_10m_max,weather_code,"
                "et0_fao_evapotranspiration"
            ),
            "temperature_unit": "celsius",
            "wind_speed_unit": "kmh",
            "precipitation_unit": "mm",
            "timezone": "auto",
            "past_days": 3,
            "forecast_days": 7,
        }
        headers = {"User-Agent": "cropilot-backend/1.0", "Accept": "application/json"}
        last_exc: Exception | None = None
        async with httpx.AsyncClient(timeout=12.0, headers=headers) as client:
            for attempt in range(2):
                try:
                    resp = await client.get(OPEN_METEO_FORECAST_URL, params=params)
                    resp.raise_for_status()
                    raw = resp.json()
                    aqi = await self._fetch_air_quality(client, latitude, longitude)
                    return normalize_open_meteo_payload(raw, air_quality_index=aqi)
                except (httpx.TimeoutException, httpx.RequestError, httpx.HTTPStatusError) as exc:
                    last_exc = exc
                    # Do not retry 429 rate-limits; fall back immediately.
                    if isinstance(exc, httpx.HTTPStatusError) and exc.response.status_code == 429:
                        break
                    if attempt == 0:
                        await asyncio.sleep(0.5)
                        continue
            # Fallback to met.no Locationforecast 2.0 when Open-Meteo fails/429s.
            try:
                return await self._fetch_met_no_fallback(client, latitude, longitude)
            except Exception:
                pass
        assert last_exc is not None
        raise last_exc

    async def _fetch_met_no_fallback(
        self, client: httpx.AsyncClient, latitude: float, longitude: float
    ) -> dict[str, Any]:
        """Fallback to free met.no Locationforecast 2.0 when Open-Meteo is rate-limited."""
        resp = await client.get(
            MET_NO_FORECAST_URL,
            params={"lat": round(latitude, 4), "lon": round(longitude, 4)},
            headers={"User-Agent": "cropilot-backend/1.0 (https://cropilot.in)"},
            timeout=10.0,
        )
        resp.raise_for_status()
        data = resp.json()
        timeseries = (
            data.get("properties", {}).get("timeseries", [])
            if isinstance(data, dict)
            else []
        )
        if not isinstance(timeseries, list) or not timeseries:
            raise ValueError("Empty met.no timeseries")

        def _entry_details(entry: dict[str, Any]) -> dict[str, Any]:
            return entry.get("data", {}).get("instant", {}).get("details", {})

        first = timeseries[0]
        d0 = _entry_details(first)
        next_1h = first.get("data", {}).get("next_1_hours", {}).get("details", {})
        symbol = (
            first.get("data", {})
            .get("next_1_hours", {})
            .get("summary", {})
            .get("symbol_code")
        )
        condition = _format_met_no_symbol(symbol)

        current = {
            "temperature_c": _finite_float(d0.get("air_temperature")),
            "humidity_pct": _finite_float(d0.get("relative_humidity")),
            "precipitation_mm": _finite_float(next_1h.get("precipitation_amount")) or 0.0,
            "wind_speed_kmh": (
                round(_finite_float(d0.get("wind_speed")) * 3.6, 1)
                if _finite_float(d0.get("wind_speed")) is not None
                else None
            ),
            "cloud_cover_pct": _finite_float(d0.get("cloud_area_fraction")),
            "air_quality_index": None,
            "weather_code": None,
            "condition": condition,
            "observed_at": first.get("time"),
            "soil_moisture_pct": None,
            "soil_temperature_c": None,
            "et0_today_mm": None,
        }

        hourly: list[dict[str, Any]] = []
        for entry in timeseries[:24]:
            det = _entry_details(entry)
            n1 = entry.get("data", {}).get("next_1_hours", {}).get("details", {})
            sym = (
                entry.get("data", {})
                .get("next_1_hours", {})
                .get("summary", {})
                .get("symbol_code")
            )
            ws = _finite_float(det.get("wind_speed"))
            hourly.append(
                {
                    "time": entry.get("time"),
                    "temperature_c": _finite_float(det.get("air_temperature")),
                    "precipitation_probability_pct": None,
                    "precipitation_mm": _finite_float(n1.get("precipitation_amount")),
                    "wind_speed_kmh": round(ws * 3.6, 1) if ws is not None else None,
                    "condition": _format_met_no_symbol(sym) if isinstance(sym, str) else "",
                }
            )

        by_day: dict[str, list[float]] = {}
        for entry in timeseries:
            t = entry.get("time")
            temp = _finite_float(_entry_details(entry).get("air_temperature"))
            if isinstance(t, str) and len(t) >= 10 and temp is not None:
                by_day.setdefault(t[:10], []).append(temp)

        daily = [
            {
                "date": day,
                "temp_max_c": round(max(vals), 1),
                "temp_min_c": round(min(vals), 1),
                "precipitation_sum_mm": None,
                "precipitation_probability_pct": None,
                "wind_speed_max_kmh": None,
                "et0_mm": None,
                "condition": condition,
            }
            for day, vals in list(by_day.items())[:7]
        ]

        return {
            "timezone": "UTC",
            "current": current,
            "hourly": hourly,
            "daily": daily,
            "past_3_days_rain_mm": 0.0,
            "soil_moisture_trend": [],
            "_is_fallback": True,
        }

    async def _fetch_air_quality(
        self, client: httpx.AsyncClient, latitude: float, longitude: float
    ) -> float | None:
        """Fetch real AQI from Open-Meteo Air Quality API; return None if unavailable."""
        try:
            resp = await client.get(
                OPEN_METEO_AIR_QUALITY_URL,
                params={
                    "latitude": latitude,
                    "longitude": longitude,
                    "current": "us_aqi",
                    "timezone": "auto",
                },
                timeout=6.0,
            )
            if resp.status_code >= 400:
                return None
            data = resp.json()
            current = data.get("current") if isinstance(data, dict) else None
            if isinstance(current, dict):
                return _finite_float(current.get("us_aqi"))
        except Exception:
            return None
        return None


def normalize_open_meteo_payload(
    raw: Any, *, air_quality_index: float | None = None
) -> dict[str, Any]:
    """Normalize Open-Meteo response into current, 24h hourly, and 7-day daily."""
    if not isinstance(raw, dict):
        raise ValueError("Open-Meteo response must be an object")

    tz_name = raw.get("timezone") if isinstance(raw.get("timezone"), str) else "UTC"
    current_raw = raw.get("current") if isinstance(raw.get("current"), dict) else {}
    w_code = _int_val(current_raw.get("weather_code"))
    current = {
        "temperature_c": _finite_float(current_raw.get("temperature_2m")),
        "humidity_pct": _finite_float(current_raw.get("relative_humidity_2m")),
        "precipitation_mm": _finite_float(current_raw.get("precipitation")),
        "wind_speed_kmh": _finite_float(current_raw.get("wind_speed_10m")),
        "cloud_cover_pct": _finite_float(current_raw.get("cloud_cover")),
        "air_quality_index": air_quality_index,
        "weather_code": w_code,
        "condition": wmo_code_to_condition(w_code),
        "observed_at": current_raw.get("time"),
    }

    # 24-hour hourly forecast (and soil moisture / temperature model estimates)
    hourly_raw = raw.get("hourly") if isinstance(raw.get("hourly"), dict) else {}
    h_times = hourly_raw.get("time") if isinstance(hourly_raw.get("time"), list) else []
    h_temps = hourly_raw.get("temperature_2m") or []
    h_rain_prob = hourly_raw.get("precipitation_probability") or []
    h_rain = hourly_raw.get("precipitation") or []
    h_wind = hourly_raw.get("wind_speed_10m") or []
    h_codes = hourly_raw.get("weather_code") or []
    h_soil_temp = hourly_raw.get("soil_temperature_0cm") or []
    h_soil_moist = hourly_raw.get("soil_moisture_0_to_1cm") or []

    # With past_days=3, the first 72 hours are past 3 days; today starts at index 72 if available.
    start_idx = 72 if len(h_times) > 72 else 0

    hourly: list[dict[str, Any]] = []
    for offset in range(24):
        i = start_idx + offset
        if i >= len(h_times):
            break
        code_i = _int_val(h_codes[i]) if i < len(h_codes) else None
        hourly.append(
            {
                "time": h_times[i],
                "temperature_c": _finite_float(h_temps[i]) if i < len(h_temps) else None,
                "precipitation_probability_pct": (
                    _finite_float(h_rain_prob[i]) if i < len(h_rain_prob) else None
                ),
                "precipitation_mm": _finite_float(h_rain[i]) if i < len(h_rain) else None,
                "wind_speed_kmh": _finite_float(h_wind[i]) if i < len(h_wind) else None,
                "condition": wmo_code_to_condition(code_i),
            }
        )

    # Current modelled soil moisture (%) & soil temperature (C) from Open-Meteo
    curr_soil_m_raw = (
        _finite_float(h_soil_moist[start_idx]) if start_idx < len(h_soil_moist) else None
    )
    curr_soil_t_raw = (
        _finite_float(h_soil_temp[start_idx]) if start_idx < len(h_soil_temp) else None
    )
    current["soil_moisture_pct"] = (
        round(curr_soil_m_raw * 100.0, 1) if curr_soil_m_raw is not None else None
    )
    current["soil_temperature_c"] = curr_soil_t_raw

    # Daily forecast (with past_days=3, indices 0..2 are past 3 days, index 3.. are today+next 6d)
    daily_raw = raw.get("daily") if isinstance(raw.get("daily"), dict) else {}
    d_dates = daily_raw.get("time") if isinstance(daily_raw.get("time"), list) else []
    d_max = daily_raw.get("temperature_2m_max") or []
    d_min = daily_raw.get("temperature_2m_min") or []
    d_rain = daily_raw.get("precipitation_sum") or []
    d_prob = daily_raw.get("precipitation_probability_max") or []
    d_wind = daily_raw.get("wind_speed_10m_max") or []
    d_codes = daily_raw.get("weather_code") or []
    d_et0 = daily_raw.get("et0_fao_evapotranspiration") or []

    daily_start = 3 if len(d_dates) > 3 else 0
    past_3_days_rain_mm = sum(
        _finite_float(d_rain[i]) or 0.0
        for i in range(min(daily_start, len(d_rain)))
    )

    daily: list[dict[str, Any]] = []
    for i in range(daily_start, min(len(d_dates), daily_start + 7)):
        code_i = _int_val(d_codes[i]) if i < len(d_codes) else None
        daily.append(
            {
                "date": d_dates[i],
                "temp_max_c": _finite_float(d_max[i]) if i < len(d_max) else None,
                "temp_min_c": _finite_float(d_min[i]) if i < len(d_min) else None,
                "precipitation_sum_mm": _finite_float(d_rain[i]) if i < len(d_rain) else None,
                "precipitation_probability_pct": (
                    _finite_float(d_prob[i]) if i < len(d_prob) else None
                ),
                "wind_speed_max_kmh": _finite_float(d_wind[i]) if i < len(d_wind) else None,
                "et0_mm": _finite_float(d_et0[i]) if i < len(d_et0) else None,
                "condition": wmo_code_to_condition(code_i),
            }
        )

    current["et0_today_mm"] = daily[0]["et0_mm"] if daily else None

    # 7-day modelled soil moisture trend grouped by date
    by_day: dict[str, list[float]] = {}
    for idx, t in enumerate(h_times):
        if not isinstance(t, str) or len(t) < 10:
            continue
        val = _finite_float(h_soil_moist[idx]) if idx < len(h_soil_moist) else None
        if val is not None:
            by_day.setdefault(t[:10], []).append(val * 100.0)
    soil_moisture_trend = [
        {"date": day, "moisture_pct": round(sum(vals) / len(vals), 1)}
        for day, vals in list(by_day.items())[-7:]
    ]

    return {
        "timezone": tz_name,
        "current": current,
        "hourly": hourly,
        "daily": daily,
        "past_3_days_rain_mm": round(past_3_days_rain_mm, 1),
        "soil_moisture_trend": soil_moisture_trend,
    }


async def get_weather_with_cache(
    *,
    latitude: float,
    longitude: float,
    provider: OpenMeteoClient,
    cache: WeatherCache = _weather_cache,
    now: datetime | None = None,
) -> dict[str, Any]:
    """
    Resolve weather with 15-min caching and 3-hour staleness flag:
    - Fresh cache (< 15 min): return cached with source='live', stale=False, original fetched_at.
    - Otherwise fetch Open-Meteo -> source='live', stale=False.
    - If upstream fails and cache exists -> source='cached', stale=(age > 3h).
    - If upstream fails and no cache exists -> source='unavailable', stale=False.
    """
    now_utc = now or datetime.now(timezone.utc)
    lock_key = WeatherCache._key(latitude, longitude)
    lock = _inflight_locks.setdefault(lock_key, asyncio.Lock())

    async with lock:
        cached = cache.get(latitude, longitude)
        if cached is not None and (now_utc - cached.fetched_at) < CACHE_TTL:
            return {
                **cached.payload,
                "source": "live",
                "fetched_at": cached.fetched_at.isoformat(),
                "stale": False,
            }

        try:
            fresh = await provider.fetch_forecast(latitude, longitude)
            is_fallback = bool(fresh.pop("_is_fallback", False))
            if not is_fallback:
                cache.set(latitude, longitude, fresh, now_utc)
            return {
                **fresh,
                "source": "live",
                "fetched_at": now_utc.isoformat(),
                "stale": False,
            }
        except Exception as exc:
            logger.warning("Weather fetch failed for (%s, %s): %s", latitude, longitude, exc)
            if cached is not None:
                age = now_utc - cached.fetched_at
                return {
                    **cached.payload,
                    "source": "cached",
                    "fetched_at": cached.fetched_at.isoformat(),
                    "stale": age > STALE_AGE,
                }
            short_reason = (
                "Weather provider rate-limited (429). Please retry shortly."
                if isinstance(exc, httpx.HTTPStatusError) and exc.response.status_code == 429
                else f"{type(exc).__name__}"
            )
            return {
                "timezone": None,
                "current": None,
                "hourly": [],
                "daily": [],
                "source": "unavailable",
                "unavailable_reason": short_reason,
                "fetched_at": now_utc.isoformat(),
                "stale": False,
            }


def evaluate_weather_alerts(weather: dict[str, Any], *, farm_id: str) -> list[dict[str, Any]]:
    """
    Evaluate prototype weather alert thresholds.
    NEVER creates alerts from stale, cached, or unavailable data.
    """
    if weather.get("source") != "live" or weather.get("stale") is True:
        return []

    current = weather.get("current") or {}
    hourly = weather.get("hourly") or []
    daily = weather.get("daily") or []

    alerts: list[dict[str, Any]] = []
    today_tag = (daily[0].get("date") if daily else None) or datetime.now(timezone.utc).strftime(
        "%Y-%m-%d"
    )

    temps = [
        t
        for t in [current.get("temperature_c"), *(h.get("temperature_c") for h in hourly[:24])]
        if isinstance(t, (int, float))
    ]
    if temps and min(temps) <= thresholds.LOW_TEMP_C:
        alerts.append(
            {
                "alert_key": f"{farm_id}:low_temp:{today_tag}",
                "alert_type": "low_temperature",
                "severity": "medium",
                "title": "Low Temperature Expected",
                "message": f"Temperature may drop to {min(temps):.1f}°C in the next 24 hours.",
            }
        )
    if temps and max(temps) >= thresholds.HIGH_TEMP_C:
        alerts.append(
            {
                "alert_key": f"{farm_id}:high_temp:{today_tag}",
                "alert_type": "high_temperature",
                "severity": "high",
                "title": "High Heat Expected",
                "message": f"Temperature may reach {max(temps):.1f}°C in the next 24 hours.",
            }
        )

    rain_24h = sum(
        h.get("precipitation_mm") or 0.0
        for h in hourly[:24]
        if isinstance(h.get("precipitation_mm"), (int, float))
    )
    if rain_24h >= thresholds.HEAVY_RAIN_MM:
        alerts.append(
            {
                "alert_key": f"{farm_id}:heavy_rain:{today_tag}",
                "alert_type": "heavy_rain",
                "severity": "high",
                "title": "Heavy Rain Expected",
                "message": f"Up to {rain_24h:.1f} mm rain forecast over the next 24 hours.",
            }
        )

    winds = [
        w
        for w in [current.get("wind_speed_kmh"), *(h.get("wind_speed_kmh") for h in hourly[:24])]
        if isinstance(w, (int, float))
    ]
    if winds and max(winds) >= thresholds.STRONG_WIND_KMH:
        alerts.append(
            {
                "alert_key": f"{farm_id}:strong_wind:{today_tag}",
                "alert_type": "strong_wind",
                "severity": "medium",
                "title": "Strong Wind Expected",
                "message": f"Winds may reach {max(winds):.1f} km/h in the next 24 hours.",
            }
        )

    humidity = current.get("humidity_pct")
    if isinstance(humidity, (int, float)) and humidity >= thresholds.HIGH_HUMIDITY_PCT:
        alerts.append(
            {
                "alert_key": f"{farm_id}:high_humidity:{today_tag}",
                "alert_type": "high_humidity",
                "severity": "low",
                "title": "High Humidity",
                "message": f"Current relative humidity is {humidity:.0f}%.",
            }
        )

    return alerts


def get_open_meteo_client() -> OpenMeteoClient:
    return OpenMeteoClient()


def get_weather_cache() -> WeatherCache:
    return _weather_cache
