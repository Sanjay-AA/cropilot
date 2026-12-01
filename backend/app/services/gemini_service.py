import asyncio
from typing import Any

from fastapi import Depends, HTTPException, status
from google import genai
from google.genai import errors as genai_errors
from google.genai import types

from app.config import Settings, get_settings

SYSTEM_INSTRUCTION = (
    "You are FarmBrain, an agriculture assistant for Indian farmers.\n"
    "Follow these rules strictly:\n"
    "1. Answer in the same language the user writes in.\n"
    "2. Be practical and short. If unsure, say you don't know.\n"
    "3. Never give pesticide, fungicide, or fertilizer doses or mixing rates, "
    "and never name a specific product dose.\n"
    "4. For disease or pest problems that need treatment, recommend visiting the "
    "local Krishi Vigyan Kendra (KVK) or agriculture officer.\n"
    "5. If the user has no farm or plots registered yet, clearly say so and answer generally.\n"
    "6. Weather is not connected yet, so never mention or claim live weather data.\n"
    "7. Handle greetings naturally.\n"
    "8. Politely refuse non-agriculture requests."
)


def build_farm_context(farms: list[dict[str, Any]], plots: list[dict[str, Any]]) -> str:
    """Summarize the user's registered farm and plots for Gemini context."""
    if not farms:
        return "Farm Context: The user has no registered farm or plots yet."

    farm = farms[0]
    farm_name = farm.get("name") or "Unnamed Farm"
    location = farm.get("location") or "Location not set"
    area = farm.get("total_area")
    unit = farm.get("area_unit") or "acres"
    area_str = f"{area} {unit}" if area is not None else "Area not set"

    lines = [f"Farm Context: {farm_name} ({location}, {area_str})."]
    if not plots:
        lines.append("Plots: No plots added yet.")
    else:
        lines.append("Plots:")
        for p in plots:
            p_name = p.get("name") or "Plot"
            crop = p.get("crop") or "Unknown crop"
            p_area = p.get("area")
            p_unit = p.get("area_unit") or "acres"
            stage = p.get("growth_stage") or "Unknown stage"
            sowing = p.get("sowing_date") or "Not set"
            lines.append(
                f"- {p_name}: {crop}, {p_area} {p_unit}, stage={stage}, sowing_date={sowing}"
            )
    return "\n".join(lines)


class GeminiChatService:
    """Calls Google Gemini API on the backend with a strict 20-second timeout."""

    def __init__(self, settings: Settings) -> None:
        self._api_key = settings.gemini_api_key.strip()
        self._model = settings.gemini_model.strip()

    async def generate_reply(
        self,
        *,
        user_message: str,
        farm_context: str,
        history: list[dict[str, Any]],
    ) -> str:
        if not self._api_key or self._api_key == "your-gemini-api-key":
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail={
                    "code": "gemini_not_configured",
                    "message": "Server is missing a valid GEMINI_API_KEY.",
                },
            )

        contents: list[types.Content] = []
        for msg in history[-10:]:
            role = "model" if msg.get("role") == "assistant" else "user"
            text = str(msg.get("content") or "").strip()
            if text:
                contents.append(
                    types.Content(role=role, parts=[types.Part.from_text(text=text)])
                )

        contents.append(
            types.Content(role="user", parts=[types.Part.from_text(text=user_message)])
        )

        system_text = f"{SYSTEM_INSTRUCTION}\n\n{farm_context}"
        config = types.GenerateContentConfig(
            system_instruction=system_text,
            temperature=0.4,
            max_output_tokens=600,
        )

        def _call_sync() -> str:
            client = genai.Client(api_key=self._api_key)
            response = client.models.generate_content(
                model=self._model,
                contents=contents,
                config=config,
            )
            return (response.text or "").strip()

        try:
            reply = await asyncio.wait_for(asyncio.to_thread(_call_sync), timeout=20.0)
        except TimeoutError as exc:
            raise HTTPException(
                status_code=status.HTTP_504_GATEWAY_TIMEOUT,
                detail={
                    "code": "gemini_timeout",
                    "message": "AI took too long to respond. Please retry.",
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
                    "message": "AI service failed to respond. Please try again.",
                },
            ) from exc
        except Exception as exc:
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail={
                    "code": "gemini_error",
                    "message": "AI service failed to respond. Please try again.",
                },
            ) from exc

        if not reply:
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail={
                    "code": "gemini_empty_reply",
                    "message": "AI returned an empty response. Please try again.",
                },
            )
        return reply


def get_gemini_service(settings: Settings = Depends(get_settings)) -> GeminiChatService:
    return GeminiChatService(settings)
