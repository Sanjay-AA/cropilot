"""
Idempotent seed script for curated Indian treatment_guidelines.

Usage (from D:\\newCropilot\\backend):
    .\\.venv\\Scripts\\python.exe scripts\\seed_treatments.py

Requires in backend/.env (or environment):
    SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY

Every entry is sourced from TNAU Agritech Portal, ICAR-CPRI, ICAR-IIWBR, or PPQS/KAU
and marked review_status='pending_expert_review' for human verification.
"""

# ruff: noqa: E501
from __future__ import annotations

import os
import sys
from pathlib import Path
from typing import Any

import httpx
from dotenv import load_dotenv

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from app.config import get_settings

CURATED_TREATMENT_GUIDELINES: list[dict[str, Any]] = [
    # --- TOMATO ---
    {
        "crop": "Tomato",
        "issue_key": "tomato_early_blight",
        "issue_name": "Early blight (Alternaria solani)",
        "category": "chemical",
        "product_or_method": "Mancozeb 75% WP foliar spray",
        "active_ingredient": "Mancozeb 75% WP",
        "usage_amount_text": "2 g per litre of water (approx. 500 g to 1 kg/ha depending on crop stage)",
        "application_frequency": "Repeat twice at 7 to 15-day interval depending on severity",
        "max_applications": 2,
        "pre_harvest_interval_days": None,
        "safety_notes": "Wear mask and gloves. Follow product label PHI and avoid spraying before rain.",
        "source_name": "TNAU Agritech Portal",
        "source_url": "https://agritech.tnau.ac.in",
        "source_year": 2024,
        "review_status": "pending_expert_review",
    },
    {
        "crop": "Tomato",
        "issue_key": "tomato_late_blight",
        "issue_name": "Late blight (Phytophthora infestans)",
        "category": "chemical",
        "product_or_method": "Mancozeb 75% WP protective spray",
        "active_ingredient": "Mancozeb 75% WP",
        "usage_amount_text": "2 g per litre of water",
        "application_frequency": "Repeat at 7 to 10-day interval during cool, humid weather",
        "max_applications": 3,
        "pre_harvest_interval_days": None,
        "safety_notes": "Check product label for exact pre-harvest interval. Wear protective gear.",
        "source_name": "TNAU Agritech Portal",
        "source_url": "https://agritech.tnau.ac.in",
        "source_year": 2024,
        "review_status": "pending_expert_review",
    },
    {
        "crop": "Tomato",
        "issue_key": "tomato_leaf_curl_whitefly",
        "issue_name": "Leaf curl / whitefly sucking pest complex",
        "category": "natural",
        "product_or_method": "Neem oil 3% foliar spray with sticking agent",
        "active_ingredient": "Azadirachtin / Neem oil",
        "usage_amount_text": "5 ml per litre of water (3% neem oil) with Teepol 1 ml per litre",
        "application_frequency": "Spray during early morning or evening; repeat every 7–10 days if vectors persist",
        "max_applications": None,
        "pre_harvest_interval_days": None,
        "safety_notes": "Spray in cooler hours to prevent leaf scorching. Wash produce before use.",
        "source_name": "TNAU Agritech Portal",
        "source_url": "https://agritech.tnau.ac.in",
        "source_year": 2024,
        "review_status": "pending_expert_review",
    },
    {
        "crop": "Tomato",
        "issue_key": "tomato_leaf_curl_whitefly",
        "issue_name": "Leaf curl / whitefly sucking pest complex",
        "category": "natural",
        "product_or_method": "NSKE 5% (Neem Seed Kernel Extract) foliar spray",
        "active_ingredient": "Neem Seed Kernel Extract 5%",
        "usage_amount_text": "5 kg crushed neem seed kernels soaked overnight, strained and made up to 100 litres of water",
        "application_frequency": "Apply as foliar spray at early pest incidence",
        "max_applications": None,
        "pre_harvest_interval_days": None,
        "safety_notes": "Strain cleanly through cloth before spraying. Safe for beneficial insects when used as directed.",
        "source_name": "TNAU Agritech Portal / PPQS",
        "source_url": "https://agritech.tnau.ac.in",
        "source_year": 2024,
        "review_status": "pending_expert_review",
    },
    {
        "crop": "Tomato",
        "issue_key": "tomato_zinc_deficiency",
        "issue_name": "Zinc deficiency",
        "category": "nutrient",
        "product_or_method": "Zinc Sulphate (ZnSO4) foliar spray",
        "active_ingredient": "Zinc Sulphate",
        "usage_amount_text": "0.5% solution (5 g per litre of water)",
        "application_frequency": "Foliar spray during early vegetative stage when deficiency appears; confirm dose via soil test",
        "max_applications": 2,
        "pre_harvest_interval_days": None,
        "safety_notes": "The right nutrient dose depends on a soil test. Spray in cool hours to avoid leaf scorch.",
        "source_name": "TNAU Agritech Portal",
        "source_url": "https://agritech.tnau.ac.in",
        "source_year": 2024,
        "review_status": "pending_expert_review",
    },
    {
        "crop": "Tomato",
        "issue_key": "tomato_nitrogen_deficiency",
        "issue_name": "Nitrogen deficiency",
        "category": "nutrient",
        "product_or_method": "Low-concentration Urea foliar spray",
        "active_ingredient": "Urea",
        "usage_amount_text": "0.5% to 1.0% solution (5 g to 10 g per litre of water)",
        "application_frequency": "Apply once when sudden yellowing appears; base total nitrogen on soil test",
        "max_applications": 2,
        "pre_harvest_interval_days": None,
        "safety_notes": "The right nutrient dose depends on a soil test. Do not exceed concentration to avoid leaf burn.",
        "source_name": "TNAU Agritech Portal",
        "source_url": "https://agritech.tnau.ac.in",
        "source_year": 2024,
        "review_status": "pending_expert_review",
    },

    # --- POTATO ---
    {
        "crop": "Potato",
        "issue_key": "potato_late_blight",
        "issue_name": "Late blight (Phytophthora infestans)",
        "category": "chemical",
        "product_or_method": "Mancozeb 75% WP protective spray",
        "active_ingredient": "Mancozeb 75% WP",
        "usage_amount_text": "2.5 g per litre of water (500 to 600 g in 200 litres of water per acre)",
        "application_frequency": "Repeat every 7 to 10 days during cool, foggy, or high-humidity weather",
        "max_applications": 4,
        "pre_harvest_interval_days": None,
        "safety_notes": "Follow product label PHI. Wear gloves and mask; do not spray before rain.",
        "source_name": "ICAR-CPRI",
        "source_url": "https://icar.org.in",
        "source_year": 2024,
        "review_status": "pending_expert_review",
    },

    # --- MAIZE ---
    {
        "crop": "Maize",
        "issue_key": "maize_fall_armyworm",
        "issue_name": "Fall armyworm (Spodoptera frugiperda)",
        "category": "natural",
        "product_or_method": "Neem oil 1–3% or Neem Seed Kernel Extract (NSKE 5%) whorl spray",
        "active_ingredient": "Azadirachtin / Neem oil",
        "usage_amount_text": "1% to 3% neem oil (or NSKE 5%: 5 kg crushed neem seed kernels in 100 litres water)",
        "application_frequency": "Apply at early-stage larval infestation targeting leaf whorls",
        "max_applications": None,
        "pre_harvest_interval_days": None,
        "safety_notes": "Spray in early morning or late afternoon. Preserves beneficial predators.",
        "source_name": "TNAU Agritech Portal",
        "source_url": "https://agritech.tnau.ac.in",
        "source_year": 2024,
        "review_status": "pending_expert_review",
    },
    {
        "crop": "Maize",
        "issue_key": "maize_zinc_deficiency",
        "issue_name": "Zinc deficiency",
        "category": "nutrient",
        "product_or_method": "Zinc Sulphate (ZnSO4) foliar spray",
        "active_ingredient": "Zinc Sulphate",
        "usage_amount_text": "0.5% solution (5 g per litre of water)",
        "application_frequency": "Spray during early vegetative stage when interveinal chlorosis appears",
        "max_applications": 2,
        "pre_harvest_interval_days": None,
        "safety_notes": "The right nutrient dose depends on a soil test. Spray in cooler hours.",
        "source_name": "TNAU Agritech Portal",
        "source_url": "https://agritech.tnau.ac.in",
        "source_year": 2024,
        "review_status": "pending_expert_review",
    },

    # --- RICE ---
    {
        "crop": "Rice",
        "issue_key": "rice_blast",
        "issue_name": "Rice blast (Pyricularia oryzae)",
        "category": "natural",
        "product_or_method": "Pseudomonas fluorescens seed treatment & foliar spray",
        "active_ingredient": "Pseudomonas fluorescens",
        "usage_amount_text": "Seed treatment 10 g per kg of seed; foliar spray as per TNAU IPM package",
        "application_frequency": "Apply at nursery/seedling and early leaf blast stage",
        "max_applications": None,
        "pre_harvest_interval_days": None,
        "safety_notes": "Do not mix live bio-control agents with chemical fungicides (keep at least 24 hours apart).",
        "source_name": "TNAU Agritech Portal / PPQS",
        "source_url": "https://agritech.tnau.ac.in",
        "source_year": 2024,
        "review_status": "pending_expert_review",
    },
    {
        "crop": "Rice",
        "issue_key": "rice_blast",
        "issue_name": "Rice blast (Pyricularia oryzae)",
        "category": "chemical",
        "product_or_method": "Tricyclazole 75% WP foliar spray",
        "active_ingredient": "Tricyclazole 75% WP",
        "usage_amount_text": "200 g per acre (approx. 500 g/ha)",
        "application_frequency": "Spray upon initial observation of spindle-shaped blast lesions",
        "max_applications": 2,
        "pre_harvest_interval_days": None,
        "safety_notes": "Avoid excess nitrogen fertilizer. Follow product label PHI and wear PPE.",
        "source_name": "TNAU Agritech Portal",
        "source_url": "https://agritech.tnau.ac.in",
        "source_year": 2024,
        "review_status": "pending_expert_review",
    },
    {
        "crop": "Rice",
        "issue_key": "rice_blast",
        "issue_name": "Rice blast (Pyricularia oryzae)",
        "category": "chemical",
        "product_or_method": "Carbendazim 50% WP foliar spray",
        "active_ingredient": "Carbendazim 50% WP",
        "usage_amount_text": "200 g per acre (approx. 500 g/ha)",
        "application_frequency": "Spray upon initial observation of blast symptoms",
        "max_applications": 2,
        "pre_harvest_interval_days": None,
        "safety_notes": "Check product label for PHI and registration status before spraying.",
        "source_name": "TNAU Agritech Portal",
        "source_url": "https://agritech.tnau.ac.in",
        "source_year": 2024,
        "review_status": "pending_expert_review",
    },
    {
        "crop": "Rice",
        "issue_key": "rice_brown_spot",
        "issue_name": "Brown spot (Bipolaris oryzae)",
        "category": "chemical",
        "product_or_method": "Mancozeb 75% WP foliar spray",
        "active_ingredient": "Mancozeb 75% WP",
        "usage_amount_text": "1 kg/ha (approx. 2 g per litre of water)",
        "application_frequency": "2 to 3 times at 10–15 day intervals depending on disease intensity",
        "max_applications": 3,
        "pre_harvest_interval_days": None,
        "safety_notes": "Also correct underlying soil potassium/micronutrient deficiencies based on soil test.",
        "source_name": "TNAU Agritech Portal",
        "source_url": "https://agritech.tnau.ac.in",
        "source_year": 2024,
        "review_status": "pending_expert_review",
    },
    {
        "crop": "Rice",
        "issue_key": "rice_bacterial_leaf_blight",
        "issue_name": "Bacterial leaf blight (Xanthomonas oryzae)",
        "category": "chemical",
        "product_or_method": "Copper Hydroxide 77% WP foliar spray",
        "active_ingredient": "Copper Hydroxide 77% WP",
        "usage_amount_text": "1.25 kg/ha (approx. 500 g per acre)",
        "application_frequency": "Spray at initial water-soaked stripe symptoms; avoid excess nitrogen",
        "max_applications": 2,
        "pre_harvest_interval_days": None,
        "safety_notes": "Fungicides like tricyclazole do not control bacterial blight. Drain excess standing water.",
        "source_name": "TNAU Agritech Portal",
        "source_url": "https://agritech.tnau.ac.in",
        "source_year": 2024,
        "review_status": "pending_expert_review",
    },
    {
        "crop": "Rice",
        "issue_key": "rice_zinc_deficiency",
        "issue_name": "Zinc deficiency / Khaira",
        "category": "nutrient",
        "product_or_method": "Zinc Sulphate (ZnSO4) foliar spray",
        "active_ingredient": "Zinc Sulphate",
        "usage_amount_text": "0.5% Zinc Sulphate solution (5 g per litre of water) with small amount of slaked lime",
        "application_frequency": "Emergency corrective foliar spray on standing crop when Khaira symptoms appear",
        "max_applications": 2,
        "pre_harvest_interval_days": None,
        "safety_notes": "The right nutrient dose depends on a soil test. Adding slaked lime helps prevent leaf scorch.",
        "source_name": "TNAU Agritech Portal / KAU",
        "source_url": "https://agritech.tnau.ac.in",
        "source_year": 2024,
        "review_status": "pending_expert_review",
    },

    # --- WHEAT ---
    {
        "crop": "Wheat",
        "issue_key": "wheat_yellow_rust",
        "issue_name": "Yellow rust / Stripe rust (Puccinia striiformis)",
        "category": "chemical",
        "product_or_method": "Propiconazole 25% EC foliar spray",
        "active_ingredient": "Propiconazole 25% EC",
        "usage_amount_text": "0.1% solution (1 ml per litre of water; 200 ml in 200 litres of water per acre)",
        "application_frequency": "Targeted foliar spray immediately upon confirming yellow rust foci/patches",
        "max_applications": 2,
        "pre_harvest_interval_days": None,
        "safety_notes": "Spray in clear weather windows (avoid rain/heavy fog). Wear protective gear and check label PHI.",
        "source_name": "ICAR-IIWBR",
        "source_url": "https://iiwbr.icar.gov.in",
        "source_year": 2024,
        "review_status": "pending_expert_review",
    },
]


def seed_treatments() -> None:
    load_dotenv(Path(__file__).resolve().parents[1] / ".env")
    settings = get_settings()
    base_url = settings.supabase_url.strip().rstrip("/")
    service_key = os.getenv("SUPABASE_SERVICE_ROLE_KEY", "").strip()

    if not base_url or not service_key:
        raise SystemExit(
            "Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY in environment / backend/.env.\n"
            "(treatment_guidelines is writable only via service_role.)"
        )

    headers = {
        "apikey": service_key,
        "Authorization": f"Bearer {service_key}",
        "Content-Type": "application/json",
        "Accept": "application/json",
        "Prefer": "return=representation",
    }
    url = f"{base_url}/rest/v1/treatment_guidelines"

    with httpx.Client(timeout=20.0, headers=headers) as client:
        # Clear existing rows for idempotent re-seed
        del_resp = client.delete(url, params={"id": "not.is.null"})
        del_resp.raise_for_status()

        ins_resp = client.post(url, json=CURATED_TREATMENT_GUIDELINES)
        ins_resp.raise_for_status()
        inserted = ins_resp.json()
        print(f"Seeded {len(inserted)} treatment_guidelines rows (review_status=pending_expert_review).")


if __name__ == "__main__":
    seed_treatments()
