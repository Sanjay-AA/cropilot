import uuid

from fastapi import APIRouter, Depends, Query

from app.auth import AuthenticatedUser, get_current_user
from app.schemas import ChatMessageOut, FarmBrainChatRequest, FarmBrainChatResponse
from app.services.demo_service import build_demo_weather, table_name
from app.services.gemini_service import (
    GeminiChatService,
    assemble_farmbrain_context,
    build_farm_context,
    build_irrigation_context,
    build_scan_context,
    build_treatment_context,
    build_weather_context,
    get_gemini_service,
    wants_image_reinspection,
)
from app.services.irrigation_engine import compute_plot_recommendation
from app.services.treatment_service import fetch_matching_guidelines
from app.services.weather_service import (
    OpenMeteoClient,
    WeatherCache,
    evaluate_weather_alerts,
    get_open_meteo_client,
    get_weather_cache,
    get_weather_with_cache,
)
from app.supabase_client import SupabaseRestClient, get_supabase_client

router = APIRouter(prefix="/api/v1/farmbrain", tags=["farmbrain"])


@router.get("/messages", response_model=list[ChatMessageOut])
async def list_messages(
    conversation_id: str | None = Query(default=None),
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> list[dict]:
    """Load previous chat messages for the authenticated user."""
    if conversation_id:
        return await db.request(
            "GET",
            table_name(user, "chat_messages"),
            access_token=user.access_token,
            params={
                "select": "*",
                "conversation_id": f"eq.{conversation_id}",
                "order": "created_at.asc",
                "limit": "50",
            },
        )

    # Otherwise load the most recent conversation's messages.
    latest = await db.request(
        "GET",
        table_name(user, "chat_messages"),
        access_token=user.access_token,
        params={"select": "conversation_id", "order": "created_at.desc", "limit": "1"},
    )
    if not latest:
        return []
    latest_conv_id = latest[0].get("conversation_id")
    if not latest_conv_id:
        return []

    return await db.request(
        "GET",
        table_name(user, "chat_messages"),
        access_token=user.access_token,
        params={
            "select": "*",
            "conversation_id": f"eq.{latest_conv_id}",
            "order": "created_at.asc",
            "limit": "50",
        },
    )


@router.post("/chat", response_model=FarmBrainChatResponse)
async def chat_with_farmbrain(
    payload: FarmBrainChatRequest,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
    gemini: GeminiChatService = Depends(get_gemini_service),
    weather_provider: OpenMeteoClient = Depends(get_open_meteo_client),
    weather_cache: WeatherCache = Depends(get_weather_cache),
) -> FarmBrainChatResponse:
    """Send a message to FarmBrain AI with farm/plot/irrigation context and persist history."""
    conv_id = (payload.conversation_id or "").strip() or str(uuid.uuid4())
    user_text = payload.message.strip()

    farms = await db.request(
        "GET",
        table_name(user, "farms"),
        access_token=user.access_token,
        params={"select": "*", "order": "created_at.desc"},
    )
    selected_farm = None
    if farms:
        if payload.farm_id:
            selected_farm = next(
                (f for f in farms if str(f.get("id")) == payload.farm_id),
                farms[0],
            )
        else:
            selected_farm = farms[0]

    ordered_farms = (
        [selected_farm, *[f for f in farms if f is not selected_farm]]
        if selected_farm is not None
        else []
    )
    plots = (
        await db.request(
            "GET",
            table_name(user, "plots"),
            access_token=user.access_token,
            params={"farm_id": f"eq.{selected_farm['id']}", "select": "*"},
        )
        if selected_farm is not None
        else []
    )
    farm_section = build_farm_context(ordered_farms, plots)

    # Scan context (latest 3 scans; if scan_id is provided, mark it and put it first)
    scans = await db.request(
        "GET",
        table_name(user, "scans"),
        access_token=user.access_token,
        params={"select": "*", "order": "created_at.desc", "limit": "10"},
    )
    if payload.scan_id and not any(str(s.get("id") or "") == payload.scan_id for s in scans):
        specific = await db.request(
            "GET",
            table_name(user, "scans"),
            access_token=user.access_token,
            params={"id": f"eq.{payload.scan_id}", "select": "*", "limit": "1"},
        )
        if specific:
            scans = [specific[0], *scans]

    scan_section, target_scan = build_scan_context(scans, focus_scan_id=payload.scan_id)

    treatment_guidelines: list[dict] = []
    if target_scan is not None:
        t_crop = str(target_scan.get("crop") or "")
        t_keys = target_scan.get("issue_keys") or []
        if isinstance(t_keys, list) and t_keys:
            treatment_guidelines = await fetch_matching_guidelines(
                db,
                crop=t_crop,
                issue_keys=[str(k) for k in t_keys],
                access_token=user.access_token,
            )
    treatment_section = build_treatment_context(treatment_guidelines)

    weather_section = ""
    irrigation_section = ""

    if selected_farm is not None:
        fid = str(selected_farm["id"])
        logs = await db.request(
            "GET",
            table_name(user, "irrigation_logs"),
            access_token=user.access_token,
            params={
                "farm_id": f"eq.{fid}",
                "select": "irrigated_at,litres,minutes,method",
                "order": "irrigated_at.desc",
                "limit": "1",
            },
        )
        settings_rows = await db.request(
            "GET",
            table_name(user, "irrigation_settings"),
            access_token=user.access_token,
            params={"farm_id": f"eq.{fid}", "select": "*"},
        )
        farm_setting = next((s for s in settings_rows if s.get("plot_id") is None), None)
        plot_settings_map = {
            str(s["plot_id"]): s for s in settings_rows if isinstance(s.get("plot_id"), str)
        }

        lat, lon = selected_farm.get("latitude"), selected_farm.get("longitude")
        if user.is_demo:
            w = build_demo_weather(str(selected_farm.get("scenario") or "normal"))
            active_alerts = []
        elif isinstance(lat, (int, float)) and isinstance(lon, (int, float)):
            w = await get_weather_with_cache(
                latitude=float(lat),
                longitude=float(lon),
                provider=weather_provider,
                cache=weather_cache,
            )
            w["has_coordinates"] = True
            raw_alerts = evaluate_weather_alerts(w, farm_id=fid)
            dismissed_rows = (
                await db.request(
                    "GET",
                    "weather_alert_dismissals",
                    access_token=user.access_token,
                    params={"select": "alert_key"},
                )
                if raw_alerts
                else []
            )
            dismissed_keys = {str(r.get("alert_key") or "") for r in dismissed_rows}
            active_alerts = [a for a in raw_alerts if a.get("alert_key") not in dismissed_keys]
        else:
            w = {"has_coordinates": False, "source": "unavailable", "stale": False}
            active_alerts = []
        weather_section = build_weather_context(w, active_alerts)

        recommendations = []
        if plots:
            for plot in plots:
                p_setting = plot_settings_map.get(str(plot.get("id") or "")) or farm_setting or {}
                soil_type = str(p_setting.get("soil_type") or "loam")
                recommendations.append(
                    compute_plot_recommendation(plot=plot, soil_type=soil_type, weather=w)
                )
        else:
            soil_type = str((farm_setting or {}).get("soil_type") or "loam")
            recommendations.append(
                compute_plot_recommendation(plot=None, soil_type=soil_type, weather=w)
            )

        irrigation_section = build_irrigation_context(
            recommendations=recommendations,
            last_log=logs[0] if logs else None,
            settings_rows=settings_rows,
        )

    # Only re-send stored scan image when the user explicitly asks to look at the photo again.
    image_bytes: bytes | None = None
    image_mime_type = "image/jpeg"
    reinspection_note = ""
    if wants_image_reinspection(user_text) and target_scan is not None:
        img_path = target_scan.get("image_path")
        if isinstance(img_path, str) and img_path and hasattr(db, "download_storage_object"):
            downloaded = await db.download_storage_object(
                table_name(user, "scans"),
                img_path,
                access_token=user.access_token,
            )
            if downloaded is not None:
                image_bytes, image_mime_type = downloaded
                reinspection_note = (
                    "Image Re-inspection: The user asked to look at the stored scan photo "
                    "again; the photo is attached. State in your reply that you re-examined "
                    "the stored scan photo."
                )
        if not reinspection_note:
            reinspection_note = (
                "Image Re-inspection: Stored photo could not be loaded; answer using only "
                "the structured scan record and say the photo was unavailable."
            )

    demo_note = (
        "DEMO MODE: All farm, scan, weather, and irrigation values below are SIMULATED "
        "demo data (not real sensors or live weather). Explicitly mention in your reply "
        "that these values are simulated."
        if user.is_demo
        else ""
    )

    farm_context = assemble_farmbrain_context(
        demo_note,
        farm_section,
        scan_section,
        treatment_section,
        weather_section,
        irrigation_section,
        reinspection_note,
    )

    # Fetch last 10 messages in this conversation for continuity.
    recent_desc = await db.request(
        "GET",
        table_name(user, "chat_messages"),
        access_token=user.access_token,
        params={
            "select": "role,content,created_at",
            "conversation_id": f"eq.{conv_id}",
            "order": "created_at.desc",
            "limit": "10",
        },
    )
    history = list(reversed(recent_desc))

    reply_text = await gemini.generate_reply(
        user_message=user_text,
        farm_context=farm_context,
        history=history,
        image_bytes=image_bytes,
        image_mime_type=image_mime_type,
        response_style=payload.response_style,
    )

    # Persist both user message and assistant reply in chat_messages.
    await db.request(
        "POST",
        table_name(user, "chat_messages"),
        access_token=user.access_token,
        json_body={
            "user_id": user.user_id,
            "conversation_id": conv_id,
            "role": "user",
            "content": user_text,
            "source_label": "user",
        },
    )
    await db.request(
        "POST",
        table_name(user, "chat_messages"),
        access_token=user.access_token,
        json_body={
            "user_id": user.user_id,
            "conversation_id": conv_id,
            "role": "assistant",
            "content": reply_text,
            "source_label": "gemini",
        },
    )

    return FarmBrainChatResponse(
        reply=reply_text,
        conversation_id=conv_id,
        source="gemini",
    )
