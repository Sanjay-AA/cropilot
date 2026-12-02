from typing import Any

from fastapi import APIRouter, Depends, HTTPException, Query, status

from app import weather_thresholds as thresholds
from app.auth import AuthenticatedUser, get_current_user
from app.services.demo_service import build_demo_weather, table_name
from app.services.weather_service import (
    OpenMeteoClient,
    WeatherCache,
    evaluate_weather_alerts,
    get_open_meteo_client,
    get_weather_cache,
    get_weather_with_cache,
)
from app.supabase_client import SupabaseRestClient, get_supabase_client

router = APIRouter(prefix="/api/v1", tags=["weather"])


async def _resolve_user_farm(
    *,
    farm_id: str | None,
    user: AuthenticatedUser,
    db: SupabaseRestClient,
) -> dict[str, Any] | None:
    params: dict[str, str] = {"select": "*", "order": "created_at.desc", "limit": "1"}
    if farm_id:
        params["id"] = f"eq.{farm_id}"
    rows = await db.request(
        "GET",
        table_name(user, "farms"),
        access_token=user.access_token,
        params=params,
    )
    return rows[0] if rows else None


@router.get("/locations/search")
async def search_locations(
    q: str = Query(..., min_length=2, max_length=100),
    _user: AuthenticatedUser = Depends(get_current_user),
    provider: OpenMeteoClient = Depends(get_open_meteo_client),
) -> list[dict[str, Any]]:
    """Proxy Open-Meteo geocoding so the mobile app never calls it directly."""
    try:
        return await provider.geocode(q.strip())
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail={
                "code": "geocoding_failed",
                "message": "Unable to search locations right now. Please retry.",
            },
        ) from exc


@router.get("/weather")
async def get_weather(
    farm_id: str | None = Query(default=None),
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
    provider: OpenMeteoClient = Depends(get_open_meteo_client),
    cache: WeatherCache = Depends(get_weather_cache),
) -> dict[str, Any]:
    farm = await _resolve_user_farm(farm_id=farm_id, user=user, db=db)
    if farm is None:
        return {
            "has_farm": False,
            "has_coordinates": False,
            "source": "unavailable",
            "stale": False,
            "fetched_at": None,
            "current": None,
            "hourly": [],
            "daily": [],
        }

    lat = farm.get("latitude")
    lon = farm.get("longitude")
    if not isinstance(lat, (int, float)) or not isinstance(lon, (int, float)):
        return {
            "has_farm": True,
            "has_coordinates": False,
            "farm_id": farm.get("id"),
            "farm_name": farm.get("name"),
            "location": farm.get("location"),
            "source": "unavailable",
            "stale": False,
            "fetched_at": None,
            "current": None,
            "hourly": [],
            "daily": [],
        }

    if user.is_demo:
        weather = build_demo_weather(str(farm.get("scenario") or "normal"))
    else:
        weather = await get_weather_with_cache(
            latitude=float(lat),
            longitude=float(lon),
            provider=provider,
            cache=cache,
        )
    return {
        "has_farm": True,
        "has_coordinates": True,
        "farm_id": farm.get("id"),
        "farm_name": farm.get("name"),
        "location": farm.get("location"),
        **weather,
    }


@router.get("/weather/alerts")
async def get_weather_alerts(
    farm_id: str | None = Query(default=None),
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
    provider: OpenMeteoClient = Depends(get_open_meteo_client),
    cache: WeatherCache = Depends(get_weather_cache),
) -> dict[str, Any]:
    farm = await _resolve_user_farm(farm_id=farm_id, user=user, db=db)
    if farm is None:
        return {
            "source": "unavailable",
            "stale": False,
            "threshold_notice": thresholds.THRESHOLD_NOTICE,
            "alerts": [],
        }

    if user.is_demo:
        return {
            "source": "Demo",
            "stale": False,
            "fetched_at": None,
            "threshold_notice": thresholds.THRESHOLD_NOTICE,
            "alerts": [],
        }

    lat = farm.get("latitude")
    lon = farm.get("longitude")
    if not isinstance(lat, (int, float)) or not isinstance(lon, (int, float)):
        return {
            "source": "unavailable",
            "stale": False,
            "threshold_notice": thresholds.THRESHOLD_NOTICE,
            "alerts": [],
        }

    if user.is_demo:
        weather = build_demo_weather(str(farm.get("scenario") or "normal"))
    else:
        weather = await get_weather_with_cache(
            latitude=float(lat),
            longitude=float(lon),
            provider=provider,
            cache=cache,
        )
    raw_alerts = evaluate_weather_alerts(weather, farm_id=str(farm.get("id", "")))

    dismissed_rows = await db.request(
        "GET",
        "weather_alert_dismissals",
        access_token=user.access_token,
        params={"select": "alert_key"},
    )
    dismissed_keys = {
        row.get("alert_key") for row in dismissed_rows if isinstance(row.get("alert_key"), str)
    }

    active_alerts = [a for a in raw_alerts if a["alert_key"] not in dismissed_keys]
    return {
        "source": weather.get("source"),
        "stale": weather.get("stale", False),
        "fetched_at": weather.get("fetched_at"),
        "threshold_notice": thresholds.THRESHOLD_NOTICE,
        "alerts": active_alerts,
    }


@router.post("/weather/alerts/{alert_key}/dismiss", status_code=status.HTTP_200_OK)
async def dismiss_weather_alert(
    alert_key: str,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict[str, str]:
    await db.request(
        "POST",
        "weather_alert_dismissals",
        access_token=user.access_token,
        json_body={"user_id": user.user_id, "alert_key": alert_key},
        prefer="resolution=ignore-duplicates,return=representation",
    )
    return {"status": "dismissed", "alert_key": alert_key}
