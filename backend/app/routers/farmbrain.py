import uuid

from fastapi import APIRouter, Depends, Query

from app.auth import AuthenticatedUser, get_current_user
from app.schemas import ChatMessageOut, FarmBrainChatRequest, FarmBrainChatResponse
from app.services.gemini_service import (
    GeminiChatService,
    build_farm_context,
    get_gemini_service,
)
from app.services.irrigation_engine import compute_plot_recommendation
from app.services.weather_service import (
    OpenMeteoClient,
    WeatherCache,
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
            "chat_messages",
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
        "chat_messages",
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
        "chat_messages",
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
        "farms",
        access_token=user.access_token,
        params={"select": "*", "order": "created_at.desc"},
    )
    plots = (
        await db.request(
            "GET",
            "plots",
            access_token=user.access_token,
            params={"farm_id": f"eq.{farms[0]['id']}", "select": "*"},
        )
        if farms
        else []
    )
    farm_context = build_farm_context(farms, plots)

    # Include latest NeuroIrrigation recommendation (model estimate) and last log (your log)
    if farms:
        farm = farms[0]
        fid = str(farm["id"])
        logs = await db.request(
            "GET",
            "irrigation_logs",
            access_token=user.access_token,
            params={
                "farm_id": f"eq.{fid}",
                "select": "irrigated_at,litres,minutes,method",
                "order": "irrigated_at.desc",
                "limit": "1",
            },
        )
        if logs:
            last = logs[0]
            log_line = (
                f"Last Irrigation (source: your log): {last.get('irrigated_at')}, "
                f"litres={last.get('litres')}, minutes={last.get('minutes')}, "
                f"method={last.get('method')}."
            )
        else:
            log_line = "Last Irrigation (source: your log): No irrigation logged."

        lat, lon = farm.get("latitude"), farm.get("longitude")
        if isinstance(lat, (int, float)) and isinstance(lon, (int, float)):
            w = await get_weather_with_cache(
                latitude=float(lat),
                longitude=float(lon),
                provider=weather_provider,
                cache=weather_cache,
            )
            w["has_coordinates"] = True
        else:
            w = {"has_coordinates": False, "source": "unavailable", "stale": False}

        rec = compute_plot_recommendation(
            plot=plots[0] if plots else None,
            soil_type="loam",
            weather=w,
        )
        rec_line = (
            f"Irrigation Recommendation (source: {rec['source']}): "
            f"status={rec['status']}, depth={rec.get('depth_range_mm')}, "
            f"reason={rec['reason']}"
        )
        farm_context = f"{farm_context}\n{log_line}\n{rec_line}"

    # Fetch last 10 messages in this conversation for continuity.
    recent_desc = await db.request(
        "GET",
        "chat_messages",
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
    )

    # Persist both user message and assistant reply in chat_messages.
    await db.request(
        "POST",
        "chat_messages",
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
        "chat_messages",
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
