from typing import Literal

from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel

from app.auth import AuthenticatedUser, get_current_user
from app.config import Settings, get_settings
from app.services.demo_service import (
    DEMO_BANNER_TEXT,
    DEMO_SCENARIOS,
    reset_and_seed_demo,
    sign_in_demo_user,
)
from app.supabase_client import SupabaseRestClient, get_supabase_client

router = APIRouter(prefix="/api/v1/demo", tags=["demo"])


class DemoScenarioUpdate(BaseModel):
    scenario: Literal["dry_spell", "rainy_week", "normal"]


def _require_demo(user: AuthenticatedUser) -> None:
    if not user.is_demo:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail={
                "code": "demo_only",
                "message": "This endpoint is only available in demo mode.",
            },
        )


@router.post("/start")
async def start_demo_session(
    settings: Settings = Depends(get_settings),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict[str, object]:
    """Start a demo session as the dedicated demo user (password stays on backend)."""
    token, user_id, email = await sign_in_demo_user(settings)
    farms = await db.request(
        "GET",
        "demo_farms",
        access_token=token,
        params={"select": "id,scenario", "limit": "1"},
    )
    if not farms:
        await reset_and_seed_demo(db, user_id=user_id, access_token=token)
        scenario = "normal"
    else:
        scenario = str(farms[0].get("scenario") or "normal")

    return {
        "access_token": token,
        "user_id": user_id,
        "email": email,
        "is_demo": True,
        "scenario": scenario,
        "scenarios": list(DEMO_SCENARIOS),
        "banner_text": DEMO_BANNER_TEXT,
    }


@router.get("/status")
async def get_demo_status(
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict[str, object]:
    _require_demo(user)
    farms = await db.request(
        "GET",
        "demo_farms",
        access_token=user.access_token,
        params={"select": "id,scenario", "limit": "1"},
    )
    scenario = str(farms[0].get("scenario") or "normal") if farms else "normal"
    return {
        "is_demo": True,
        "scenario": scenario,
        "scenarios": list(DEMO_SCENARIOS),
        "banner_text": DEMO_BANNER_TEXT,
    }


@router.post("/scenario")
async def set_demo_scenario(
    payload: DemoScenarioUpdate,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict[str, object]:
    _require_demo(user)
    farms = await db.request(
        "GET",
        "demo_farms",
        access_token=user.access_token,
        params={"select": "id", "limit": "1"},
    )
    if not farms:
        await reset_and_seed_demo(db, user_id=user.user_id, access_token=user.access_token)
    else:
        await db.request(
            "PATCH",
            "demo_farms",
            access_token=user.access_token,
            params={"id": f"eq.{farms[0]['id']}"},
            json_body={"scenario": payload.scenario},
        )
    return {"is_demo": True, "scenario": payload.scenario}


@router.post("/reset")
async def reset_demo_data(
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict[str, object]:
    _require_demo(user)
    await reset_and_seed_demo(db, user_id=user.user_id, access_token=user.access_token)
    return {
        "is_demo": True,
        "scenario": "normal",
        "reset": True,
    }
