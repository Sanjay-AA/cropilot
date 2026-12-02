"""Demo mode isolation, deterministic scenarios, and idempotent demo seeding."""

from __future__ import annotations

import uuid
from datetime import datetime, timedelta, timezone
from typing import Any

import httpx
from fastapi import HTTPException, status

from app.auth import AuthenticatedUser
from app.config import Settings
from app.supabase_client import SupabaseRestClient

DEMO_SCENARIOS = ("dry_spell", "rainy_week", "normal")

DEMO_BANNER_TEXT = "DEMO MODE. Simulated data, not real sensors"


def table_name(user: AuthenticatedUser, base_table: str) -> str:
    """Route demo users exclusively to isolated `demo_*` tables."""
    return f"demo_{base_table}" if user.is_demo else base_table


async def sign_in_demo_user(settings: Settings) -> tuple[str, str, str]:
    """
    Authenticate the dedicated Supabase demo user on the backend only.
    The demo password never leaves the backend environment.
    """
    email = settings.demo_user_email.strip()
    password = settings.demo_user_password.strip()
    base_url = settings.supabase_url.strip().rstrip("/")
    anon_key = settings.supabase_anon_key.strip()

    if not email or not password or not base_url or not anon_key:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail={
                "code": "demo_not_configured",
                "message": (
                    "Demo mode is not configured on the server. "
                    "Set DEMO_USER_EMAIL, DEMO_USER_PASSWORD, SUPABASE_URL, and SUPABASE_ANON_KEY."
                ),
            },
        )

    url = f"{base_url}/auth/v1/token?grant_type=password"
    try:
        async with httpx.AsyncClient(timeout=12.0) as client:
            resp = await client.post(
                url,
                headers={"apikey": anon_key, "Content-Type": "application/json"},
                json={"email": email, "password": password},
            )
    except httpx.TimeoutException as exc:
        raise HTTPException(
            status_code=status.HTTP_504_GATEWAY_TIMEOUT,
            detail={"code": "demo_auth_timeout", "message": "Demo sign-in timed out."},
        ) from exc
    except httpx.RequestError as exc:
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail={"code": "demo_auth_unreachable", "message": "Could not reach auth service."},
        ) from exc

    if resp.status_code >= 400:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail={
                "code": "demo_user_unavailable",
                "message": "Demo account is not seeded yet. Run backend/scripts/seed_demo.py.",
            },
        )

    data = resp.json()
    access_token = data.get("access_token")
    user_obj = data.get("user") if isinstance(data.get("user"), dict) else {}
    user_id = user_obj.get("id")
    if not isinstance(access_token, str) or not access_token or not user_id:
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail={"code": "demo_auth_invalid", "message": "Invalid demo auth response."},
        )
    return access_token, str(user_id), email


def build_demo_weather(scenario: str, now: datetime | None = None) -> dict[str, Any]:
    """Return deterministic offline weather & soil series for the selected demo scenario."""
    scen = scenario if scenario in DEMO_SCENARIOS else "normal"
    ist = timezone(timedelta(hours=5, minutes=30))
    now_ist = (now or datetime.now(timezone.utc)).astimezone(ist)
    today = now_ist.date()

    if scen == "dry_spell":
        temp_c, humidity, rain_now, wind, cloud, aqi = 35.5, 32.0, 0.0, 14.0, 10.0, 68.0
        cond, soil_m, soil_t, et0, past_rain = "Clear Sky", 14.8, 29.5, 7.8, 0.0
        moisture_series = [21.5, 20.1, 18.8, 17.5, 16.4, 15.5, 14.8]
        daily_rain = [0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.0]
    elif scen == "rainy_week":
        temp_c, humidity, rain_now, wind, cloud, aqi = 25.0, 86.0, 6.2, 18.0, 88.0, 34.0
        cond, soil_m, soil_t, et0, past_rain = "Rain", 41.2, 22.5, 2.9, 34.0
        moisture_series = [33.5, 35.0, 36.8, 38.2, 39.5, 40.4, 41.2]
        daily_rain = [14.5, 18.0, 11.2, 9.5, 6.0, 4.5, 8.0]
    else:
        temp_c, humidity, rain_now, wind, cloud, aqi = 29.5, 60.0, 0.0, 11.0, 28.0, 52.0
        cond, soil_m, soil_t, et0, past_rain = "Partly Cloudy", 24.5, 25.0, 5.4, 2.0
        moisture_series = [26.8, 26.2, 25.9, 25.4, 25.0, 24.8, 24.5]
        daily_rain = [0.0, 1.2, 0.0, 3.5, 0.0, 0.0, 2.0]

    hourly = []
    for h in range(24):
        ts = (now_ist.replace(minute=0, second=0, microsecond=0) + timedelta(hours=h)).isoformat()
        hourly.append(
            {
                "time": ts,
                "temperature_c": round(temp_c - (2.0 if h < 6 or h > 19 else 0.0), 1),
                "precipitation_probability_pct": (
                    80.0
                    if scen == "rainy_week"
                    else (5.0 if scen == "dry_spell" else 20.0)
                ),
                "precipitation_mm": round(rain_now / 3.0, 1) if scen == "rainy_week" else 0.0,
                "wind_speed_kmh": wind,
                "condition": cond,
            }
        )

    daily = []
    for i in range(7):
        d_str = (today + timedelta(days=i)).isoformat()
        daily.append(
            {
                "date": d_str,
                "temp_max_c": round(temp_c + 2.0, 1),
                "temp_min_c": round(temp_c - 7.5, 1),
                "precipitation_sum_mm": daily_rain[i],
                "precipitation_probability_pct": (
                    85.0
                    if scen == "rainy_week"
                    else (5.0 if scen == "dry_spell" else 25.0)
                ),
                "wind_speed_max_kmh": round(wind + 3.0, 1),
                "et0_mm": et0,
                "condition": cond,
            }
        )

    soil_moisture_trend = [
        {"date": (today - timedelta(days=6 - i)).isoformat(), "moisture_pct": moisture_series[i]}
        for i in range(7)
    ]

    return {
        "has_coordinates": True,
        "timezone": "Asia/Kolkata",
        "source": "Demo",
        "fetched_at": now_ist.isoformat(),
        "stale": False,
        "scenario": scen,
        "current": {
            "temperature_c": temp_c,
            "humidity_pct": humidity,
            "precipitation_mm": rain_now,
            "wind_speed_kmh": wind,
            "cloud_cover_pct": cloud,
            "air_quality_index": aqi,
            "is_day": 6 <= now_ist.hour < 18,
            "condition": cond,
            "observed_at": now_ist.isoformat(),
            "soil_moisture_pct": soil_m,
            "soil_temperature_c": soil_t,
            "et0_today_mm": et0,
        },
        "hourly": hourly,
        "daily": daily,
        "past_3_days_rain_mm": past_rain,
        "soil_moisture_trend": soil_moisture_trend,
    }


def build_demo_seed_data(user_id: str, now: datetime | None = None) -> dict[str, Any]:
    """Create deterministic seed rows for Erode Demo Farm (3 plots, 14d logs, 2 scans)."""
    now_utc = now or datetime.now(timezone.utc)
    today = now_utc.date()

    farm_id = str(uuid.uuid5(uuid.NAMESPACE_DNS, f"cropilot-demo-farm-{user_id}"))
    plot_tomato = str(uuid.uuid5(uuid.NAMESPACE_DNS, f"cropilot-demo-plot-tomato-{user_id}"))
    plot_maize = str(uuid.uuid5(uuid.NAMESPACE_DNS, f"cropilot-demo-plot-maize-{user_id}"))
    plot_rice = str(uuid.uuid5(uuid.NAMESPACE_DNS, f"cropilot-demo-plot-rice-{user_id}"))

    farm = {
        "id": farm_id,
        "user_id": user_id,
        "name": "Erode Demo Farm",
        "location": "Erode, Tamil Nadu, India",
        "latitude": 11.3428,
        "longitude": 77.72741,
        "total_area": 6.5,
        "area_unit": "acres",
        "farm_type": "Mixed Irrigated",
        "scenario": "normal",
    }

    plots = [
        {
            "id": plot_tomato,
            "user_id": user_id,
            "farm_id": farm_id,
            "name": "Plot A · Tomato",
            "crop": "Tomato",
            "area": 2.0,
            "area_unit": "acres",
            "growth_stage": "flowering",
            "sowing_date": (today - timedelta(days=45)).isoformat(),
        },
        {
            "id": plot_maize,
            "user_id": user_id,
            "farm_id": farm_id,
            "name": "Plot B · Maize",
            "crop": "Maize",
            "area": 2.5,
            "area_unit": "acres",
            "growth_stage": "vegetative",
            "sowing_date": (today - timedelta(days=30)).isoformat(),
        },
        {
            "id": plot_rice,
            "user_id": user_id,
            "farm_id": farm_id,
            "name": "Plot C · Rice",
            "crop": "Rice",
            "area": 2.0,
            "area_unit": "acres",
            "growth_stage": "grain_filling",
            "sowing_date": (today - timedelta(days=70)).isoformat(),
        },
    ]

    settings_row = {
        "user_id": user_id,
        "farm_id": farm_id,
        "plot_id": None,
        "soil_type": "loam",
        "irrigation_method": "drip",
        "flow_rate_lpm": 12.0,
    }

    logs = []
    plot_cycle = [
        (plot_tomato, "drip", 240.0, 20.0),
        (plot_maize, "drip", 300.0, 25.0),
        (plot_rice, "flood", 480.0, 40.0),
    ]
    for day_offset in range(14):
        pid, method, litres, minutes = plot_cycle[day_offset % 3]
        ts = (now_utc - timedelta(days=day_offset)).replace(
            hour=6, minute=30, second=0, microsecond=0
        )
        logs.append(
            {
                "user_id": user_id,
                "farm_id": farm_id,
                "plot_id": pid,
                "irrigated_at": ts.isoformat(),
                "litres": litres,
                "minutes": minutes,
                "method": method,
                "note": "Demo scheduled irrigation",
            }
        )

    reminders = [
        {
            "user_id": user_id,
            "farm_id": farm_id,
            "plot_id": plot_tomato,
            "title": "Morning drip check (Tomato)",
            "scheduled_time": "06:30",
            "days_of_week": "Mon, Wed, Fri",
            "enabled": True,
        },
        {
            "user_id": user_id,
            "farm_id": farm_id,
            "plot_id": plot_rice,
            "title": "Evening bund water level check (Rice)",
            "scheduled_time": "17:30",
            "days_of_week": "Daily",
            "enabled": True,
        },
    ]

    scans = [
        {
            "id": str(uuid.uuid5(uuid.NAMESPACE_DNS, f"cropilot-demo-scan-1-{user_id}")),
            "user_id": user_id,
            "crop": "Tomato",
            "image_path": None,
            "is_plant_leaf": True,
            "image_quality": "good",
            "visible_symptoms": [
                "Dark concentric ring spots on older lower leaves",
                "Mild yellowing halo around leaf lesions",
            ],
            "possible_issues": [
                "Early blight-like fungal spotting (AI-suggested, not a confirmed diagnosis)",
            ],
            "general_care_tips": [
                "Avoid overhead watering in the evening to reduce leaf wetness",
                "Remove heavily affected lower leaves away from the plot",
            ],
            "see_expert": True,
            "see_expert_reason": (
                "Visit your local Krishi Vigyan Kendra (KVK) or agriculture officer "
                "for confirmed diagnosis."
            ),
            "source_label": "demo",
            "is_demo": True,
            "created_at": (now_utc - timedelta(days=1)).isoformat(),
        },
        {
            "id": str(uuid.uuid5(uuid.NAMESPACE_DNS, f"cropilot-demo-scan-2-{user_id}")),
            "user_id": user_id,
            "crop": "Rice",
            "image_path": None,
            "is_plant_leaf": True,
            "image_quality": "good",
            "visible_symptoms": [
                "Small oval brown spots scattered on mid-canopy leaf blades",
            ],
            "possible_issues": [
                "Brown spot-like stress or nutrient imbalance "
                "(AI-suggested, not a confirmed diagnosis)",
            ],
            "general_care_tips": [
                "Maintain balanced field drainage and monitor spread across neighbouring hills",
            ],
            "see_expert": False,
            "see_expert_reason": None,
            "source_label": "demo",
            "is_demo": True,
            "created_at": (now_utc - timedelta(days=4)).isoformat(),
        },
    ]

    return {
        "farm": farm,
        "plots": plots,
        "settings": settings_row,
        "logs": logs,
        "reminders": reminders,
        "scans": scans,
    }


async def reset_and_seed_demo(
    db: SupabaseRestClient,
    *,
    user_id: str,
    access_token: str,
) -> dict[str, Any]:
    """Delete all demo_* rows for the demo user and re-insert clean seed data."""
    for tbl in (
        "demo_chat_messages",
        "demo_scans",
        "demo_irrigation_reminders",
        "demo_irrigation_logs",
        "demo_irrigation_settings",
        "demo_plots",
        "demo_farms",
    ):
        await db.request(
            "DELETE",
            tbl,
            access_token=access_token,
            params={"user_id": f"eq.{user_id}"},
        )

    seed = build_demo_seed_data(user_id)
    await db.request(
        "POST",
        "demo_farms",
        access_token=access_token,
        json_body=seed["farm"],
        prefer="return=representation",
    )
    for plot in seed["plots"]:
        await db.request(
            "POST",
            "demo_plots",
            access_token=access_token,
            json_body=plot,
        )
    await db.request(
        "POST",
        "demo_irrigation_settings",
        access_token=access_token,
        json_body=seed["settings"],
    )
    for log_row in seed["logs"]:
        await db.request(
            "POST",
            "demo_irrigation_logs",
            access_token=access_token,
            json_body=log_row,
        )
    for rem in seed["reminders"]:
        await db.request(
            "POST",
            "demo_irrigation_reminders",
            access_token=access_token,
            json_body=rem,
        )
    for scan in seed["scans"]:
        await db.request(
            "POST",
            "demo_scans",
            access_token=access_token,
            json_body=scan,
        )
    return seed
