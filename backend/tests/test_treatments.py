from typing import Any

from fastapi.testclient import TestClient

from app.auth import AuthenticatedUser, get_current_user
from app.main import app
from app.services.crop_doctor_service import VisionScanResult, get_crop_doctor_service
from app.services.gemini_service import SYSTEM_INSTRUCTION, get_gemini_service
from app.supabase_client import get_supabase_client


class FakeSupabaseTreatments:
    def __init__(
        self,
        *,
        guidelines: list[dict[str, Any]] | None = None,
        scans: list[dict[str, Any]] | None = None,
    ) -> None:
        self.guidelines = guidelines or []
        self.scans = scans or []

    async def upload_storage_object(
        self,
        bucket: str,
        object_path: str,
        data: bytes,
        *,
        content_type: str,
        access_token: str,
    ) -> None:
        return None

    async def create_signed_url(
        self,
        bucket: str,
        object_path: str,
        *,
        access_token: str,
        expires_in: int = 3600,
    ) -> str | None:
        return "https://example.com/signed.jpg"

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
        if table == "treatment_guidelines" and method == "GET":
            return list(self.guidelines)
        if table == "scans" and method == "POST" and json_body:
            row = {"created_at": "2026-12-03T10:00:00Z", **json_body}
            self.scans.insert(0, row)
            return [row]
        if table == "scans" and method == "GET":
            return list(self.scans)
        return []


def _fake_user() -> AuthenticatedUser:
    return AuthenticatedUser(
        user_id="user-t-1",
        email="farmer@cropilot.in",
        role="authenticated",
        access_token="jwt-t",
        claims={"sub": "user-t-1"},
    )


def test_scan_matches_treatment_guidelines_with_source() -> None:
    db = FakeSupabaseTreatments(
        guidelines=[
            {
                "id": "tg-1",
                "crop": "Tomato",
                "issue_key": "tomato_early_blight",
                "issue_name": "Early blight",
                "category": "chemical",
                "product_or_method": "Mancozeb 75% WP foliar spray",
                "active_ingredient": "Mancozeb 75% WP",
                "usage_amount_text": "2 g per litre of water",
                "application_frequency": "Repeat twice at 7 to 15-day interval",
                "max_applications": 2,
                "pre_harvest_interval_days": None,
                "safety_notes": "Wear mask and gloves.",
                "source_name": "TNAU Agritech Portal",
                "source_url": "https://agritech.tnau.ac.in",
                "source_year": 2024,
                "review_status": "pending_expert_review",
            }
        ]
    )

    class FakeVision:
        async def analyze_leaf(self, **_: Any) -> VisionScanResult:
            return VisionScanResult(
                is_plant_leaf=True,
                image_quality="good",
                visible_symptoms=["Concentric brown rings on leaf"],
                issue_keys=["tomato_early_blight"],
                possible_issues=["Early blight (Alternaria solani): Concentric rings"],
                general_care_tips=["Remove affected lower leaves"],
                see_expert=False,
            )

    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: db
    app.dependency_overrides[get_crop_doctor_service] = lambda: FakeVision()
    client = TestClient(app)

    try:
        res = client.post(
            "/api/v1/crop-doctor/scan",
            data={"crop": "Tomato"},
            files={"image": ("leaf.jpg", b"\xff\xd8\xff\xe0test-jpeg", "image/jpeg")},
        )
        assert res.status_code == 201
        body = res.json()
        assert body["issue_keys"] == ["tomato_early_blight"]
        assert body["has_pending_review"] is True
        assert body["treatment_message"] is None
        chem = body["treatment_options"]["chemical"]
        assert len(chem) == 1
        assert chem[0]["source_name"] == "TNAU Agritech Portal"
        assert chem[0]["source_url"] == "https://agritech.tnau.ac.in"
        assert chem[0]["usage_amount_text"] == "2 g per litre of water"
        assert len(body["safety_box"]) == 5
    finally:
        app.dependency_overrides.clear()


def test_scan_no_entry_fallback_for_unknown_issue() -> None:
    db = FakeSupabaseTreatments(guidelines=[])

    class UnknownVision:
        async def analyze_leaf(self, **_: Any) -> VisionScanResult:
            return VisionScanResult(
                is_plant_leaf=True,
                image_quality="good",
                visible_symptoms=["Mild edge curling"],
                issue_keys=["unknown"],
                possible_issues=["Unknown: Mild edge curling"],
                general_care_tips=["Check watering"],
                see_expert=False,
            )

    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: db
    app.dependency_overrides[get_crop_doctor_service] = lambda: UnknownVision()
    client = TestClient(app)

    try:
        res = client.post(
            "/api/v1/crop-doctor/scan",
            data={"crop": "Tomato"},
            files={"image": ("leaf.jpg", b"\xff\xd8\xff\xe0test-jpeg", "image/jpeg")},
        )
        assert res.status_code == 201
        body = res.json()
        assert body["treatment_options"] == {"natural": [], "nutrient": [], "chemical": []}
        assert (
            body["treatment_message"]
            == "No verified treatment guidance for this yet. Read the product label."
        )
        assert len(body["general_care_fallback"]) >= 1
    finally:
        app.dependency_overrides.clear()


def test_farmbrain_treatment_grounding_and_refusal_instruction() -> None:
    assert "TREATMENT_REFERENCE" in SYSTEM_INSTRUCTION
    assert "NEVER invent, recall from memory, or estimate any" in SYSTEM_INSTRUCTION

    db = FakeSupabaseTreatments(
        guidelines=[
            {
                "id": "tg-1",
                "crop": "Tomato",
                "issue_key": "tomato_early_blight",
                "issue_name": "Early blight",
                "category": "chemical",
                "product_or_method": "Mancozeb 75% WP foliar spray",
                "usage_amount_text": "2 g per litre of water",
                "application_frequency": "Repeat twice at 7 to 15-day interval",
                "safety_notes": "Wear mask and gloves.",
                "source_name": "TNAU Agritech Portal",
                "source_url": "https://agritech.tnau.ac.in",
                "source_year": 2024,
                "review_status": "pending_expert_review",
            }
        ],
        scans=[
            {
                "id": "scan-eb",
                "crop": "Tomato",
                "created_at": "2026-12-03T09:00:00Z",
                "is_plant_leaf": True,
                "image_quality": "good",
                "issue_keys": ["tomato_early_blight"],
                "visible_symptoms": ["Concentric rings"],
                "possible_issues": ["Early blight"],
                "general_care_tips": ["Prune lower leaves"],
                "see_expert": False,
            }
        ],
    )

    class FakeGemini:
        def __init__(self) -> None:
            self.last_context = ""

        async def generate_reply(self, *, farm_context: str, **_: Any) -> str:
            self.last_context = farm_context
            return "TNAU Agritech Portal lists Mancozeb 75% WP at 2 g per litre of water."

    gemini = FakeGemini()
    app.dependency_overrides[get_current_user] = _fake_user
    app.dependency_overrides[get_supabase_client] = lambda: db
    app.dependency_overrides[get_gemini_service] = lambda: gemini
    client = TestClient(app)

    try:
        res = client.post(
            "/api/v1/farmbrain/chat",
            json={"message": "What treatment can I use?", "scan_id": "scan-eb"},
        )
        assert res.status_code == 200
        assert "TREATMENT_REFERENCE" in gemini.last_context
        assert "Mancozeb 75% WP foliar spray" in gemini.last_context
        assert "TNAU Agritech Portal" in gemini.last_context

        # When scan has no matching entry -> context instructs model not to invent a dose
        db.scans[0]["issue_keys"] = ["unknown"]
        res2 = client.post(
            "/api/v1/farmbrain/chat",
            json={"message": "Give me a chemical dose", "scan_id": "scan-eb"},
        )
        assert res2.status_code == 200
        assert "Do NOT invent any dose or concentration" in gemini.last_context
    finally:
        app.dependency_overrides.clear()
