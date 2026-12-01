from dataclasses import dataclass
from functools import lru_cache
from typing import Any

import jwt
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from jwt import InvalidTokenError, PyJWKClient

from app.config import Settings, get_settings

# auto_error=False lets us return our own structured 401 JSON error instead of FastAPI's default.
_bearer_scheme = HTTPBearer(auto_error=False)


@dataclass
class AuthenticatedUser:
    """Minimal user context extracted from a verified Supabase JWT."""

    user_id: str
    email: str | None
    role: str | None
    access_token: str
    claims: dict[str, Any]


@lru_cache(maxsize=4)
def _get_jwks_client(jwks_url: str) -> PyJWKClient:
    """Cache the JWKS client so public keys are fetched and reused across requests."""
    return PyJWKClient(jwks_url, cache_keys=True)


def _unauthorized(message: str, code: str = "unauthorized") -> HTTPException:
    return HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail={"code": code, "message": message},
    )


def verify_supabase_token(token: str, settings: Settings) -> dict[str, Any]:
    """
    Verify a Supabase access token using:
    1. Asymmetric JWKS (ES256/RS256) from SUPABASE_URL/auth/v1/.well-known/jwks.json
    2. Symmetric HS256 with SUPABASE_JWT_SECRET (legacy / local fallback)
    """
    try:
        header = jwt.get_unverified_header(token)
    except InvalidTokenError as exc:
        raise _unauthorized("Malformed access token header", code="invalid_token") from exc

    alg = header.get("alg")
    if not alg:
        raise _unauthorized("Token missing signing algorithm", code="invalid_token")

    # Modern Supabase projects sign tokens with asymmetric keys (e.g., ES256 or RS256).
    if alg in ("ES256", "RS256"):
        if not settings.supabase_jwks_url:
            raise _unauthorized(
                "Server is missing SUPABASE_URL for JWKS verification",
                code="auth_not_configured",
            )
        try:
            jwks_client = _get_jwks_client(settings.supabase_jwks_url)
            signing_key = jwks_client.get_signing_key_from_jwt(token)
            return jwt.decode(
                token,
                signing_key.key,
                algorithms=[alg],
                audience=settings.supabase_jwt_audience,
            )
        except InvalidTokenError as exc:
            raise _unauthorized("Invalid or expired access token", code="invalid_token") from exc
        except Exception as exc:
            raise _unauthorized("Unable to verify token against JWKS", code="jwks_error") from exc

    # Legacy / local Supabase projects may use symmetric HS256 with SUPABASE_JWT_SECRET.
    if alg == "HS256":
        if not settings.supabase_jwt_secret:
            raise _unauthorized(
                "Server is missing SUPABASE_JWT_SECRET for HS256 verification",
                code="auth_not_configured",
            )
        try:
            return jwt.decode(
                token,
                settings.supabase_jwt_secret,
                algorithms=["HS256"],
                audience=settings.supabase_jwt_audience,
            )
        except InvalidTokenError as exc:
            raise _unauthorized("Invalid or expired access token", code="invalid_token") from exc

    raise _unauthorized(f"Unsupported token algorithm: {alg}", code="invalid_token")


def get_current_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(_bearer_scheme),
    settings: Settings = Depends(get_settings),
) -> AuthenticatedUser:
    """FastAPI dependency that requires a valid Supabase Bearer token."""
    if credentials is None or not credentials.credentials:
        raise _unauthorized("Missing Authorization Bearer token")

    claims = verify_supabase_token(credentials.credentials, settings)
    subject = claims.get("sub")
    if not subject:
        raise _unauthorized("Token is missing subject (sub)", code="invalid_token")

    return AuthenticatedUser(
        user_id=str(subject),
        email=claims.get("email"),
        role=claims.get("role"),
        access_token=credentials.credentials,
        claims=claims,
    )
