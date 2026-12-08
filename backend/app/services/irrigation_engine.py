"""Daily water-balance irrigation recommendation engine (prototype)."""

from __future__ import annotations

from typing import Any

from app import irrigation_defaults as defaults


def compute_plot_recommendation(
    *,
    plot: dict[str, Any] | None,
    soil_type: str,
    weather: dict[str, Any],
) -> dict[str, Any]:
    """
    Compute a daily water-balance recommendation for one plot.

    Never produces a recommendation from stale or unavailable weather.
    Never outputs an exact hour like "in 2 hours".
    """
    missing: list[str] = []

    if not plot or not str(plot.get("crop") or "").strip():
        missing.append("crop")

    if weather.get("has_coordinates") is False:
        missing.append("farm_coordinates")

    source = weather.get("source")
    stale = weather.get("stale") is True
    if source == "unavailable":
        missing.append("weather_data")
    elif stale:
        missing.append("fresh_weather_data")

    current = weather.get("current") or {}
    daily = weather.get("daily") or []
    et0_today = current.get("et0_today_mm")
    if et0_today is None and daily:
        et0_today = daily[0].get("et0_mm")

    if et0_today is None and "weather_data" not in missing:
        missing.append("et0_evapotranspiration")

    if missing:
        return {
            "plot_id": plot.get("id") if plot else None,
            "plot_name": plot.get("name") if plot else None,
            "crop": plot.get("crop") if plot else None,
            "status": "insufficient_data",
            "depth_range_mm": None,
            "reason": f"Missing required inputs: {', '.join(missing)}.",
            "reason_code": "irr_missing_inputs",
            "reason_params": {"missing": ", ".join(missing)},
            "missing_inputs": missing,
            "source": "unavailable",
            "defaults_notice": defaults.DEFAULTS_NOTICE,
        }

    crop = str(plot["crop"]).strip()
    stage = str(plot.get("growth_stage") or "vegetative").strip().lower()
    kc = defaults.STAGE_KC.get(stage, 0.85) * defaults.CROP_MULTIPLIER.get(crop.lower(), 1.0)
    soil_factor = defaults.SOIL_RETENTION_FACTOR.get(soil_type.lower(), 1.0)

    crop_need_mm = float(et0_today) * kc
    past_rain_mm = float(weather.get("past_3_days_rain_mm") or 0.0)
    forecast_rain_mm = float(daily[0].get("precipitation_sum_mm") or 0.0) if daily else 0.0
    effective_rain_mm = (past_rain_mm * 0.4) + (forecast_rain_mm * 0.7)

    net_deficit_mm = max(0.0, (crop_need_mm - effective_rain_mm) * soil_factor)

    if net_deficit_mm <= 2.0:
        return {
            "plot_id": plot.get("id"),
            "plot_name": plot.get("name"),
            "crop": crop,
            "status": "not_needed",
            "depth_range_mm": None,
            "reason": (
                f"Recent/forecast rain ({effective_rain_mm:.1f} mm effective) "
                f"covers today's {crop} water need ({crop_need_mm:.1f} mm)."
            ),
            "reason_code": "irr_rain_covers_need",
            "reason_params": {
                "rain_mm": round(effective_rain_mm, 1),
                "crop": crop,
                "need_mm": round(crop_need_mm, 1),
            },
            "missing_inputs": [],
            "source": "model estimate",
            "defaults_notice": defaults.DEFAULTS_NOTICE,
        }

    low_mm = max(2, round(net_deficit_mm * 0.85))
    high_mm = max(low_mm + 2, round(net_deficit_mm * 1.15))

    if net_deficit_mm <= 6.0:
        status_val = "within_24h"
        reason_code = "irr_moderate_deficit"
        reason_params: dict[str, Any] = {"crop": crop, "stage": stage}
        reason = (
            f"Moderate water deficit for {crop} ({stage}); "
            f"plan irrigation within 24 hours."
        )
    else:
        status_val = "today"
        reason_code = "irr_today_deficit"
        reason_params = {
            "et0_mm": round(float(et0_today), 1),
            "crop": crop,
            "stage": stage,
        }
        reason = (
            f"Modelled ET0 ({float(et0_today):.1f} mm) exceeds effective rain; "
            f"irrigate {crop} ({stage}) today."
        )

    return {
        "plot_id": plot.get("id"),
        "plot_name": plot.get("name"),
        "crop": crop,
        "status": status_val,
        "depth_range_mm": f"{low_mm}–{high_mm} mm",
        "reason": reason,
        "reason_code": reason_code,
        "reason_params": reason_params,
        "missing_inputs": [],
        "source": "model estimate",
        "defaults_notice": defaults.DEFAULTS_NOTICE,
    }
