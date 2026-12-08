from fastapi import APIRouter, Depends

from app.auth import AuthenticatedUser, get_current_user
from app.schemas import ProfilePreferencesOut, ProfilePreferencesUpdate
from app.supabase_client import SupabaseRestClient, get_supabase_client

router = APIRouter(prefix="/api/v1/profile", tags=["profile"])


@router.get("/preferences", response_model=ProfilePreferencesOut)
async def get_profile_preferences(
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> ProfilePreferencesOut:
    """Return the user's saved language and theme preferences from Supabase profiles."""
    if user.is_demo:
        return ProfilePreferencesOut(user_id=user.user_id)
    try:
        rows = await db.request(
            "GET",
            "profiles",
            access_token=user.access_token,
            params={
                "id": f"eq.{user.user_id}",
                "select": "preferred_language,theme_mode",
                "limit": "1",
            },
        )
    except Exception:
        return ProfilePreferencesOut(user_id=user.user_id)

    row = rows[0] if rows else {}
    return ProfilePreferencesOut(
        user_id=user.user_id,
        preferred_language=row.get("preferred_language"),
        theme_mode=row.get("theme_mode"),
    )


@router.patch("/preferences", response_model=ProfilePreferencesOut)
async def update_profile_preferences(
    payload: ProfilePreferencesUpdate,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> ProfilePreferencesOut:
    """Update preferred_language and/or theme_mode on the user's Supabase profile."""
    updates = payload.model_dump(exclude_none=True)
    if user.is_demo or not updates:
        return ProfilePreferencesOut(
            user_id=user.user_id,
            preferred_language=updates.get("preferred_language"),
            theme_mode=updates.get("theme_mode"),
        )

    rows = await db.request(
        "PATCH",
        "profiles",
        access_token=user.access_token,
        params={"id": f"eq.{user.user_id}"},
        json_body=updates,
        prefer="return=representation",
    )
    row = rows[0] if rows else updates
    return ProfilePreferencesOut(
        user_id=user.user_id,
        preferred_language=row.get("preferred_language"),
        theme_mode=row.get("theme_mode"),
    )
