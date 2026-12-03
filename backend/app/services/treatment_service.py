"""Curated treatment guideline matching and safety metadata."""

from __future__ import annotations

from typing import Any

from app.supabase_client import SupabaseRestClient

NO_GUIDANCE_MESSAGE = "No verified treatment guidance for this yet. Read the product label."

GENERAL_CARE_FALLBACK = [
    "Remove heavily affected leaves away from the crop.",
    "Maintain proper plant spacing for airflow.",
    "Water at the root zone in the morning and avoid overhead wetting.",
]

SAFETY_BOX_RULES = [
    "Read the product label first — the label overrides this guidance.",
    "Wear gloves and a mask when spraying.",
    "Keep products away from children and food.",
    "Never mix products unless the label allows it.",
    "Use only products registered for the crop.",
]


def _normalize_row(row: dict[str, Any]) -> dict[str, Any]:
    return {
        "id": str(row.get("id") or ""),
        "crop": str(row.get("crop") or ""),
        "issue_key": str(row.get("issue_key") or ""),
        "issue_name": str(row.get("issue_name") or ""),
        "category": str(row.get("category") or "natural"),
        "product_or_method": str(row.get("product_or_method") or ""),
        "active_ingredient": row.get("active_ingredient"),
        "usage_amount_text": str(row.get("usage_amount_text") or ""),
        "application_frequency": str(row.get("application_frequency") or ""),
        "max_applications": row.get("max_applications"),
        "pre_harvest_interval_days": row.get("pre_harvest_interval_days"),
        "safety_notes": str(row.get("safety_notes") or ""),
        "source_name": str(row.get("source_name") or ""),
        "source_url": str(row.get("source_url") or ""),
        "source_year": row.get("source_year"),
        "review_status": str(row.get("review_status") or "pending_expert_review"),
    }


async def fetch_matching_guidelines(
    db: SupabaseRestClient,
    *,
    crop: str,
    issue_keys: list[str],
    access_token: str,
) -> list[dict[str, Any]]:
    """Fetch curated treatment_guidelines rows matching crop and non-unknown issue_keys."""
    clean_keys = [k.strip() for k in issue_keys if k and k.strip() and k.strip() != "unknown"]
    if not clean_keys:
        return []

    in_clause = ",".join(clean_keys)
    try:
        rows = await db.request(
            "GET",
            "treatment_guidelines",
            access_token=access_token,
            params={
                "select": "*",
                "issue_key": f"in.({in_clause})",
                "order": "category.asc,issue_key.asc",
            },
        )
    except Exception:
        return []

    crop_lower = crop.strip().lower()
    matched: list[dict[str, Any]] = []
    for row in rows:
        if not isinstance(row, dict):
            continue
        r_crop = str(row.get("crop") or "").strip().lower()
        r_key = str(row.get("issue_key") or "").strip()
        if r_key in clean_keys and (not crop_lower or r_crop == crop_lower):
            matched.append(_normalize_row(row))
    return matched


async def match_treatments_for_scan(
    db: SupabaseRestClient,
    *,
    crop: str,
    issue_keys: list[str],
    access_token: str,
) -> dict[str, Any]:
    """Group matching treatment guidelines by category and attach safety/fallback metadata."""
    rows = await fetch_matching_guidelines(
        db,
        crop=crop,
        issue_keys=issue_keys,
        access_token=access_token,
    )

    grouped: dict[str, list[dict[str, Any]]] = {
        "natural": [],
        "nutrient": [],
        "chemical": [],
    }
    for item in rows:
        cat = item["category"]
        if cat in grouped:
            grouped[cat].append(item)

    has_entries = any(grouped[c] for c in grouped)
    has_pending_review = any(
        item.get("review_status") != "reviewed"
        for items in grouped.values()
        for item in items
    )

    return {
        "treatment_options": grouped,
        "has_entries": has_entries,
        "has_pending_review": has_pending_review,
        "treatment_message": None if has_entries else NO_GUIDANCE_MESSAGE,
        "general_care_fallback": [] if has_entries else list(GENERAL_CARE_FALLBACK),
        "safety_box": list(SAFETY_BOX_RULES),
    }
