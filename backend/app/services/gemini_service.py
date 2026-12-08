"""Gemini chat service with two-tier model routing, thinking, truncation recovery, and streaming."""

from __future__ import annotations

import asyncio
import logging
import re
from collections.abc import AsyncIterator
from typing import Any

from fastapi import Depends, HTTPException, status
from google import genai
from google.genai import errors as genai_errors
from google.genai import types

from app.config import Settings, get_settings
from app.farmbrain.context import (
    MAX_CONTEXT_CHARS,
    assemble_farmbrain_context,
    build_conversation_summary,
    build_farm_context,
    build_irrigation_context,
    build_scan_context,
    build_treatment_context,
    build_weather_context,
)
from app.farmbrain.prompts import (
    PROMPT_VERSION,
    SPOKEN_STYLE_INSTRUCTION,
    SYSTEM_INSTRUCTION,
    build_system_instruction,
)

logger = logging.getLogger("cropilot.gemini")

__all__ = [
    "MAX_CONTEXT_CHARS",
    "PROMPT_VERSION",
    "SPOKEN_STYLE_INSTRUCTION",
    "SYSTEM_INSTRUCTION",
    "GeminiChatService",
    "assemble_farmbrain_context",
    "build_conversation_summary",
    "build_farm_context",
    "build_irrigation_context",
    "build_scan_context",
    "build_system_instruction",
    "build_treatment_context",
    "build_weather_context",
    "get_gemini_service",
    "is_rate_limit_error",
    "is_truncated_reply",
    "parse_followups",
    "select_model_tier",
    "wants_image_reinspection",
]

_GREETING_RE = re.compile(
    r"^\s*(hi|hello|hey|vanakkam|namaste|namaskaram|good\s*(morning|afternoon|evening)|"
    r"thanks|thank\s*you|ok|okay|bye|nandri|dhanyavaad|shukriya)[\s!.,?]*$",
    re.IGNORECASE,
)

_AGRONOMY_KEYWORDS = (
    "irrigat",
    "water",
    "spray",
    "disease",
    "pest",
    "spot",
    "yellow",
    "blight",
    "wilt",
    "rot",
    "mildew",
    "borer",
    "aphid",
    "fung",
    "fertilis",
    "fertiliz",
    "urea",
    "npk",
    "dose",
    "nutrient",
    "soil",
    "rain",
    "weather",
    "crop",
    "plot",
    "tomato",
    "rice",
    "paddy",
    "plan",
    "sow",
    "harvest",
    "leaf",
    "leaves",
    "scan",
)

_FOLLOWUP_MARKER = "---FOLLOWUPS---"


def wants_image_reinspection(message: str) -> bool:
    """Return True only when the farmer explicitly asks to look at the scan photo again."""
    m = message.lower()
    verbs = ("look", "check", "inspect", "re-examine", "reexamine", "examine", "see", "view")
    nouns = ("photo", "picture", "image", "pic")
    return any(v in m for v in verbs) and any(n in m for n in nouns)


def select_model_tier(user_message: str, *, has_scan: bool = False) -> str:
    """Route simple greetings/short facts to 'fast' and agronomy/scan queries to 'reasoning'."""
    if has_scan:
        return "reasoning"
    text = user_message.strip()
    if _GREETING_RE.match(text):
        return "fast"
    lowered = text.lower()
    if any(kw in lowered for kw in _AGRONOMY_KEYWORDS):
        return "reasoning"
    if len(text.split()) <= 5 and "?" not in text:
        return "fast"
    return "reasoning"


def is_rate_limit_error(exc: Exception) -> bool:
    """Return True if the Gemini API exception indicates rate-limiting or quota exhaustion."""
    if isinstance(exc, genai_errors.APIError):
        msg_lower = str(exc).lower()
        return exc.code == 429 or "resource_exhausted" in msg_lower or "quota" in msg_lower
    return False


def is_truncated_reply(text: str, finish_reason: Any = None) -> bool:
    """Detect whether a model reply was cut off by token limit or mid-sentence."""
    if finish_reason is not None:
        fr_str = str(finish_reason).upper()
        if "MAX_TOKENS" in fr_str:
            return True
    stripped = text.rstrip()
    if len(stripped) < 40:
        return False
    return stripped[-1] not in ".!?।…\"')*"


def parse_followups(raw_text: str) -> tuple[str, list[str]]:
    """Split optional ---FOLLOWUPS--- block from reply text."""
    if _FOLLOWUP_MARKER not in raw_text:
        return raw_text.strip(), []
    main_part, tail = raw_text.split(_FOLLOWUP_MARKER, 1)
    follow_ups: list[str] = []
    for line in tail.splitlines():
        cleaned = re.sub(r"^\s*(?:[-*•]|\d+[.)])\s*", "", line).strip()
        if cleaned:
            follow_ups.append(cleaned)
        if len(follow_ups) >= 3:
            break
    return main_part.strip(), follow_ups


class GeminiChatService:
    """Calls Google Gemini API with two-tier routing, thinking budget, and streaming."""

    def __init__(self, settings: Settings) -> None:
        self._api_key = settings.gemini_api_key.strip()
        self._fast_model = (settings.gemini_fast_model or settings.gemini_model).strip()
        self._reasoning_model = (settings.gemini_reasoning_model or settings.gemini_model).strip()
        self._temperature = settings.farmbrain_temperature
        self._max_output_tokens = settings.farmbrain_max_output_tokens
        self._spoken_max_output_tokens = settings.farmbrain_spoken_max_output_tokens
        self._thinking_budget = settings.farmbrain_thinking_budget
        self._timeout = settings.farmbrain_timeout_seconds

    def _require_api_key(self) -> None:
        if not self._api_key or self._api_key == "your-gemini-api-key":
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail={
                    "code": "gemini_not_configured",
                    "message": "Server is missing a valid GEMINI_API_KEY.",
                },
            )

    @staticmethod
    def _build_contents(
        *,
        user_message: str,
        history: list[dict[str, Any]],
        image_bytes: bytes | None = None,
        image_mime_type: str = "image/jpeg",
    ) -> list[types.Content]:
        contents: list[types.Content] = []
        for msg in history[-10:]:
            role = "model" if msg.get("role") == "assistant" else "user"
            text = str(msg.get("content") or "").strip()
            if text:
                contents.append(
                    types.Content(role=role, parts=[types.Part.from_text(text=text)])
                )

        user_parts: list[types.Part] = [types.Part.from_text(text=user_message)]
        if image_bytes:
            user_parts.append(
                types.Part.from_bytes(data=image_bytes, mime_type=image_mime_type)
            )
        contents.append(types.Content(role="user", parts=user_parts))
        return contents

    def _build_config(
        self,
        *,
        system_text: str,
        response_style: str,
        tier: str,
    ) -> types.GenerateContentConfig:
        max_tokens = (
            self._spoken_max_output_tokens
            if response_style == "spoken"
            else self._max_output_tokens
        )
        kwargs: dict[str, Any] = {
            "system_instruction": system_text,
            "temperature": self._temperature,
            "max_output_tokens": max_tokens,
        }
        if tier == "reasoning" and self._thinking_budget > 0:
            kwargs["thinking_config"] = types.ThinkingConfig(
                thinking_budget=self._thinking_budget
            )
        return types.GenerateContentConfig(**kwargs)

    def _resolve_models(self, user_message: str, *, has_scan: bool) -> tuple[str, str, str]:
        tier = select_model_tier(user_message, has_scan=has_scan)
        primary = self._reasoning_model if tier == "reasoning" else self._fast_model
        return tier, primary, self._fast_model

    async def generate_reply(
        self,
        *,
        user_message: str,
        farm_context: str,
        history: list[dict[str, Any]],
        image_bytes: bytes | None = None,
        image_mime_type: str = "image/jpeg",
        response_style: str = "default",
        has_scan: bool = False,
        include_followups: bool = False,
        language: str = "en",
    ) -> str:
        self._require_api_key()
        contents = self._build_contents(
            user_message=user_message,
            history=history,
            image_bytes=image_bytes,
            image_mime_type=image_mime_type,
        )
        system_text = build_system_instruction(
            farm_context=farm_context,
            response_style=response_style,
            include_followups=include_followups,
            language=language,
        )
        tier, primary_model, fallback_model = self._resolve_models(
            user_message, has_scan=has_scan or (image_bytes is not None)
        )

        def _call_sync(model_name: str, model_tier: str) -> tuple[str, Any]:
            client = genai.Client(api_key=self._api_key)
            cfg = self._build_config(
                system_text=system_text,
                response_style=response_style,
                tier=model_tier,
            )
            response = client.models.generate_content(
                model=model_name,
                contents=contents,
                config=cfg,
            )
            finish_reason = (
                response.candidates[0].finish_reason
                if getattr(response, "candidates", None)
                else None
            )
            text = (response.text or "").strip()

            main_only, _ = parse_followups(text)
            if is_truncated_reply(main_only, finish_reason) and _FOLLOWUP_MARKER not in text:
                logger.warning(
                    "FarmBrain reply truncated (finish_reason=%s); continuing", finish_reason
                )
                cont_contents = [
                    *contents,
                    types.Content(role="model", parts=[types.Part.from_text(text=text)]),
                    types.Content(
                        role="user",
                        parts=[
                            types.Part.from_text(
                                text=(
                                    "Continue from where you stopped in 1 to 2 short sentences "
                                    "to finish cleanly."
                                )
                            )
                        ],
                    ),
                ]
                cont_resp = client.models.generate_content(
                    model=model_name,
                    contents=cont_contents,
                    config=cfg,
                )
                cont_text = (cont_resp.text or "").strip()
                if cont_text:
                    text = f"{text} {cont_text}".strip()
            return text, finish_reason

        try:
            try:
                reply, _ = await asyncio.wait_for(
                    asyncio.to_thread(_call_sync, primary_model, tier),
                    timeout=self._timeout,
                )
            except (genai_errors.APIError, TimeoutError) as exc:
                is_transient = isinstance(exc, genai_errors.APIError) and exc.code in (429, 503)
                should_fallback = (
                    isinstance(exc, TimeoutError) or is_rate_limit_error(exc) or is_transient
                )
                if should_fallback and primary_model != fallback_model:
                    logger.warning(
                        "Primary model %s failed (%s); falling back to %s",
                        primary_model,
                        type(exc).__name__,
                        fallback_model,
                    )
                    reply, _ = await asyncio.wait_for(
                        asyncio.to_thread(_call_sync, fallback_model, "fast"),
                        timeout=self._timeout,
                    )
                else:
                    raise
        except TimeoutError as exc:
            raise HTTPException(
                status_code=status.HTTP_504_GATEWAY_TIMEOUT,
                detail={
                    "code": "gemini_timeout",
                    "message": "AI took too long to respond. Please retry.",
                },
            ) from exc
        except genai_errors.APIError as exc:
            if is_rate_limit_error(exc):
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

    async def stream_reply(
        self,
        *,
        user_message: str,
        farm_context: str,
        history: list[dict[str, Any]],
        image_bytes: bytes | None = None,
        image_mime_type: str = "image/jpeg",
        response_style: str = "default",
        has_scan: bool = False,
        language: str = "en",
    ) -> AsyncIterator[dict[str, Any]]:
        """Stream reply tokens, withholding the ---FOLLOWUPS--- tail until completion."""
        self._require_api_key()
        contents = self._build_contents(
            user_message=user_message,
            history=history,
            image_bytes=image_bytes,
            image_mime_type=image_mime_type,
        )
        include_followups = response_style != "spoken"
        system_text = build_system_instruction(
            farm_context=farm_context,
            response_style=response_style,
            include_followups=include_followups,
            language=language,
        )
        tier, primary_model, fallback_model = self._resolve_models(
            user_message, has_scan=has_scan or (image_bytes is not None)
        )

        queue: asyncio.Queue[tuple[str, Any]] = asyncio.Queue()
        loop = asyncio.get_running_loop()

        def _produce_stream(model_name: str, model_tier: str) -> None:
            client = genai.Client(api_key=self._api_key)
            cfg = self._build_config(
                system_text=system_text,
                response_style=response_style,
                tier=model_tier,
            )
            for chunk in client.models.generate_content_stream(
                model=model_name,
                contents=contents,
                config=cfg,
            ):
                piece = getattr(chunk, "text", None) or ""
                if piece:
                    loop.call_soon_threadsafe(queue.put_nowait, ("chunk", piece))

        async def _run_producer() -> str:
            try:
                await asyncio.to_thread(_produce_stream, primary_model, tier)
                return primary_model
            except genai_errors.APIError as exc:
                if is_rate_limit_error(exc) and primary_model != fallback_model:
                    logger.warning(
                        "Stream primary model %s rate-limited; falling back to %s",
                        primary_model,
                        fallback_model,
                    )
                    await asyncio.to_thread(_produce_stream, fallback_model, "fast")
                    return fallback_model
                raise

        producer_task = asyncio.create_task(_run_producer())

        def _on_done(task: asyncio.Task[str]) -> None:
            exc = task.exception()
            if exc is not None:
                queue.put_nowait(("error", exc))
            else:
                queue.put_nowait(("eof", task.result()))

        producer_task.add_done_callback(_on_done)

        raw_buffer = ""
        emitted_len = 0
        marker_seen = False
        used_model = primary_model

        while True:
            kind, payload = await asyncio.wait_for(queue.get(), timeout=self._timeout)
            if kind == "error":
                exc = payload
                if is_rate_limit_error(exc):
                    raise HTTPException(
                        status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                        detail={"code": "gemini_rate_limit", "message": "AI is busy, try again"},
                    ) from exc
                raise HTTPException(
                    status_code=status.HTTP_502_BAD_GATEWAY,
                    detail={
                        "code": "gemini_error",
                        "message": "AI service failed to respond. Please try again.",
                    },
                ) from exc
            if kind == "eof":
                used_model = str(payload)
                break

            raw_buffer += str(payload)
            if not marker_seen and include_followups:
                idx = raw_buffer.find(_FOLLOWUP_MARKER)
                if idx != -1:
                    marker_seen = True
                    if idx > emitted_len:
                        yield {"type": "token", "text": raw_buffer[emitted_len:idx]}
                        emitted_len = idx
                else:
                    safe_end = max(emitted_len, len(raw_buffer) - len(_FOLLOWUP_MARKER))
                    if safe_end > emitted_len:
                        yield {"type": "token", "text": raw_buffer[emitted_len:safe_end]}
                        emitted_len = safe_end
            elif not include_followups:
                if len(raw_buffer) > emitted_len:
                    yield {"type": "token", "text": raw_buffer[emitted_len:]}
                    emitted_len = len(raw_buffer)

        clean_reply, follow_ups = parse_followups(raw_buffer)
        if not marker_seen and len(clean_reply) > emitted_len:
            yield {"type": "token", "text": clean_reply[emitted_len:]}

        if not clean_reply:
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail={
                    "code": "gemini_empty_reply",
                    "message": "AI returned an empty response. Please try again.",
                },
            )

        yield {
            "type": "done",
            "reply": clean_reply,
            "follow_ups": follow_ups,
            "model": used_model,
            "tier": tier,
        }


def get_gemini_service(settings: Settings = Depends(get_settings)) -> GeminiChatService:
    return GeminiChatService(settings)
