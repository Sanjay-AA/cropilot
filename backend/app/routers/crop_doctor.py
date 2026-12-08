import uuid

from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile, status

from app.auth import AuthenticatedUser, get_current_user
from app.i18n import resolve_language
from app.schemas import ScanResultOut, TreatmentOptionsGrouped
from app.services.crop_doctor_service import CropDoctorService, get_crop_doctor_service
from app.services.demo_service import table_name
from app.services.treatment_service import match_treatments_for_scan
from app.supabase_client import SupabaseRestClient, get_supabase_client

router = APIRouter(prefix="/api/v1/crop-doctor", tags=["crop-doctor"])

MAX_IMAGE_BYTES = 5 * 1024 * 1024  # 5 MB
SCANS_BUCKET = "scans"


def _detect_image_mime(image_bytes: bytes, declared_type: str | None) -> str | None:
    """Detect JPEG/PNG/WebP from magic bytes when clients send application/octet-stream."""
    if image_bytes.startswith(b"\xff\xd8\xff"):
        return "image/jpeg"
    if image_bytes.startswith(b"\x89PNG\r\n\x1a\n"):
        return "image/png"
    if len(image_bytes) >= 12 and image_bytes[:4] == b"RIFF" and image_bytes[8:12] == b"WEBP":
        return "image/webp"
    ct = (declared_type or "").lower()
    if ct in ("image/jpeg", "image/jpg"):
        return "image/jpeg"
    if ct in ("image/png", "image/webp"):
        return ct
    return None


def _row_to_scan_out(
    row: dict,
    signed_url: str | None,
    treatments: dict | None = None,
) -> ScanResultOut:
    t = treatments or {}
    return ScanResultOut(
        id=str(row.get("id", "")),
        crop=str(row.get("crop", "General")),
        image_path=row.get("image_path"),
        image_url=signed_url,
        is_plant_leaf=row.get("is_plant_leaf"),
        image_quality=row.get("image_quality"),
        visible_symptoms=row.get("visible_symptoms") or [],
        issue_keys=row.get("issue_keys") or [],
        possible_issues=row.get("possible_issues") or [],
        general_care_tips=row.get("general_care_tips") or [],
        see_expert=bool(row.get("see_expert", False)),
        see_expert_reason=row.get("see_expert_reason"),
        source_label=row.get("source_label") or "gemini",
        treatment_options=TreatmentOptionsGrouped(**(t.get("treatment_options") or {})),
        has_pending_review=bool(t.get("has_pending_review", False)),
        treatment_message=t.get("treatment_message"),
        general_care_fallback=t.get("general_care_fallback") or [],
        safety_box=t.get("safety_box") or [],
        created_at=row.get("created_at"),
    )


@router.get("/scans", response_model=list[ScanResultOut])
async def list_scans(
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
    lang: str = Depends(resolve_language),
) -> list[ScanResultOut]:
    rows = await db.request(
        "GET",
        table_name(user, "scans"),
        access_token=user.access_token,
        params={"select": "*", "order": "created_at.desc", "limit": "25"},
    )
    results: list[ScanResultOut] = []
    for row in rows:
        path = row.get("image_path")
        signed_url = (
            await db.create_signed_url(SCANS_BUCKET, path, access_token=user.access_token)
            if isinstance(path, str) and path
            else None
        )
        treatments = await match_treatments_for_scan(
            db,
            crop=str(row.get("crop") or ""),
            issue_keys=row.get("issue_keys") or [],
            access_token=user.access_token,
            lang=lang,
        )
        results.append(_row_to_scan_out(row, signed_url, treatments))
    return results


@router.post("/scan", response_model=ScanResultOut, status_code=status.HTTP_201_CREATED)
async def scan_leaf(
    crop: str = Form(..., min_length=1, max_length=60),
    image: UploadFile = File(...),
    user: AuthenticatedUser = Depends(get_current_user),
    db: SupabaseRestClient = Depends(get_supabase_client),
    vision: CropDoctorService = Depends(get_crop_doctor_service),
    lang: str = Depends(resolve_language),
) -> ScanResultOut:
    image_bytes = await image.read()
    if not image_bytes:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={"code": "empty_image", "message": "Uploaded image is empty."},
        )
    if len(image_bytes) > MAX_IMAGE_BYTES:
        raise HTTPException(
            status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
            detail={
                "code": "image_too_large",
                "message": "Image exceeds the 5 MB limit.",
            },
        )

    mime_type = _detect_image_mime(image_bytes, image.content_type)
    if mime_type is None:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "code": "invalid_image_type",
                "message": "Please upload a JPEG, PNG, or WebP image.",
            },
        )

    scan_id = str(uuid.uuid4())
    object_path = (
        f"demo/{user.user_id}/{scan_id}.jpg"
        if user.is_demo
        else f"{user.user_id}/{scan_id}.jpg"
    )

    # 1. Store image in private Supabase Storage bucket 'scans' under {user_id}/{scan_id}.jpg
    await db.upload_storage_object(
        SCANS_BUCKET,
        object_path,
        image_bytes,
        content_type=mime_type,
        access_token=user.access_token,
    )

    # 2. Analyze leaf with Gemini Vision (retries once on invalid JSON)
    if isinstance(vision, CropDoctorService):
        result = await vision.analyze_leaf(
            image_bytes=image_bytes,
            crop=crop.strip(),
            mime_type=mime_type,
            language=lang,
        )
    else:
        result = await vision.analyze_leaf(
            image_bytes=image_bytes,
            crop=crop.strip(),
            mime_type=mime_type,
        )

    # 3. Save structured scan record in public.scans or demo_scans (no numeric confidence)
    scan_body: dict = {
        "id": scan_id,
        "user_id": user.user_id,
        "crop": crop.strip(),
        "image_path": object_path,
        "is_plant_leaf": result.is_plant_leaf,
        "image_quality": result.image_quality,
        "visible_symptoms": result.visible_symptoms,
        "issue_keys": result.issue_keys,
        "possible_issues": result.possible_issues,
        "general_care_tips": result.general_care_tips,
        "see_expert": result.see_expert,
        "see_expert_reason": result.see_expert_reason,
        "source_label": "demo" if user.is_demo else "gemini",
    }
    if user.is_demo:
        scan_body["is_demo"] = True

    saved_rows = await db.request(
        "POST",
        table_name(user, "scans"),
        access_token=user.access_token,
        json_body=scan_body,
        prefer="return=representation",
    )

    row = saved_rows[0] if saved_rows else {
        "id": scan_id,
        "crop": crop.strip(),
        "image_path": object_path,
        **result.model_dump(),
        "source_label": "demo" if user.is_demo else "gemini",
    }
    signed_url = await db.create_signed_url(
        SCANS_BUCKET, object_path, access_token=user.access_token
    )
    treatments = await match_treatments_for_scan(
        db,
        crop=crop.strip(),
        issue_keys=result.issue_keys,
        access_token=user.access_token,
        lang=lang,
    )
    return _row_to_scan_out(row, signed_url, treatments)
