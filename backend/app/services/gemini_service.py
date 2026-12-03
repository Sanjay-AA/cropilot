import asyncio
from typing import Any

from fastapi import Depends, HTTPException, status
from google import genai
from google.genai import errors as genai_errors
from google.genai import types

from app.config import Settings, get_settings

MAX_CONTEXT_CHARS = 4500

SYSTEM_INSTRUCTION = (
    "You are FarmBrain, an agriculture assistant for Indian farmers.\n"
    "Follow these rules strictly:\n"
    "1. Answer in the same language the user writes in.\n"
    "2. Be practical and short. If unsure, say you don't know.\n"
    "3. You may state treatment product/method names and usage ONLY by quoting entries "
    "from the Verified Treatment Guidelines section in the context for the crop and issue "
    "being discussed, always including the source and a reminder to read the product label "
    "first. NEVER state a concentration, dose, or mixing rate that is not in the "
    "Verified Treatment Guidelines.\n"
    "4. If there is no verified treatment entry for the issue, say there isn't verified "
    "guidance yet and give only general care steps (remove affected leaves, spacing, "
    "morning root-zone watering). If symptoms spread quickly or treatment doesn't help in "
    "a week, advise contacting the local Krishi Vigyan Kendra (KVK) or agriculture officer.\n"
    "5. If the user has no farm or plots registered yet, clearly say so and answer generally.\n"
    "6. Use ONLY the weather, scan, and irrigation data provided in the context. "
    "If weather is cached, stale, or unavailable, explicitly say so and do not make "
    "weather-based claims beyond what the data supports.\n"
    "7. Handle greetings naturally.\n"
    "8. Politely refuse non-agriculture requests.\n"
    "9. Always label Crop Doctor scan findings as 'AI-suggested, not a confirmed diagnosis'. "
    "Never claim a disease is confirmed and never give a numeric confidence.\n"
    "10. Never call a model-estimated irrigation or soil value a sensor reading; "
    "label model estimates as estimates and farmer logs as your log.\n"
    "11. If a needed input is missing to answer a question (e.g. 'Should I spray today?' "
    "or 'Should I irrigate?'), clearly state what is missing instead of guessing."
)

SPOKEN_STYLE_INSTRUCTION = (
    "SPOKEN RESPONSE STYLE: Reply in 2 to 4 short, plain sentences suitable for "
    "text-to-speech. Use NO markdown, NO bullet points, NO numbered lists, and NO asterisks. "
    "Do not repeat disclaimers (the app shows 'AI-suggested, not a confirmed diagnosis' on screen)."
)


def wants_image_reinspection(message: str) -> bool:
    """Return True only when the farmer explicitly asks to look at the scan photo again."""
    m = message.lower()
    verbs = ("look", "check", "inspect", "re-examine", "reexamine", "examine", "see", "view")
    nouns = ("photo", "picture", "image", "pic")
    return any(v in m for v in verbs) and any(n in m for n in nouns)


def _cap_list(items: Any, limit: int) -> str:
    if not isinstance(items, list) or not items:
        return "none"
    cleaned = [str(x).strip() for x in items if str(x).strip()]
    if not cleaned:
        return "none"
    if len(cleaned) <= limit:
        return "; ".join(cleaned)
    return "; ".join(cleaned[:limit]) + f" (+{len(cleaned) - limit} more)"


def build_scan_context(
    scans: list[dict[str, Any]],
    *,
    focus_scan_id: str | None = None,
) -> tuple[str, dict[str, Any] | None]:
    """Summarize up to 3 latest Crop Doctor scans, putting focus_scan_id first if provided."""
    if not scans:
        return (
            "Crop Doctor Scans (AI-suggested, not a confirmed diagnosis): "
            "No leaf scans recorded yet.",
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

    lines = ["Crop Doctor Scans (AI-suggested, not a confirmed diagnosis):"]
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
    """Summarize current, next 24h, 7-day outlook, and active alerts with source & freshness."""
    source = str(weather.get("source") or "unavailable")
    fetched_at = weather.get("fetched_at") or "unknown"
    stale = bool(weather.get("stale", False))

    if weather.get("has_coordinates") is False:
        return (
            "Weather Context: source=unavailable (farm coordinates not set). "
            "Do not make weather-based claims; tell the farmer to set farm location."
        )

    if source == "unavailable" or not weather.get("current"):
        return (
            f"Weather Context: source=unavailable, fetched_at={fetched_at}. "
            "Weather data is unavailable; do not make weather-based claims."
        )

    cur = weather["current"]
    lines = [
        f"Weather Context: source={source}, fetched_at={fetched_at}, stale={stale}."
    ]
    if source == "cached" or stale:
        lines.append(
            "NOTE: Weather is cached/stale—explicitly tell the user and avoid strong "
            "weather-dependent claims."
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

    daily = weather.get("daily") or []
    if daily:
        outlook_parts = []
        for d in daily[:7]:
            if not isinstance(d, dict):
                continue
            outlook_parts.append(
                f"{d.get('date')}: {d.get('temp_min_c')}-{d.get('temp_max_c')}°C, "
                f"rain={d.get('precipitation_sum_mm')}mm, wind={d.get('wind_speed_max_kmh')}km/h"
            )
        if outlook_parts:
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
) -> str:
    """Summarize irrigation settings, last farmer log, and per-plot model recommendations."""
    lines = ["Irrigation Context (model estimates are NOT sensor readings):"]

    if settings_rows:
        s0 = settings_rows[0]
        lines.append(
            f"- Settings: soil_type={s0.get('soil_type', 'loam')}, "
            f"method={s0.get('irrigation_method', 'drip')}, "
            f"flow_rate_lpm={s0.get('flow_rate_lpm')}"
        )
    else:
        lines.append("- Settings: defaults (soil_type=loam, method=drip, flow_rate_lpm=not set)")

    if last_log:
        lines.append(
            f"- Last Irrigation (source: your log): {last_log.get('irrigated_at')}, "
            f"litres={last_log.get('litres')}, minutes={last_log.get('minutes')}, "
            f"method={last_log.get('method')}"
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
            "Verified Treatment Guidelines: None matched for the current scan/issue. "
            "Do NOT invent any dose or concentration; state that verified guidance is not "
            "available yet and give general care steps only."
        )

    lines = [
        "Verified Treatment Guidelines (quote ONLY these entries, with source & safety reminder):"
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


def assemble_farmbrain_context(
    *sections: str,
    max_chars: int = MAX_CONTEXT_CHARS,
) -> str:
    """Join non-empty context sections and cap total character length."""
    combined = "\n\n".join(s.strip() for s in sections if s and s.strip())
    if len(combined) <= max_chars:
        return combined
    return combined[: max_chars - 24].rstrip() + "\n...[context truncated]"


def build_farm_context(farms: list[dict[str, Any]], plots: list[dict[str, Any]]) -> str:
    """Summarize the user's registered farm and plots for Gemini context."""
    if not farms:
        return "Farm Context: The user has no registered farm or plots yet."

    farm = farms[0]
    farm_name = farm.get("name") or "Unnamed Farm"
    location = farm.get("location") or "Location not set"
    area = farm.get("total_area")
    unit = farm.get("area_unit") or "acres"
    area_str = f"{area} {unit}" if area is not None else "Area not set"

    lines = [f"Farm Context: {farm_name} ({location}, {area_str})."]
    if not plots:
        lines.append("Plots: No plots added yet.")
    else:
        lines.append("Plots:")
        for p in plots:
            p_name = p.get("name") or "Plot"
            crop = p.get("crop") or "Unknown crop"
            p_area = p.get("area")
            p_unit = p.get("area_unit") or "acres"
            stage = p.get("growth_stage") or "Unknown stage"
            sowing = p.get("sowing_date") or "Not set"
            lines.append(
                f"- {p_name}: {crop}, {p_area} {p_unit}, stage={stage}, sowing_date={sowing}"
            )
    return "\n".join(lines)


class GeminiChatService:
    """Calls Google Gemini API on the backend with a strict 20-second timeout."""

    def __init__(self, settings: Settings) -> None:
        self._api_key = settings.gemini_api_key.strip()
        self._model = settings.gemini_model.strip()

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
        if not self._api_key or self._api_key == "your-gemini-api-key":
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail={
                    "code": "gemini_not_configured",
                    "message": "Server is missing a valid GEMINI_API_KEY.",
                },
            )

        contents: list[types.Content] = []
        for msg in history[-10:]:
            role = "model" if msg.get("role") == "assistant" else "user"
            text = str(msg.get("content") or "").strip()
            if text:
                contents.append(
                    types.Content(role=role, parts=[types.Part.from_text(text=text)])
                )

        user_parts: list[types.Part] = [types.Part.from_text(text=user_message)]
        if image_bytes:
            user_parts.append(
                types.Part.from_bytes(data=image_bytes, mime_type=image_mime_type)
            )
        contents.append(types.Content(role="user", parts=user_parts))

        system_text = f"{SYSTEM_INSTRUCTION}\n\n{farm_context}"
        if response_style == "spoken":
            system_text = f"{system_text}\n\n{SPOKEN_STYLE_INSTRUCTION}"
        config = types.GenerateContentConfig(
            system_instruction=system_text,
            temperature=0.4,
            max_output_tokens=250 if response_style == "spoken" else 600,
        )

        def _call_sync() -> str:
            client = genai.Client(api_key=self._api_key)
            response = client.models.generate_content(
                model=self._model,
                contents=contents,
                config=config,
            )
            return (response.text or "").strip()

        try:
            reply = await asyncio.wait_for(asyncio.to_thread(_call_sync), timeout=20.0)
        except TimeoutError as exc:
            raise HTTPException(
                status_code=status.HTTP_504_GATEWAY_TIMEOUT,
                detail={
                    "code": "gemini_timeout",
                    "message": "AI took too long to respond. Please retry.",
                },
            ) from exc
        except genai_errors.APIError as exc:
            msg_lower = str(exc).lower()
            if exc.code == 429 or "resource_exhausted" in msg_lower or "quota" in msg_lower:
                raise HTTPException(
                    status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                    detail={
                        "code": "gemini_rate_limit",
                        "message": "AI is busy, try again",
                    },
                ) from exc
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail={
                    "code": "gemini_error",
                    "message": "AI service failed to respond. Please try again.",
                },
            ) from exc
        except Exception as exc:
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail={
                    "code": "gemini_error",
                    "message": "AI service failed to respond. Please try again.",
                },
            ) from exc

        if not reply:
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail={
                    "code": "gemini_empty_reply",
                    "message": "AI returned an empty response. Please try again.",
                },
            )
        return reply


def get_gemini_service(settings: Settings = Depends(get_settings)) -> GeminiChatService:
    return GeminiChatService(settings)
