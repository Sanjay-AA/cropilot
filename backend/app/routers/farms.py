from fastapi import APIRouter, Depends, HTTPException, Response, status

from app.auth import AuthenticatedUser, get_current_user
from app.schemas import FarmCreate, FarmOut, FarmUpdate
from app.services.demo_service import table_name
from app.supabase_client import SupabaseRestClient, get_supabase_client

router = APIRouter(prefix="/farms", tags=["farms"])


@router.get("", response_model=list[FarmOut])
async def list_farms(
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> list[dict]:
    return await db.request(
        "GET",
        table_name(user, "farms"),
        access_token=user.access_token,
        params={"select": "*", "order": "created_at.desc"},
    )


@router.post("", response_model=FarmOut, status_code=status.HTTP_201_CREATED)
async def create_farm(
    payload: FarmCreate,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict:
    body = payload.model_dump(exclude_none=True)
    body["user_id"] = user.user_id
    rows = await db.request(
        "POST",
        table_name(user, "farms"),
        access_token=user.access_token,
        json_body=body,
        prefer="return=representation",
    )
    if not rows:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail={"code": "create_failed", "message": "Farm could not be created."},
        )
    return rows[0]


@router.get("/{farm_id}", response_model=FarmOut)
async def get_farm(
    farm_id: str,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict:
    rows = await db.request(
        "GET",
        table_name(user, "farms"),
        access_token=user.access_token,
        params={"id": f"eq.{farm_id}", "select": "*"},
    )
    if not rows:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={"code": "farm_not_found", "message": "Farm not found."},
        )
    return rows[0]


@router.patch("/{farm_id}", response_model=FarmOut)
async def update_farm(
    farm_id: str,
    payload: FarmUpdate,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict:
    body = payload.model_dump(exclude_none=True)
    if not body:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={"code": "empty_update", "message": "No fields provided to update."},
        )
    rows = await db.request(
        "PATCH",
        table_name(user, "farms"),
        access_token=user.access_token,
        params={"id": f"eq.{farm_id}", "select": "*"},
        json_body=body,
        prefer="return=representation",
    )
    if not rows:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={"code": "farm_not_found", "message": "Farm not found."},
        )
    return rows[0]


@router.delete("/{farm_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_farm(
    farm_id: str,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> Response:
    rows = await db.request(
        "DELETE",
        table_name(user, "farms"),
        access_token=user.access_token,
        params={"id": f"eq.{farm_id}", "select": "id"},
        prefer="return=representation",
    )
    if not rows:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={"code": "farm_not_found", "message": "Farm not found."},
        )
    return Response(status_code=status.HTTP_204_NO_CONTENT)
