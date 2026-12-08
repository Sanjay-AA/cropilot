import asyncio
import json
from typing import Any, Literal

from fastapi import Depends, HTTPException, status
from google import genai
from google.genai import errors as genai_errors
from google.genai import types
from pydantic import BaseModel, Field, ValidationError

from app.config import Settings, get_settings
from app.treatment_vocabulary import all_valid_issue_keys, allowed_issue_keys_for_crop

VISION_SYSTEM_INSTRUCTION = (
    "You are Crop Doctor, a visual plant inspection assistant for Indian farmers.\n"
    "Analyze the provided image for the specified crop and return ONLY valid JSON.\n"
    "Safety rules:\n"
    "1. NEVER include numeric confidence scores or percentages.\n"
    "2. NEVER name specific pesticide, fungicide, or fertilizer products with doses "
    "or mixing rates.\n"
    "3. NEVER claim a disease is confirmed; only list possible visual issues.\n"
    "4. If the image is NOT a plant leaf, set is_plant_leaf=false and do not guess.\n"
    "5. If the image is blurry, dark, or too far away, set image_quality='poor' and do not guess.\n"
    "6. Set see_expert=true ONLY when symptoms look severe or widespread, and explain why.\n"
    "7. For possible_issues, pick ONLY from the allowed issue_keys provided in the user prompt. "
    "Use 'unknown' when nothing fits.\n"
    "Required JSON schema:\n"
    "{\n"
    '  "is_plant_leaf": boolean,\n'
    '  "image_quality": "good" | "poor",\n'
    '  "visible_symptoms": [short strings],\n'
    '  "possible_issues": [{"issue_key": string, "reason": "short observed-symptoms reason"}],\n'
    '  "general_care_tips": [up to 4 short strings],\n'
    '  "see_expert": boolean,\n'
    '  "see_expert_reason": string or null\n'
    "}"
)


class VisionScanResult(BaseModel):
    is_plant_leaf: bool
    image_quality: Literal["good", "poor"]
    visible_symptoms: list[str] = Field(default_factory=list)
    issue_keys: list[str] = Field(default_factory=list)
    possible_issues: list[str] = Field(default_factory=list)
    general_care_tips: list[str] = Field(default_factory=list)
    see_expert: bool = False
    see_expert_reason: str | None = None


def _clean_string_list(items: Any, *, limit: int) -> list[str]:
    if not isinstance(items, list):
        return []
    cleaned = [str(item).strip() for item in items if str(item).strip()]
    return cleaned[:limit]


def _parse_possible_issues(
    raw_items: Any, *, crop: str = ""
) -> tuple[list[str], list[str]]:
    if not isinstance(raw_items, list):
        return [], []
    valid_keys = all_valid_issue_keys()
    vocab = allowed_issue_keys_for_crop(crop)
    issue_keys: list[str] = []
    display_issues: list[str] = []

    for item in raw_items[:3]:
        if isinstance(item, dict):
            raw_key = str(item.get("issue_key") or "unknown").strip().lower()
            key = raw_key if raw_key in valid_keys else "unknown"
            reason = str(item.get("reason") or "").strip()
            label = vocab.get(key) or key.replace("_", " ").title()
            text = f"{label}: {reason}" if reason else label
            if key not in issue_keys:
                issue_keys.append(key)
            if text:
                display_issues.append(text)
        else:
            s = str(item).strip()
            if s:
                if s.lower() in valid_keys:
                    k = s.lower()
                    if k not in issue_keys:
                        issue_keys.append(k)
                    display_issues.append(vocab.get(k) or k)
                else:
                    if "unknown" not in issue_keys:
                        issue_keys.append("unknown")
                    display_issues.append(s)

    return issue_keys, display_issues


def parse_and_sanitize_vision_json(raw_text: str, *, crop: str = "") -> VisionScanResult:
    """Parse Gemini JSON output strictly and enforce safety & length rules."""
    text = raw_text.strip()
    if text.startswith("```"):
        # Strip optional markdown code fences if present
        lines = text.splitlines()
        if len(lines) >= 3:
            text = "\n".join(lines[1:-1]).strip()

    data = json.loads(text)
    if not isinstance(data, dict):
        raise ValueError("JSON root must be an object")

    # Normalize see_expert if Gemini nested it as {"needed": ..., "reason": ...}
    raw_see_expert = data.get("see_expert")
    see_expert_bool = bool(raw_see_expert)
    see_expert_reason = data.get("see_expert_reason")
    if isinstance(raw_see_expert, dict):
        see_expert_bool = bool(raw_see_expert.get("needed", False))
        see_expert_reason = raw_see_expert.get("reason") or see_expert_reason

    issue_keys, display_issues = _parse_possible_issues(data.get("possible_issues"), crop=crop)

    result = VisionScanResult(
        is_plant_leaf=bool(data["is_plant_leaf"]),
        image_quality=data["image_quality"],
        visible_symptoms=_clean_string_list(data.get("visible_symptoms"), limit=6),
        issue_keys=issue_keys,
        possible_issues=display_issues,
        general_care_tips=_clean_string_list(data.get("general_care_tips"), limit=4),
        see_expert=see_expert_bool,
        see_expert_reason=str(see_expert_reason).strip() if see_expert_reason else None,
    )

    # Safety rule: never guess issues if it's not a leaf or image quality is poor.
    if not result.is_plant_leaf:
        return VisionScanResult(
            is_plant_leaf=False,
            image_quality=result.image_quality,
            visible_symptoms=[],
            issue_keys=[],
            possible_issues=[],
            general_care_tips=[
                "This image does not appear to show a plant leaf.",
                "Please take a close, clear photo of a single leaf in natural daylight.",
            ],
            see_expert=False,
            see_expert_reason=None,
        )

    if result.image_quality == "poor":
        return VisionScanResult(
            is_plant_leaf=True,
            image_quality="poor",
            visible_symptoms=result.visible_symptoms[:2],
            issue_keys=[],
            possible_issues=[],
            general_care_tips=[
                "The image quality is too poor for reliable inspection.",
                "Capture the leaf in bright natural light with the affected area in focus.",
            ],
            see_expert=False,
            see_expert_reason=None,
        )

    return result


class CropDoctorService:
    """Calls Gemini Vision on the backend with JSON validation and 1 retry."""

    def __init__(self, settings: Settings) -> None:
        self._api_key = settings.gemini_api_key.strip()
        self._model = settings.gemini_model.strip()

    async def _call_gemini_once(
        self,
        image_bytes: bytes,
        mime_type: str,
        crop: str,
        language: str = "en",
    ) -> str:
        vocab = allowed_issue_keys_for_crop(crop)
        vocab_lines = "\n".join(f"- {k}: {v}" for k, v in vocab.items())
        lang_instruction = {
            "ta": (
                "Write visible_symptoms, possible_issues[].reason, general_care_tips, and "
                "see_expert_reason in simple everyday Tamil (Tamil script) using Western digits. "
                "Keep issue_key and image_quality in English exactly as specified."
            ),
            "hi": (
                "Write visible_symptoms, possible_issues[].reason, general_care_tips, and "
                "see_expert_reason in simple everyday Hindi (Devanagari script) using Western "
                "digits. Keep issue_key and image_quality in English exactly as specified."
            ),
        }.get(
            language,
            "Write visible_symptoms, possible_issues[].reason, general_care_tips, and "
            "see_expert_reason in clear, simple English.",
        )
        prompt = (
            f"Selected crop: {crop}. Inspect this leaf image and return JSON only.\n"
            f"{lang_instruction}\n"
            f"Allowed issue_keys for {crop}:\n{vocab_lines}"
        )
        contents = [
            types.Content(
                role="user",
                parts=[
                    types.Part.from_text(text=prompt),
                    types.Part.from_bytes(data=image_bytes, mime_type=mime_type),
                ],
            )
        ]
        config = types.GenerateContentConfig(
            system_instruction=VISION_SYSTEM_INSTRUCTION,
            response_mime_type="application/json",
            temperature=0.2,
            max_output_tokens=600,
        )

        def _sync() -> str:
            client = genai.Client(api_key=self._api_key)
            response = client.models.generate_content(
                model=self._model,
                contents=contents,
                config=config,
            )
            return (response.text or "").strip()

        return await asyncio.wait_for(asyncio.to_thread(_sync), timeout=25.0)

    async def analyze_leaf(
        self,
        *,
        image_bytes: bytes,
        crop: str,
        mime_type: str = "image/jpeg",
        language: str = "en",
    ) -> VisionScanResult:
        if not self._api_key or self._api_key == "your-gemini-api-key":
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail={
                    "code": "gemini_not_configured",
                    "message": "Server is missing a valid GEMINI_API_KEY.",
                },
            )

        last_parse_error: Exception | None = None
        for _attempt in range(2):
            try:
                raw_text = await self._call_gemini_once(
                    image_bytes, mime_type, crop, language
                )
            except TimeoutError as exc:
                raise HTTPException(
                    status_code=status.HTTP_504_GATEWAY_TIMEOUT,
                    detail={
                        "code": "gemini_timeout",
                        "message": "Leaf scan timed out. Please retry.",
                    },
                ) from exc
            except genai_errors.APIError as exc:
                msg_lower = str(exc).lower()
                if exc.code == 429 or "resource_exhausted" in msg_lower or "quota" in msg_lower:
                    raise HTTPException(
                        status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                        detail={
                            "code": "gemini_rate_limit",
                            "message": "AI is busy, try again",
                        },
                    ) from exc
                raise HTTPException(
                    status_code=status.HTTP_502_BAD_GATEWAY,
                    detail={
                        "code": "gemini_error",
                        "message": "AI vision service failed. Please try again.",
                    },
                ) from exc
            except Exception as exc:
                raise HTTPException(
                    status_code=status.HTTP_502_BAD_GATEWAY,
                    detail={
                        "code": "gemini_error",
                        "message": "AI vision service failed. Please try again.",
                    },
                ) from exc

            try:
                return parse_and_sanitize_vision_json(raw_text, crop=crop)
            except (json.JSONDecodeError, KeyError, ValueError, ValidationError) as exc:
                last_parse_error = exc
                continue

        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail={
                "code": "gemini_invalid_json",
                "message": "AI returned an invalid inspection format. Please retry.",
                "details": str(last_parse_error) if last_parse_error else None,
            },
        )


def get_crop_doctor_service(settings: Settings = Depends(get_settings)) -> CropDoctorService:
    return CropDoctorService(settings)
