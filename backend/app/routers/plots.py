from fastapi import APIRouter, Depends, HTTPException, Query, Response, status

from app.auth import AuthenticatedUser, get_current_user
from app.schemas import PlotCreate, PlotOut, PlotUpdate
from app.services.demo_service import table_name
from app.supabase_client import SupabaseRestClient, get_supabase_client

router = APIRouter(prefix="/plots", tags=["plots"])


@router.get("", response_model=list[PlotOut])
async def list_plots(
    farm_id: str | None = Query(default=None),
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> list[dict]:
    params: dict[str, str] = {"select": "*", "order": "created_at.desc"}
    if farm_id:
        params["farm_id"] = f"eq.{farm_id}"
    return await db.request(
        "GET",
        table_name(user, "plots"),
        access_token=user.access_token,
        params=params,
    )


@router.post("", response_model=PlotOut, status_code=status.HTTP_201_CREATED)
async def create_plot(
    payload: PlotCreate,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict:
    body = payload.model_dump(mode="json", exclude_none=True)
    body["user_id"] = user.user_id
    rows = await db.request(
        "POST",
        table_name(user, "plots"),
        access_token=user.access_token,
        json_body=body,
        prefer="return=representation",
    )
    if not rows:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail={"code": "create_failed", "message": "Plot could not be created."},
        )
    return rows[0]


@router.get("/{plot_id}", response_model=PlotOut)
async def get_plot(
    plot_id: str,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict:
    rows = await db.request(
        "GET",
        table_name(user, "plots"),
        access_token=user.access_token,
        params={"id": f"eq.{plot_id}", "select": "*"},
    )
    if not rows:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={"code": "plot_not_found", "message": "Plot not found."},
        )
    return rows[0]


@router.patch("/{plot_id}", response_model=PlotOut)
async def update_plot(
    plot_id: str,
    payload: PlotUpdate,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> dict:
    body = payload.model_dump(mode="json", exclude_none=True)
    if not body:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={"code": "empty_update", "message": "No fields provided to update."},
        )
    rows = await db.request(
        "PATCH",
        table_name(user, "plots"),
        access_token=user.access_token,
        params={"id": f"eq.{plot_id}", "select": "*"},
        json_body=body,
        prefer="return=representation",
    )
    if not rows:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={"code": "plot_not_found", "message": "Plot not found."},
        )
    return rows[0]


@router.delete("/{plot_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_plot(
    plot_id: str,
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
) -> Response:
    rows = await db.request(
        "DELETE",
        table_name(user, "plots"),
        access_token=user.access_token,
        params={"id": f"eq.{plot_id}", "select": "id"},
        prefer="return=representation",
    )
    if not rows:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={"code": "plot_not_found", "message": "Plot not found."},
        )
    return Response(status_code=status.HTTP_204_NO_CONTENT)
