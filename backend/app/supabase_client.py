from typing import Any

import httpx
from fastapi import Depends, HTTPException, status

from app.config import Settings, get_settings


class SupabaseRestClient:
    """
    Calls Supabase PostgREST using the user's JWT so PostgreSQL Row Level
    Security (RLS) enforces that users only access their own rows.
    """

    def __init__(self, settings: Settings) -> None:
        self._base_url = settings.supabase_url.rstrip("/")
        self._anon_key = settings.supabase_anon_key.strip()

    def _headers(self, access_token: str, prefer: str | None = None) -> dict[str, str]:
        if not self._base_url or not self._anon_key:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail={
                    "code": "supabase_not_configured",
                    "message": "Server is missing SUPABASE_URL or SUPABASE_ANON_KEY.",
                },
            )
        headers = {
            "apikey": self._anon_key,
            "Authorization": f"Bearer {access_token}",
            "Content-Type": "application/json",
            "Accept": "application/json",
        }
        if prefer:
            headers["Prefer"] = prefer
        return headers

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
        url = f"{self._base_url}/rest/v1/{table}"
        try:
            async with httpx.AsyncClient(timeout=15.0) as client:
                response = await client.request(
                    method=method,
                    url=url,
                    headers=self._headers(access_token, prefer=prefer),
                    params=params,
                    json=json_body,
                )
        except httpx.TimeoutException as exc:
            raise HTTPException(
                status_code=status.HTTP_504_GATEWAY_TIMEOUT,
                detail={"code": "supabase_timeout", "message": "Database request timed out."},
            ) from exc
        except httpx.RequestError as exc:
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail={"code": "supabase_unreachable", "message": "Unable to reach database."},
            ) from exc

        if response.status_code >= 400:
            detail_msg = "Database operation failed."
            try:
                err_json = response.json()
                if isinstance(err_json, dict) and err_json.get("message"):
                    detail_msg = str(err_json["message"])
            except Exception:
                pass
            raise HTTPException(
                status_code=response.status_code,
                detail={"code": "supabase_error", "message": detail_msg},
            )

        if not response.content:
            return []
        data = response.json()
        if isinstance(data, list):
            return data
        if isinstance(data, dict):
            return [data]
        return []

    async def upload_storage_object(
        self,
        bucket: str,
        object_path: str,
        data: bytes,
        *,
        content_type: str,
        access_token: str,
    ) -> None:
        url = f"{self._base_url}/storage/v1/object/{bucket}/{object_path}"
        headers = self._headers(access_token)
        headers["Content-Type"] = content_type
        headers["x-upsert"] = "true"
        try:
            async with httpx.AsyncClient(timeout=15.0) as client:
                response = await client.post(url, headers=headers, content=data)
        except httpx.TimeoutException as exc:
            raise HTTPException(
                status_code=status.HTTP_504_GATEWAY_TIMEOUT,
                detail={"code": "storage_timeout", "message": "Image upload timed out."},
            ) from exc
        except httpx.RequestError as exc:
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail={"code": "storage_unreachable", "message": "Unable to reach storage."},
            ) from exc

        if response.status_code >= 400:
            detail_msg = "Failed to store scan image."
            try:
                err_json = response.json()
                if isinstance(err_json, dict) and err_json.get("message"):
                    detail_msg = f"Failed to store scan image: {err_json['message']}"
            except Exception:
                pass
            raise HTTPException(
                status_code=response.status_code,
                detail={"code": "storage_upload_failed", "message": detail_msg},
            )

    async def create_signed_url(
        self,
        bucket: str,
        object_path: str,
        *,
        access_token: str,
        expires_in: int = 3600,
    ) -> str | None:
        if not object_path:
            return None
        url = f"{self._base_url}/storage/v1/object/sign/{bucket}/{object_path}"
        try:
            async with httpx.AsyncClient(timeout=10.0) as client:
                response = await client.post(
                    url,
                    headers=self._headers(access_token),
                    json={"expiresIn": expires_in},
                )
        except Exception:
            return None

        if response.status_code >= 400:
            return None
        try:
            payload = response.json()
        except Exception:
            return None
        signed = payload.get("signedURL") if isinstance(payload, dict) else None
        if not isinstance(signed, str) or not signed:
            return None
        if signed.startswith("http"):
            return signed
        return f"{self._base_url}/storage/v1{signed}"

    async def download_storage_object(
        self,
        bucket: str,
        object_path: str,
        *,
        access_token: str,
    ) -> tuple[bytes, str] | None:
        """Download a private storage object using the user's JWT; returns (bytes, content_type)."""
        if not object_path or not self._base_url or not self._anon_key:
            return None
        url = f"{self._base_url}/storage/v1/object/{bucket}/{object_path}"
        try:
            async with httpx.AsyncClient(timeout=12.0) as client:
                response = await client.get(url, headers=self._headers(access_token))
        except Exception:
            return None
        if response.status_code >= 400 or not response.content:
            return None
        ct = response.headers.get("content-type", "image/jpeg").split(";")[0].strip()
        return response.content, ct


def get_supabase_client(settings: Settings = Depends(get_settings)) -> SupabaseRestClient:
    return SupabaseRestClient(settings)
