from typing import Any

from fastapi.testclient import TestClient

from app.auth import AuthenticatedUser, get_current_user
from app.main import app
from app.supabase_client import get_supabase_client


class FakeSupabaseClient:
    def __init__(self) -> None:
        self.calls: list[dict[str, Any]] = []
        self.next_rows: list[dict[str, Any]] = []

    async def request(
        self,
        method: str,
        table: str,
        *,
        access_token: str,
        params: dict[str, str] | None = None,
        json_body: dict[str, Any] | None = None,
        prefer: str | None = None,
    ) -> list[dict[str, Any]]:
        self.calls.append(
            {
                "method": method,
                "table": table,
                "access_token": access_token,
                "params": params,
                "json_body": json_body,
                "prefer": prefer,
            }
        )
        return self.next_rows


def _fake_user() -> AuthenticatedUser:
    return AuthenticatedUser(
        user_id="user-abc",
        email="farmer@cropilot.in",
        role="authenticated",
        access_token="user-jwt-token",
        claims={"sub": "user-abc"},
    )


def test_farms_requires_auth() -> None:
    client = TestClient(app)
    res = client.get("/farms")
    assert res.status_code == 401


def test_farms_crud_flow() -> None:
    fake_db = FakeSupabaseClient()
    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: fake_db
    client = TestClient(app)

    try:
        # Create
        fake_db.next_rows = [
            {
                "id": "farm-1",
                "user_id": "user-abc",
                "name": "Green Valley Farm",
                "location": "Nashik",
                "total_area": 4.5,
                "area_unit": "acres",
                "farm_type": "Mixed Crop Farm",
            }
        ]
        create_res = client.post(
            "/farms",
            json={"name": "Green Valley Farm", "location": "Nashik", "total_area": 4.5},
        )
        assert create_res.status_code == 201
        assert create_res.json()["id"] == "farm-1"
        assert fake_db.calls[-1]["json_body"]["user_id"] == "user-abc"
        assert fake_db.calls[-1]["access_token"] == "user-jwt-token"

        # List
        list_res = client.get("/farms")
        assert list_res.status_code == 200
        assert len(list_res.json()) == 1

        # Update
        fake_db.next_rows[0]["name"] = "Updated Farm"
        patch_res = client.patch("/farms/farm-1", json={"name": "Updated Farm"})
        assert patch_res.status_code == 200
        assert patch_res.json()["name"] == "Updated Farm"

        # Delete
        fake_db.next_rows = [{"id": "farm-1"}]
        del_res = client.delete("/farms/farm-1")
        assert del_res.status_code == 204
    finally:
        app.dependency_overrides.clear()


def test_plots_crud_flow() -> None:
    fake_db = FakeSupabaseClient()
    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: fake_db
    client = TestClient(app)

    try:
        fake_db.next_rows = [
            {
                "id": "plot-1",
                "user_id": "user-abc",
                "farm_id": "farm-1",
                "name": "North Field",
                "crop": "Tomato",
                "area": 2.0,
                "area_unit": "acres",
                "growth_stage": "Flowering",
                "sowing_date": "2025-10-12",
            }
        ]
        create_res = client.post(
            "/plots",
            json={
                "farm_id": "farm-1",
                "name": "North Field",
                "crop": "Tomato",
                "area": 2.0,
                "growth_stage": "Flowering",
                "sowing_date": "2025-10-12",
            },
        )
        assert create_res.status_code == 201
        assert create_res.json()["crop"] == "Tomato"

        list_res = client.get("/plots?farm_id=farm-1")
        assert list_res.status_code == 200
        assert fake_db.calls[-1]["params"]["farm_id"] == "eq.farm-1"

        patch_res = client.patch("/plots/plot-1", json={"growth_stage": "Fruiting"})
        assert patch_res.status_code == 200

        del_res = client.delete("/plots/plot-1")
        assert del_res.status_code == 204
    finally:
        app.dependency_overrides.clear()
