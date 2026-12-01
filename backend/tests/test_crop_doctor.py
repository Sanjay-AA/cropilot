import json
from typing import Any

import pytest
from fastapi import HTTPException, status
from fastapi.testclient import TestClient

from app.auth import AuthenticatedUser, get_current_user
from app.config import Settings
from app.main import app
from app.services.crop_doctor_service import (
    CropDoctorService,
    VisionScanResult,
    get_crop_doctor_service,
    parse_and_sanitize_vision_json,
)
from app.supabase_client import get_supabase_client


class FakeSupabaseForScan:
    def __init__(self) -> None:
        self.uploaded_paths: list[str] = []
        self.saved_rows: list[dict[str, Any]] = []

    async def upload_storage_object(
        self,
        bucket: str,
        object_path: str,
        data: bytes,
        *,
        content_type: str,
        access_token: str,
    ) -> None:
        self.uploaded_paths.append(f"{bucket}/{object_path}")

    async def create_signed_url(
        self,
        bucket: str,
        object_path: str,
        *,
        access_token: str,
        expires_in: int = 3600,
    ) -> str | None:
        return f"https://example.supabase.co/storage/v1/object/sign/{bucket}/{object_path}?token=abc"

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
        if method == "POST" and table == "scans" and json_body:
            self.saved_rows.append(json_body)
            return [json_body]
        if method == "GET" and table == "scans":
            return self.saved_rows
        return []


class FakeVisionService:
    def __init__(
        self,
        *,
        result: VisionScanResult | None = None,
        error: HTTPException | None = None,
    ) -> None:
        self.result = result
        self.error = error

    async def analyze_leaf(
        self,
        *,
        image_bytes: bytes,
        crop: str,
        mime_type: str = "image/jpeg",
    ) -> VisionScanResult:
        if self.error is not None:
            raise self.error
        assert self.result is not None
        return self.result


def _fake_user() -> AuthenticatedUser:
    return AuthenticatedUser(
        user_id="user-vision-1",
        email="farmer@cropilot.in",
        role="authenticated",
        access_token="jwt-123",
        claims={"sub": "user-vision-1"},
    )


def test_crop_doctor_scan_valid_result() -> None:
    db = FakeSupabaseForScan()
    vision = FakeVisionService(
        result=VisionScanResult(
            is_plant_leaf=True,
            image_quality="good",
            visible_symptoms=["Yellowing leaf margins"],
            possible_issues=["Possible nitrogen stress"],
            general_care_tips=["Check soil moisture"],
            see_expert=True,
            see_expert_reason="Consult your local KVK if yellowing spreads.",
        )
    )
    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: db
    app.dependency_overrides[get_crop_doctor_service] = lambda: vision
    client = TestClient(app)

    try:
        res = client.post(
            "/api/v1/crop-doctor/scan",
            data={"crop": "Tomato"},
            files={"image": ("leaf.jpg", b"fake-jpeg-bytes", "image/jpeg")},
        )
        assert res.status_code == 201
        body = res.json()
        assert body["crop"] == "Tomato"
        assert body["is_plant_leaf"] is True
        assert body["disclaimer"] == "AI-suggested, not a confirmed diagnosis"
        assert body["image_url"].startswith("https://example.supabase.co/storage/v1/object/sign/")
        assert db.uploaded_paths[0].startswith("scans/user-vision-1/")
        assert len(db.saved_rows) == 1
    finally:
        app.dependency_overrides.clear()


def test_parse_non_leaf_and_poor_quality_safety() -> None:
    non_leaf = parse_and_sanitize_vision_json(
        json.dumps(
            {
                "is_plant_leaf": False,
                "image_quality": "good",
                "visible_symptoms": ["Table"],
                "possible_issues": ["Blight"],
                "general_care_tips": ["Spray"],
                "see_expert": True,
                "see_expert_reason": "Something",
            }
        )
    )
    assert non_leaf.is_plant_leaf is False
    assert non_leaf.possible_issues == []
    assert non_leaf.see_expert is False

    poor = parse_and_sanitize_vision_json(
        json.dumps(
            {
                "is_plant_leaf": True,
                "image_quality": "poor",
                "visible_symptoms": ["Blurry"],
                "possible_issues": ["Blight"],
                "general_care_tips": [],
                "see_expert": True,
            }
        )
    )
    assert poor.image_quality == "poor"
    assert poor.possible_issues == []
    assert poor.see_expert is False


@pytest.mark.anyio
async def test_crop_doctor_invalid_json_retries_once(monkeypatch) -> None:
    service = CropDoctorService(
        Settings(gemini_api_key="test-key", gemini_model="gemini-3.5-flash-lite")
    )
    calls = {"count": 0}

    async def fake_call(*_args: Any) -> str:
        calls["count"] += 1
        return "not valid json"

    monkeypatch.setattr(service, "_call_gemini_once", fake_call)
    with pytest.raises(HTTPException) as exc_info:
        await service.analyze_leaf(image_bytes=b"123", crop="Tomato")
    assert calls["count"] == 2
    assert exc_info.value.status_code == 502
    assert exc_info.value.detail["code"] == "gemini_invalid_json"


def test_crop_doctor_timeout_and_rate_limit() -> None:
    db = FakeSupabaseForScan()
    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: db
    client = TestClient(app)

    try:
        app.dependency_overrides[get_crop_doctor_service] = lambda: FakeVisionService(
            error=HTTPException(
                status_code=status.HTTP_504_GATEWAY_TIMEOUT,
                detail={"code": "gemini_timeout", "message": "Leaf scan timed out. Please retry."},
            )
        )
        timeout_res = client.post(
            "/api/v1/crop-doctor/scan",
            data={"crop": "Tomato"},
            files={"image": ("leaf.jpg", b"123", "image/jpeg")},
        )
        assert timeout_res.status_code == 504
        assert timeout_res.json()["error"]["code"] == "gemini_timeout"

        app.dependency_overrides[get_crop_doctor_service] = lambda: FakeVisionService(
            error=HTTPException(
                status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                detail={"code": "gemini_rate_limit", "message": "AI is busy, try again"},
            )
        )
        rate_res = client.post(
            "/api/v1/crop-doctor/scan",
            data={"crop": "Tomato"},
            files={"image": ("leaf.jpg", b"123", "image/jpeg")},
        )
        assert rate_res.status_code == 429
        assert rate_res.json()["error"]["message"] == "AI is busy, try again"
    finally:
        app.dependency_overrides.clear()
