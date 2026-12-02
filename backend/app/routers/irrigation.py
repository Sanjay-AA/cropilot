from datetime import datetime, timedelta, timezone
from typing import Any, Literal

from fastapi import APIRouter, Depends, HTTPException, Query, Response, status
from pydantic import BaseModel, Field

from app import irrigation_defaults as defaults
from app.auth import AuthenticatedUser, get_current_user
from app.services.demo_service import build_demo_weather, table_name
from app.services.irrigation_engine import compute_plot_recommendation
from app.services.weather_service import (
    OpenMeteoClient,
    WeatherCache,
    get_open_meteo_client,
    get_weather_cache,
    get_weather_with_cache,
)
from app.supabase_client import SupabaseRestClient, get_supabase_client

router = APIRouter(prefix="/api/v1/irrigation", tags=["irrigation"])


class IrrigationLogCreate(BaseModel):
    farm_id: str = Field(min_length=1)
    plot_id: str | None = None
    irrigated_at: datetime | None = None
    litres: float | None = Field(default=None, ge=0)
    minutes: float | None = Field(default=None, ge=0)
    method: str | None = Field(default=None, max_length=40)
    note: str | None = Field(default=None, max_length=300)


class IrrigationLogUpdate(BaseModel):
    plot_id: str | None = None
    irrigated_at: datetime | None = None
    litres: float | None = Field(default=None, ge=0)
    minutes: float | None = Field(default=None, ge=0)
    method: str | None = Field(default=None, max_length=40)
    note: str | None = Field(default=None, max_length=300)


class IrrigationSettingsUpsert(BaseModel):
    farm_id: str = Field(min_length=1)
    plot_id: str | None = None
    soil_type: Literal["sand", "loam", "clay"] = "loam"
    irrigation_method: Literal["drip", "sprinkler", "flood", "none"] = "drip"
    flow_rate_lpm: float | None = Field(default=None, gt=0)


class IrrigationReminderCreate(BaseModel):
    farm_id: str = Field(min_length=1)
    plot_id: str | None = None
    title: str = Field(min_length=1, max_length=120)
    scheduled_time: str = Field(min_length=1, max_length=20)
    days_of_week: str = Field(default="Daily", max_length=60)
    enabled: bool = True


class IrrigationReminderUpdate(BaseModel):
    title: str | None = Field(default=None, min_length=1, max_length=120)
    scheduled_time: str | None = Field(default=None, min_length=1, max_length=20)
    days_of_week: str | None = Field(default=None, max_length=60)
    enabled: bool | None = None


def compute_log_totals(
    logs: list[dict[str, Any]], *, now: datetime | None = None
) -> dict[str, Any]:
    """Compute today and 7-day water totals strictly from farmer-entered logs."""
    if not logs:
        return {
            "has_logs": False,
            "water_today_litres": None,
            "water_week_litres": None,
            "last_irrigation": None,
            "daily_totals": [],
            "source": "your log",
        }

    now_utc = now or datetime.now(timezone.utc)
    today_str = now_utc.strftime("%Y-%m-%d")
    week_ago = now_utc - timedelta(days=7)

    today_sum = 0.0
    today_has_litres = False
    week_sum = 0.0
    week_has_litres = False
    daily_map: dict[str, float] = {}

    for row in logs:
        raw_ts = str(row.get("irrigated_at") or "")
        date_part = raw_ts[:10] if len(raw_ts) >= 10 else ""
        litres = row.get("litres")
        litres_val = float(litres) if isinstance(litres, (int, float)) else None

        try:
            parsed = datetime.fromisoformat(raw_ts.replace("Z", "+00:00"))
            if parsed.tzinfo is None:
                parsed = parsed.replace(tzinfo=timezone.utc)
        except Exception:
            parsed = None

        if date_part == today_str and litres_val is not None:
            today_sum += litres_val
            today_has_litres = True

        if parsed is not None and parsed >= week_ago and litres_val is not None:
            week_sum += litres_val
            week_has_litres = True
            daily_map[date_part] = daily_map.get(date_part, 0.0) + litres_val

    daily_totals = [
        {"date": d, "litres": round(v, 1)} for d, v in sorted(daily_map.items())
    ]

    return {
        "has_logs": True,
        "water_today_litres": round(today_sum, 1) if today_has_litres else None,
        "water_week_litres": round(week_sum, 1) if week_has_litres else None,
        "last_irrigation": logs[0],
        "daily_totals": daily_totals,
        "source": "your log",
    }


async def _resolve_farm(
    *, farm_id: str | None, user: AuthenticatedUser, db: SupabaseRestClient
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


@router.get("/overview")
async def get_irrigation_overview(
    farm_id: str | None = Query(default=None),
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
    provider: OpenMeteoClient = Depends(get_open_meteo_client),
    cache: WeatherCache = Depends(get_weather_cache),
) -> dict[str, Any]:
    farm = await _resolve_farm(farm_id=farm_id, user=user, db=db)
    if farm is None:
        return {
            "has_farm": False,
            "has_coordinates": False,
            "weather_source": "unavailable",
            "stale": False,
            "soil_source": "unavailable",
            "defaults_notice": defaults.DEFAULTS_NOTICE,
            "plots": [],
            "recommendations": [],
            "moisture_trend": [],
            "log_summary": compute_log_totals([]),
        }

    fid = str(farm["id"])
    plots = await db.request(
        "GET",
        table_name(user, "plots"),
        access_token=user.access_token,
        params={"farm_id": f"eq.{fid}", "select": "*", "order": "created_at.asc"},
    )
    settings_rows = await db.request(
        "GET",
        table_name(user, "irrigation_settings"),
        access_token=user.access_token,
        params={"farm_id": f"eq.{fid}", "select": "*"},
    )
    logs = await db.request(
        "GET",
        table_name(user, "irrigation_logs"),
        access_token=user.access_token,
        params={"farm_id": f"eq.{fid}", "select": "*", "order": "irrigated_at.desc", "limit": "50"},
    )

    farm_setting = next((s for s in settings_rows if s.get("plot_id") is None), None)
    plot_settings_map = {
        s["plot_id"]: s for s in settings_rows if isinstance(s.get("plot_id"), str)
    }

    lat = farm.get("latitude")
    lon = farm.get("longitude")
    has_coords = isinstance(lat, (int, float)) and isinstance(lon, (int, float))

    if user.is_demo:
        weather = build_demo_weather(str(farm.get("scenario") or "normal"))
    elif has_coords:
        weather = await get_weather_with_cache(
            latitude=float(lat),
            longitude=float(lon),
            provider=provider,
            cache=cache,
        )
        weather["has_coordinates"] = True
    else:
        weather = {
            "has_coordinates": False,
            "source": "unavailable",
            "stale": False,
            "fetched_at": None,
            "current": None,
            "daily": [],
            "soil_moisture_trend": [],
        }

    current = weather.get("current") or {}
    if user.is_demo:
        soil_source = "Demo"
    else:
        soil_source = (
            "model estimate"
            if (
                weather.get("source") != "unavailable"
                and current.get("soil_moisture_pct") is not None
            )
            else "unavailable"
        )

    recommendations = []
    if plots:
        for plot in plots:
            p_setting = plot_settings_map.get(plot.get("id")) or farm_setting or {}
            soil_type = str(p_setting.get("soil_type") or "loam")
            rec = compute_plot_recommendation(plot=plot, soil_type=soil_type, weather=weather)
            if user.is_demo and rec.get("status") != "insufficient_data":
                rec["source"] = "Demo"
            recommendations.append(rec)
    else:
        rec = compute_plot_recommendation(plot=None, soil_type="loam", weather=weather)
        if user.is_demo and rec.get("status") != "insufficient_data":
            rec["source"] = "Demo"
        recommendations.append(rec)

    log_summary = compute_log_totals(logs)
    if user.is_demo:
        log_summary["source"] = "Demo"

    return {
        "has_farm": True,
        "has_coordinates": has_coords,
        "farm": farm,
        "plots": plots,
        "weather_source": weather.get("source"),
        "fetched_at": weather.get("fetched_at"),
        "stale": weather.get("stale", False),
        "soil_moisture_pct": current.get("soil_moisture_pct"),
        "soil_temperature_c": current.get("soil_temperature_c"),
        "et0_today_mm": current.get("et0_today_mm"),
        "soil_source": soil_source,
        "moisture_trend": weather.get("soil_moisture_trend") or [],
        "recommendations": recommendations,
        "log_summary": log_summary,
        "defaults_notice": defaults.DEFAULTS_NOTICE,
    }


@router.get("/logs")
async def list_irrigation_logs(
    farm_id: str | None = Query(default=None),
    plot_id: str | None = Query(default=None),
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict[str, Any]:
    params: dict[str, str] = {"select": "*", "order": "irrigated_at.desc", "limit": "50"}
    if farm_id:
        params["farm_id"] = f"eq.{farm_id}"
    if plot_id:
        params["plot_id"] = f"eq.{plot_id}"
    logs = await db.request(
        "GET", table_name(user, "irrigation_logs"), access_token=user.access_token, params=params
    )
    return {"logs": logs, "summary": compute_log_totals(logs)}


@router.post("/logs", status_code=status.HTTP_201_CREATED)
async def create_irrigation_log(
    payload: IrrigationLogCreate,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict[str, Any]:
    litres = payload.litres
    converted_from_flow_rate = False

    if litres is None and payload.minutes is not None:
        settings_rows = await db.request(
            "GET",
            table_name(user, "irrigation_settings"),
            access_token=user.access_token,
            params={"farm_id": f"eq.{payload.farm_id}", "select": "*"},
        )
        matched = next(
            (s for s in settings_rows if payload.plot_id and s.get("plot_id") == payload.plot_id),
            None,
        ) or next((s for s in settings_rows if s.get("plot_id") is None), None)
        flow_rate = matched.get("flow_rate_lpm") if matched else None
        if isinstance(flow_rate, (int, float)) and flow_rate > 0:
            litres = round(payload.minutes * float(flow_rate), 1)
            converted_from_flow_rate = True

    body: dict[str, Any] = {
        "user_id": user.user_id,
        "farm_id": payload.farm_id,
        "irrigated_at": (payload.irrigated_at or datetime.now(timezone.utc)).isoformat(),
    }
    if payload.plot_id:
        body["plot_id"] = payload.plot_id
    if litres is not None:
        body["litres"] = litres
    if payload.minutes is not None:
        body["minutes"] = payload.minutes
    if payload.method:
        body["method"] = payload.method
    if payload.note:
        body["note"] = payload.note

    rows = await db.request(
        "POST",
        table_name(user, "irrigation_logs"),
        access_token=user.access_token,
        json_body=body,
        prefer="return=representation",
    )
    row = rows[0] if rows else body
    return {
        **row,
        "source": "your log",
        "converted_from_flow_rate": converted_from_flow_rate,
    }


@router.patch("/logs/{log_id}")
async def update_irrigation_log(
    log_id: str,
    payload: IrrigationLogUpdate,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict[str, Any]:
    body = payload.model_dump(mode="json", exclude_none=True)
    if not body:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={"code": "empty_update", "message": "No fields provided to update."},
        )
    rows = await db.request(
        "PATCH",
        table_name(user, "irrigation_logs"),
        access_token=user.access_token,
        params={"id": f"eq.{log_id}", "select": "*"},
        json_body=body,
        prefer="return=representation",
    )
    if not rows:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={"code": "log_not_found", "message": "Irrigation log not found."},
        )
    return rows[0]


@router.delete("/logs/{log_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_irrigation_log(
    log_id: str,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> Response:
    rows = await db.request(
        "DELETE",
        table_name(user, "irrigation_logs"),
        access_token=user.access_token,
        params={"id": f"eq.{log_id}", "select": "id"},
        prefer="return=representation",
    )
    if not rows:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={"code": "log_not_found", "message": "Irrigation log not found."},
        )
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.get("/settings")
async def get_irrigation_settings(
    farm_id: str = Query(..., min_length=1),
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> list[dict[str, Any]]:
    return await db.request(
        "GET",
        table_name(user, "irrigation_settings"),
        access_token=user.access_token,
        params={"farm_id": f"eq.{farm_id}", "select": "*"},
    )


@router.put("/settings")
async def upsert_irrigation_settings(
    payload: IrrigationSettingsUpsert,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict[str, Any]:
    existing_params: dict[str, str] = {"farm_id": f"eq.{payload.farm_id}", "select": "*"}
    if payload.plot_id:
        existing_params["plot_id"] = f"eq.{payload.plot_id}"
    else:
        existing_params["plot_id"] = "is.null"

    existing = await db.request(
        "GET",
        table_name(user, "irrigation_settings"),
        access_token=user.access_token,
        params=existing_params,
    )
    body: dict[str, Any] = {
        "user_id": user.user_id,
        "farm_id": payload.farm_id,
        "plot_id": payload.plot_id,
        "soil_type": payload.soil_type,
        "irrigation_method": payload.irrigation_method,
        "flow_rate_lpm": payload.flow_rate_lpm,
        "updated_at": datetime.now(timezone.utc).isoformat(),
    }
    if existing:
        rows = await db.request(
            "PATCH",
            table_name(user, "irrigation_settings"),
            access_token=user.access_token,
            params={"id": f"eq.{existing[0]['id']}", "select": "*"},
            json_body=body,
            prefer="return=representation",
        )
    else:
        rows = await db.request(
            "POST",
            table_name(user, "irrigation_settings"),
            access_token=user.access_token,
            json_body=body,
            prefer="return=representation",
        )
    return rows[0] if rows else body


@router.get("/reminders")
async def list_irrigation_reminders(
    farm_id: str = Query(..., min_length=1),
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> list[dict[str, Any]]:
    return await db.request(
        "GET",
        table_name(user, "irrigation_reminders"),
        access_token=user.access_token,
        params={"farm_id": f"eq.{farm_id}", "select": "*", "order": "created_at.desc"},
    )


@router.post("/reminders", status_code=status.HTTP_201_CREATED)
async def create_irrigation_reminder(
    payload: IrrigationReminderCreate,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict[str, Any]:
    body = {
        "user_id": user.user_id,
        "farm_id": payload.farm_id,
        "plot_id": payload.plot_id,
        "title": payload.title.strip(),
        "scheduled_time": payload.scheduled_time.strip(),
        "days_of_week": payload.days_of_week.strip(),
        "enabled": payload.enabled,
    }
    rows = await db.request(
        "POST",
        table_name(user, "irrigation_reminders"),
        access_token=user.access_token,
        json_body=body,
        prefer="return=representation",
    )
    return rows[0] if rows else body


@router.patch("/reminders/{reminder_id}")
async def update_irrigation_reminder(
    reminder_id: str,
    payload: IrrigationReminderUpdate,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict[str, Any]:
    body = payload.model_dump(exclude_none=True)
    rows = await db.request(
        "PATCH",
        table_name(user, "irrigation_reminders"),
        access_token=user.access_token,
        params={"id": f"eq.{reminder_id}", "select": "*"},
        json_body=body,
        prefer="return=representation",
    )
    if not rows:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={"code": "reminder_not_found", "message": "Reminder not found."},
        )
    return rows[0]


@router.delete("/reminders/{reminder_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_irrigation_reminder(
    reminder_id: str,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> Response:
    rows = await db.request(
        "DELETE",
        table_name(user, "irrigation_reminders"),
        access_token=user.access_token,
        params={"id": f"eq.{reminder_id}", "select": "id"},
        prefer="return=representation",
    )
    if not rows:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={"code": "reminder_not_found", "message": "Reminder not found."},
        )
    return Response(status_code=status.HTTP_204_NO_CONTENT)
