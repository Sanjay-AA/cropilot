"""Controlled vocabulary of leaf diseases, pests, and nutrient deficiencies per crop."""

from __future__ import annotations

ISSUE_VOCABULARY: dict[str, dict[str, str]] = {
    "Tomato": {
        "tomato_early_blight": "Early blight (Alternaria solani)",
        "tomato_late_blight": "Late blight (Phytophthora infestans)",
        "tomato_leaf_curl_whitefly": "Leaf curl / whitefly sucking pest complex",
        "tomato_septoria_leaf_spot": "Septoria leaf spot",
        "tomato_nitrogen_deficiency": "Nitrogen deficiency (uniform lower-leaf yellowing)",
        "tomato_zinc_deficiency": "Zinc deficiency (interveinal chlorosis / small leaves)",
    },
    "Potato": {
        "potato_late_blight": "Late blight (Phytophthora infestans)",
        "potato_early_blight": "Early blight (Alternaria solani)",
        "potato_aphids_sucking_pests": "Aphids / sucking pests",
        "potato_nitrogen_deficiency": "Nitrogen deficiency",
    },
    "Maize": {
        "maize_fall_armyworm": "Fall armyworm (Spodoptera frugiperda)",
        "maize_turcicum_leaf_blight": "Turcicum leaf blight (Exserohilum turcicum)",
        "maize_zinc_deficiency": "Zinc deficiency (white/yellow leaf bands)",
        "maize_nitrogen_deficiency": "Nitrogen deficiency (V-shaped yellowing from tip)",
    },
    "Rice": {
        "rice_blast": "Rice blast (Pyricularia oryzae)",
        "rice_brown_spot": "Brown spot (Bipolaris oryzae)",
        "rice_bacterial_leaf_blight": "Bacterial leaf blight (Xanthomonas oryzae)",
        "rice_zinc_deficiency": "Zinc deficiency / Khaira",
        "rice_nitrogen_deficiency": "Nitrogen deficiency",
    },
    "Wheat": {
        "wheat_yellow_rust": "Yellow rust / Stripe rust (Puccinia striiformis)",
        "wheat_brown_rust": "Brown rust / Leaf rust (Puccinia triticina)",
        "wheat_powdery_mildew": "Powdery mildew",
        "wheat_nitrogen_deficiency": "Nitrogen deficiency",
    },
}


def allowed_issue_keys_for_crop(crop: str) -> dict[str, str]:
    """Return allowed {issue_key: label} for a crop (case-insensitive), plus 'unknown'."""
    norm = crop.strip().lower()
    for c_name, mapping in ISSUE_VOCABULARY.items():
        if c_name.lower() == norm:
            return {**mapping, "unknown": "Unknown / does not match listed issues"}
    # Fallback: all known keys + unknown
    merged: dict[str, str] = {}
    for mapping in ISSUE_VOCABULARY.values():
        merged.update(mapping)
    merged["unknown"] = "Unknown / does not match listed issues"
    return merged


def all_valid_issue_keys() -> set[str]:
    keys = {"unknown"}
    for mapping in ISSUE_VOCABULARY.values():
        keys.update(mapping.keys())
    return keys
