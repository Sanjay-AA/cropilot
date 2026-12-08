"""Unit tests for Feature C: Accept-Language, FarmBrain/CropDoctor i18n,
treatment translations, and irrigation reason codes.
"""

from __future__ import annotations

import asyncio
from types import SimpleNamespace
from typing import Any

from fastapi.testclient import TestClient

from app.auth import AuthenticatedUser, get_current_user
from app.config import Settings
from app.farmbrain.prompts import build_system_instruction
from app.i18n import normalize_language
from app.main import app
from app.services.crop_doctor_service import CropDoctorService
from app.services.irrigation_engine import compute_plot_recommendation
from app.services.treatment_service import fetch_matching_guidelines


def test_normalize_language_and_prompt_injection() -> None:
    assert normalize_language("ta-IN,ta;q=0.9,en;q=0.8") == "ta"
    assert normalize_language("hi") == "hi"
    assert normalize_language("fr-FR") is None

    ta_prompt = build_system_instruction(farm_context="FARM:\n- Test", language="ta")
    assert "Reply in Tamil using Tamil script" in ta_prompt
    assert "Western digits" in ta_prompt

    hi_prompt = build_system_instruction(farm_context="FARM:\n- Test", language="hi")
    assert "Reply in Hindi using Devanagari script" in hi_prompt


def test_crop_doctor_passes_language_and_keeps_issue_key_neutral(monkeypatch: Any) -> None:
    captured_prompts: list[str] = []

    class FakeModels:
        def generate_content(self, *, model: str, contents: Any, config: Any) -> Any:
            captured_prompts.append(contents[0].parts[0].text)
            return SimpleNamespace(
                text=(
                    '{"is_plant_leaf": true, "image_quality": "good", '
                    '"visible_symptoms": ["இலைகளில் பழுப்பு புள்ளிகள்"], '
                    '"possible_issues": [{"issue_key": "tomato_early_blight", '
                    '"reason": "கீழ் இலைகளில் வட்டப் புள்ளிகள்"}], '
                    '"general_care_tips": ["பாதிக்கப்பட்ட இலைகளை அகற்றவும்"], '
                    '"see_expert": false, "see_expert_reason": null}'
                )
            )

    class FakeClient:
        def __init__(self, api_key: str) -> None:
            self.models = FakeModels()

    monkeypatch.setattr("app.services.crop_doctor_service.genai.Client", FakeClient)

    svc = CropDoctorService(Settings(gemini_api_key="test-key-123"))
    res = asyncio.run(
        svc.analyze_leaf(
            image_bytes=b"\xff\xd8\xff\xe0fake",
            crop="Tomato",
            mime_type="image/jpeg",
            language="ta",
        )
    )
    assert "Tamil (Tamil script)" in captured_prompts[0]
    assert res.issue_keys == ["tomato_early_blight"]
    assert res.image_quality == "good"
    assert "இலைகளில் பழுப்பு புள்ளிகள்" in res.visible_symptoms[0]


def test_treatment_guideline_translations_status_and_fallback() -> None:
    class FakeDB:
        async def request(
            self,
            method: str,
            table: str,
            *,
            access_token: str,
            params: dict[str, str] | None = None,
            json_body: Any = None,
            prefer: str | None = None,
        ) -> list[dict[str, Any]]:
            if table == "treatment_guidelines":
                return [
                    {
                        "id": "g-1",
                        "crop": "Tomato",
                        "issue_key": "early_blight",
                        "issue_name": "Early blight",
                        "category": "chemical",
                        "product_or_method": "Mancozeb 75% WP",
                        "usage_amount_text": "2 g per litre",
                        "application_frequency": "Every 10 days",
                        "safety_notes": "Wear gloves and mask.",
                        "source_name": "TNAU",
                        "source_year": 2024,
                        "review_status": "reviewed",
                    },
                    {
                        "id": "g-2",
                        "crop": "Tomato",
                        "issue_key": "early_blight",
                        "issue_name": "Early blight",
                        "category": "natural",
                        "product_or_method": "Neem oil",
                        "usage_amount_text": "3 ml per litre",
                        "application_frequency": "Weekly",
                        "safety_notes": "Spray in evening.",
                        "source_name": "TNAU",
                        "source_year": 2024,
                        "review_status": "reviewed",
                    },
                ]
            if table == "treatment_guideline_translations":
                return [
                    {
                        "guideline_id": "g-1",
                        "lang": "ta",
                        "product_or_method": "Mancozeb 75% WP",
                        "usage_amount_text": "1 லிட்டருக்கு 2 g",
                        "application_frequency": "10 நாட்களுக்கு ஒருமுறை",
                        "safety_notes": "கையுறை மற்றும் முகக்கவசம் அணியவும்.",
                        "review_status": "pending_review",
                    }
                ]
            return []

    rows = asyncio.run(
        fetch_matching_guidelines(
            FakeDB(),  # type: ignore[arg-type]
            crop="Tomato",
            issue_keys=["early_blight"],
            access_token="jwt",
            lang="ta",
        )
    )
    assert len(rows) == 2
    by_id = {r["id"]: r for r in rows}
    assert by_id["g-1"]["translation_status"] == "pending_review"
    assert "2 g" in by_id["g-1"]["usage_amount_text"]
    assert by_id["g-2"]["translation_status"] == "english_only"
    assert by_id["g-2"]["product_or_method"] == "Neem oil"


def test_irrigation_reason_codes() -> None:
    missing = compute_plot_recommendation(
        plot=None,
        soil_type="loam",
        weather={"source": "unavailable", "has_coordinates": False},
    )
    assert missing["reason_code"] == "irr_missing_inputs"

    not_needed = compute_plot_recommendation(
        plot={"id": "p1", "name": "North", "crop": "Tomato", "growth_stage": "flowering"},
        soil_type="loam",
        weather={
            "source": "live",
            "stale": False,
            "has_coordinates": True,
            "past_3_days_rain_mm": 30.0,
            "current": {"et0_today_mm": 3.0},
            "daily": [{"precipitation_sum_mm": 10.0}],
        },
    )
    assert not_needed["status"] == "not_needed"
    assert not_needed["reason_code"] == "irr_rain_covers_need"
    assert not_needed["reason_params"]["crop"] == "Tomato"

    today_rec = compute_plot_recommendation(
        plot={"id": "p1", "name": "North", "crop": "Tomato", "growth_stage": "flowering"},
        soil_type="sandy",
        weather={
            "source": "live",
            "stale": False,
            "has_coordinates": True,
            "past_3_days_rain_mm": 0.0,
            "current": {"et0_today_mm": 7.0},
            "daily": [{"precipitation_sum_mm": 0.0}],
        },
    )
    assert today_rec["status"] == "today"
    assert today_rec["reason_code"] == "irr_today_deficit"
    assert today_rec["reason_params"]["stage"] == "flowering"


def test_profile_preferences_endpoints() -> None:
    class FakeDB:
        def __init__(self) -> None:
            self.row = {"preferred_language": "ta", "theme_mode": "dark"}

        async def request(self, method: str, table: str, **kwargs: Any) -> list[dict[str, Any]]:
            if method == "GET":
                return [self.row]
            if method == "PATCH" and kwargs.get("json_body"):
                self.row.update(kwargs["json_body"])
                return [self.row]
            return []

    db = FakeDB()
    app.dependency_overrides[get_current_user] = lambda: AuthenticatedUser(
        user_id="u-1", email="f@cropilot.in", role="authenticated", access_token="jwt", claims={}
    )
    from app.supabase_client import get_supabase_client

    app.dependency_overrides[get_supabase_client] = lambda: db
    client = TestClient(app)
    try:
        r1 = client.get("/api/v1/profile/preferences")
        assert r1.status_code == 200
        assert r1.json()["preferred_language"] == "ta"

        r2 = client.patch("/api/v1/profile/preferences", json={"preferred_language": "hi"})
        assert r2.status_code == 200
        assert r2.json()["preferred_language"] == "hi"
    finally:
        app.dependency_overrides.clear()
