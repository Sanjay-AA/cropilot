"""Request language resolution helpers (en / ta / hi)."""

from __future__ import annotations

from fastapi import Header, Query

SUPPORTED_LANGUAGES = ("en", "ta", "hi")


def normalize_language(raw: str | None) -> str | None:
    """Extract a supported 2-letter language code ('en', 'ta', 'hi') from a tag or header."""
    if not raw:
        return None
    for part in raw.split(","):
        token = part.split(";")[0].strip().lower()
        if not token:
            continue
        base = token.split("-")[0].split("_")[0]
        if base in SUPPORTED_LANGUAGES:
            return base
    return None


def resolve_language(
    lang: str | None = Query(default=None),
    accept_language: str | None = Header(default=None, alias="Accept-Language"),
) -> str:
    """Resolve request language from ?lang= query param, Accept-Language header, or default 'en'."""
    return normalize_language(lang) or normalize_language(accept_language) or "en"
