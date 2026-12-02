"""
Idempotent seed script for Cropilot Demo Mode.

Usage (from D:\\newCropilot\\backend):
    .\\.venv\\Scripts\\python.exe scripts\\seed_demo.py

Requires in backend/.env (or environment):
    SUPABASE_URL, SUPABASE_ANON_KEY, DEMO_USER_EMAIL, DEMO_USER_PASSWORD
"""

from __future__ import annotations

import asyncio
import sys
from pathlib import Path

import httpx

# Ensure `app` package is importable when executed as `python scripts/seed_demo.py`
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from app.config import get_settings
from app.services.demo_service import reset_and_seed_demo
from app.supabase_client import SupabaseRestClient


async def ensure_demo_user_and_seed() -> None:
    settings = get_settings()
    base_url = settings.supabase_url.strip().rstrip("/")
    anon_key = settings.supabase_anon_key.strip()
    email = settings.demo_user_email.strip()
    password = settings.demo_user_password.strip()

    if not base_url or not anon_key or not email or not password:
        raise SystemExit(
            "Missing SUPABASE_URL, SUPABASE_ANON_KEY, DEMO_USER_EMAIL, or DEMO_USER_PASSWORD."
        )

    headers = {"apikey": anon_key, "Content-Type": "application/json"}
    async with httpx.AsyncClient(timeout=15.0) as client:
        # 1. Try sign-in first
        resp = await client.post(
            f"{base_url}/auth/v1/token?grant_type=password",
            headers=headers,
            json={"email": email, "password": password},
        )
        if resp.status_code >= 400:
            # 2. Sign up dedicated demo user if not created yet
            signup_resp = await client.post(
                f"{base_url}/auth/v1/signup",
                headers=headers,
                json={
                    "email": email,
                    "password": password,
                    "data": {"full_name": "Demo Farmer", "is_demo": True},
                },
            )
            if signup_resp.status_code >= 400:
                raise SystemExit(
                    f"Failed to create/sign in demo user ({signup_resp.status_code}): "
                    f"{signup_resp.text}"
                )
            data = signup_resp.json()
            if not data.get("access_token"):
                # Retry sign-in in case signup succeeded without auto-confirm session
                resp = await client.post(
                    f"{base_url}/auth/v1/token?grant_type=password",
                    headers=headers,
                    json={"email": email, "password": password},
                )
                resp.raise_for_status()
                data = resp.json()
        else:
            data = resp.json()

    access_token = data["access_token"]
    user_id = data["user"]["id"]

    db = SupabaseRestClient(settings)
    seed = await reset_and_seed_demo(db, user_id=user_id, access_token=access_token)
    print(
        f"Demo seeded cleanly for {email} (user_id={user_id}): "
        f"1 farm, {len(seed['plots'])} plots, {len(seed['logs'])} logs, "
        f"{len(seed['scans'])} scans."
    )


if __name__ == "__main__":
    asyncio.run(ensure_demo_user_and_seed())
