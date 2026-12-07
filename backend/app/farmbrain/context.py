"""Rich, compact context builder for FarmBrain agronomy advisor."""

from __future__ import annotations

import logging
from datetime import date, datetime
from typing import Any

logger = logging.getLogger("cropilot.farmbrain")

MAX_CONTEXT_CHARS = 8500


def _cap_list(items: Any, limit: int) -> str:
    if not isinstance(items, list) or not items:
        return "none"
    cleaned = [str(x).strip() for x in items if str(x).strip()]
    if not cleaned:
        return "none"
    if len(cleaned) <= limit:
        return "; ".join(cleaned)
    return "; ".join(cleaned[:limit]) + f" (+{len(cleaned) - limit} more)"


def _parse_date(value: Any) -> date | None:
    if isinstance(value, date) and not isinstance(value, datetime):
        return value
    if isinstance(value, datetime):
        return value.date()
    if not isinstance(value, str) or not value.strip():
        return None
    raw = value.strip()[:10]
    try:
        return date.fromisoformat(raw)
    except ValueError:
        return None


def compute_days_after_sowing(sowing_date: Any, *, today: date | None = None) -> int | None:
    """Compute non-negative days after sowing (DAS) from a sowing_date string/date."""
    parsed = _parse_date(sowing_date)
    if parsed is None:
        return None
    ref = today or date.today()
    delta = (ref - parsed).days
    return delta if delta >= 0 else None


def build_farm_context(
    farms: list[dict[str, Any]],
    plots: list[dict[str, Any]],
    *,
    today: date | None = None,
) -> str:
    """Build labelled FARM and PLOTS sections with computed days_after_sowing."""
    if not farms:
        return (
            "FARM:\n- No registered farm yet.\n\n"
            "PLOTS:\n- No plots registered yet."
        )

    farm = farms[0]
    farm_name = farm.get("name") or "Unnamed Farm"
    location = farm.get("location") or "Location not set"
    area = farm.get("total_area")
    unit = farm.get("area_unit") or "acres"
    area_str = f"{area} {unit}" if area is not None else "Area not set"
    farm_type = farm.get("farm_type")
    type_str = f", type={farm_type}" if farm_type else ""

    farm_lines = [
        "FARM:",
        f"- name={farm_name}, location={location}, total_area={area_str}{type_str}",
    ]

    plot_lines = ["PLOTS:"]
    if not plots:
        plot_lines.append("- No plots added yet.")
    else:
        for p in plots[:10]:
            p_name = p.get("name") or "Plot"
            crop = p.get("crop") or "Unknown crop"
            p_area = p.get("area")
            p_unit = p.get("area_unit") or "acres"
            stage = p.get("growth_stage") or "Unknown stage"
            sowing = p.get("sowing_date") or "Not set"
            das = compute_days_after_sowing(p.get("sowing_date"), today=today)
            das_str = (
                f", days_after_sowing={das}"
                if das is not None
                else ", days_after_sowing=unknown"
            )
            plot_lines.append(
                f"- {p_name}: crop={crop}, area={p_area} {p_unit}, "
                f"growth_stage={stage}, sowing_date={sowing}{das_str}"
            )

    return "\n".join(farm_lines) + "\n\n" + "\n".join(plot_lines)


def build_scan_context(
    scans: list[dict[str, Any]],
    *,
    focus_scan_id: str | None = None,
) -> tuple[str, dict[str, Any] | None]:
    """Summarize up to 3 latest Crop Doctor scans, putting focus_scan_id first if provided."""
    if not scans:
        return (
            "SCANS (AI-suggested, not a confirmed diagnosis):\n"
            "- No leaf scans recorded yet.",
            None,
        )

    ordered: list[dict[str, Any]] = []
    target_scan: dict[str, Any] | None = None
    if focus_scan_id:
        for s in scans:
            if str(s.get("id") or "") == focus_scan_id:
                target_scan = s
                ordered.append(s)
                break
    for s in scans:
        if target_scan is not None and str(s.get("id") or "") == str(target_scan.get("id") or ""):
            continue
        ordered.append(s)
        if len(ordered) >= 3:
            break

    if target_scan is None:
        target_scan = ordered[0]

    lines = ["SCANS (AI-suggested, not a confirmed diagnosis):"]
    for idx, s in enumerate(ordered[:3]):
        sid = str(s.get("id") or "")
        is_focus = bool(focus_scan_id and sid == focus_scan_id)
        tag = "[ASKING ABOUT THIS SCAN] " if is_focus else f"[Scan {idx + 1}] "
        date_str = str(s.get("created_at") or "unknown date")[:10]
        crop = s.get("crop") or "Unknown"
        is_leaf = s.get("is_plant_leaf")
        quality = s.get("image_quality") or "unknown"
        symptoms = _cap_list(s.get("visible_symptoms"), 3)
        issues = _cap_list(s.get("possible_issues"), 3)
        tips = _cap_list(s.get("general_care_tips"), 2)
        see_expert = bool(s.get("see_expert", False))
        lines.append(
            f"- {tag}date={date_str}, crop={crop}, is_plant_leaf={is_leaf}, "
            f"image_quality={quality}, symptoms=[{symptoms}], "
            f"possible_issues=[{issues}], care_tips=[{tips}], see_expert={see_expert}"
        )
    return "\n".join(lines), target_scan


def build_weather_context(
    weather: dict[str, Any],
    alerts: list[dict[str, Any]] | None = None,
) -> str:
    """Summarize weather with derived 3-day rain totals and hottest/coldest day ahead."""
    source = str(weather.get("source") or "unavailable")
    fetched_at = weather.get("fetched_at") or "unknown"
    stale = bool(weather.get("stale", False))

    if weather.get("has_coordinates") is False:
        return (
            "WEATHER:\n"
            "- source=unavailable (farm coordinates not set). "
            "Do not make weather-based claims; tell the farmer to set farm location."
        )

    if source == "unavailable" or not weather.get("current"):
        return (
            "WEATHER:\n"
            f"- source=unavailable, fetched_at={fetched_at}. "
            "Weather data is unavailable; do not make weather-based claims."
        )

    cur = weather["current"]
    lines = [
        "WEATHER:",
        f"- Meta: source={source}, fetched_at={fetched_at}, stale={stale}",
    ]
    if source == "cached" or stale:
        lines.append(
            "- Freshness Warning: Weather is cached/stale—explicitly tell the user and avoid "
            "strong weather-dependent claims."
        )

    lines.append(
        f"- Current: temp={cur.get('temperature_c')}°C, humidity={cur.get('humidity_pct')}%, "
        f"rain={cur.get('precipitation_mm')} mm, wind={cur.get('wind_speed_kmh')} km/h, "
        f"condition={cur.get('condition')}"
    )

    hourly = weather.get("hourly") or []
    h24 = [h for h in hourly[:24] if isinstance(h, dict)]
    if h24:
        temps = [
            h["temperature_c"] for h in h24 if isinstance(h.get("temperature_c"), (int, float))
        ]
        rains = [
            h.get("precipitation_mm") or 0.0
            for h in h24
            if isinstance(h.get("precipitation_mm"), (int, float))
        ]
        probs = [
            h["precipitation_probability_pct"]
            for h in h24
            if isinstance(h.get("precipitation_probability_pct"), (int, float))
        ]
        winds = [
            h["wind_speed_kmh"] for h in h24 if isinstance(h.get("wind_speed_kmh"), (int, float))
        ]
        t_range = f"{min(temps):.1f}–{max(temps):.1f}°C" if temps else "n/a"
        rain_sum = f"{sum(rains):.1f} mm" if rains else "0.0 mm"
        max_prob = f"{max(probs):.0f}%" if probs else "n/a"
        max_wind = f"{max(winds):.1f} km/h" if winds else "n/a"
        lines.append(
            f"- Next 24h: temp={t_range}, rain_total={rain_sum}, "
            f"max_rain_prob={max_prob}, max_wind={max_wind}"
        )

    past_3d_rain = weather.get("past_3_days_rain_mm")
    daily = [d for d in (weather.get("daily") or [])[:7] if isinstance(d, dict)]

    if daily:
        next_3d_vals = [
            float(d.get("precipitation_sum_mm") or 0.0)
            for d in daily[:3]
            if isinstance(d.get("precipitation_sum_mm"), (int, float))
        ]
        next_3d_rain = f"{sum(next_3d_vals):.1f} mm" if next_3d_vals else "0.0 mm"
        past_3d_str = f"{past_3d_rain} mm" if isinstance(past_3d_rain, (int, float)) else "n/a"

        hottest = max(
            (d for d in daily if isinstance(d.get("temp_max_c"), (int, float))),
            key=lambda d: float(d["temp_max_c"]),
            default=None,
        )
        coldest = min(
            (d for d in daily if isinstance(d.get("temp_min_c"), (int, float))),
            key=lambda d: float(d["temp_min_c"]),
            default=None,
        )
        hot_str = f"{hottest.get('date')} ({hottest.get('temp_max_c')}°C)" if hottest else "n/a"
        cold_str = f"{coldest.get('date')} ({coldest.get('temp_min_c')}°C)" if coldest else "n/a"
        lines.append(
            f"- Derived Summary: past_3d_rain={past_3d_str}, next_3d_rain={next_3d_rain}, "
            f"hottest_day={hot_str}, coldest_day={cold_str}"
        )

        outlook_parts = [
            f"{d.get('date')}: {d.get('temp_min_c')}-{d.get('temp_max_c')}°C, "
            f"rain={d.get('precipitation_sum_mm')}mm, wind={d.get('wind_speed_max_kmh')}km/h"
            for d in daily
        ]
        lines.append("- 7-Day Outlook: " + " | ".join(outlook_parts))

    if alerts:
        alert_summary = "; ".join(
            f"{a.get('title')} ({a.get('severity')})" for a in alerts[:5]
        )
        lines.append(f"- Active Alerts: {alert_summary}")
    else:
        lines.append("- Active Alerts: none")

    return "\n".join(lines)


def build_irrigation_context(
    *,
    recommendations: list[dict[str, Any]],
    last_log: dict[str, Any] | None,
    settings_rows: list[dict[str, Any]],
    recent_logs: list[dict[str, Any]] | None = None,
) -> str:
    """Summarize irrigation settings, recent farmer logs, and per-plot model recommendations."""
    lines = ["IRRIGATION (model estimates are NOT sensor readings):"]

    if settings_rows:
        s0 = settings_rows[0]
        lines.append(
            f"- Settings: soil_type={s0.get('soil_type', 'loam')}, "
            f"method={s0.get('irrigation_method', 'drip')}, "
            f"flow_rate_lpm={s0.get('flow_rate_lpm')}"
        )
    else:
        lines.append("- Settings: defaults (soil_type=loam, method=drip, flow_rate_lpm=not set)")

    logs_to_show = recent_logs if recent_logs else ([last_log] if last_log else [])
    if logs_to_show:
        for idx, lg in enumerate(logs_to_show[:3]):
            label = "Last Irrigation" if idx == 0 else f"Prior Log {idx + 1}"
            lines.append(
                f"- {label} (source: your log): {lg.get('irrigated_at')}, "
                f"litres={lg.get('litres')}, minutes={lg.get('minutes')}, "
                f"method={lg.get('method')}"
            )
    else:
        lines.append("- Last Irrigation (source: your log): No irrigation logged.")

    if not recommendations:
        lines.append("- Plot Recommendations: none")
    else:
        for rec in recommendations[:5]:
            p_name = rec.get("plot_name") or "Plot"
            crop = rec.get("crop") or "Unknown crop"
            missing = rec.get("missing_inputs") or []
            missing_str = f", missing={','.join(missing)}" if missing else ""
            lines.append(
                f"- {p_name} ({crop}) [source: {rec.get('source')}]: "
                f"status={rec.get('status')}, depth={rec.get('depth_range_mm')}, "
                f"reason={rec.get('reason')}{missing_str}"
            )
    return "\n".join(lines)


def build_treatment_context(guidelines: list[dict[str, Any]]) -> str:
    """Format curated treatment_guidelines rows for FarmBrain to quote verbatim."""
    if not guidelines:
        return (
            "TREATMENT_REFERENCE:\n"
            "- None matched for the current scan/issue. Do NOT invent any dose or concentration; "
            "state that verified guidance is not available yet and give general care steps only."
        )

    lines = [
        "TREATMENT_REFERENCE (quote ONLY these entries, with source & safety reminder):"
    ]
    for g in guidelines[:6]:
        phi = (
            f", PHI={g['pre_harvest_interval_days']}d"
            if g.get("pre_harvest_interval_days") is not None
            else ""
        )
        lines.append(
            f"- [{g.get('category')}] {g.get('crop')} / {g.get('issue_key')}: "
            f"{g.get('product_or_method')} | usage={g.get('usage_amount_text')} | "
            f"freq={g.get('application_frequency')}{phi} | "
            f"source={g.get('source_name')} ({g.get('source_year')}) | "
            f"review={g.get('review_status')} | safety={g.get('safety_notes')}"
        )
    return "\n".join(lines)


def build_conversation_summary(older_messages: list[dict[str, Any]]) -> str:
    """Build a compact rolling summary of older conversation turns beyond the last 10."""
    if not older_messages:
        return ""
    lines = ["CONVERSATION SUMMARY (earlier turns):"]
    for msg in older_messages[-8:]:
        role = "Farmer" if msg.get("role") == "user" else "FarmBrain"
        text = " ".join(str(msg.get("content") or "").split())
        if not text:
            continue
        snippet = text[:110] + ("..." if len(text) > 110 else "")
        lines.append(f"- {role}: {snippet}")
    return "\n".join(lines) if len(lines) > 1 else ""


def assemble_farmbrain_context(
    *sections: str,
    max_chars: int = MAX_CONTEXT_CHARS,
) -> str:
    """Join non-empty context sections, cap total length, and log final context size."""
    combined = "\n\n".join(s.strip() for s in sections if s and s.strip())
    if len(combined) > max_chars:
        combined = combined[: max_chars - 24].rstrip() + "\n...[context truncated]"
    logger.info("FarmBrain context assembled: %d chars (budget=%d)", len(combined), max_chars)
    return combined
