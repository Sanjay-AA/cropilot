import logging
import time
from dataclasses import dataclass
from typing import Any

import httpx
import jwt
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from jwt import InvalidTokenError, PyJWK, PyJWKSet

from app.config import Settings, get_settings

logger = logging.getLogger("cropilot.auth")

# auto_error=False lets us return our own structured 401 JSON error instead of FastAPI's default.
_bearer_scheme = HTTPBearer(auto_error=False)

# Simple in-memory JWKS cache: {jwks_url: (fetched_at_epoch, PyJWKSet)}
_jwks_cache: dict[str, tuple[float, PyJWKSet]] = {}
_JWKS_TTL_SECONDS = 300.0


@dataclass
class AuthenticatedUser:
    """Minimal user context extracted from a verified Supabase JWT."""

    user_id: str
    email: str | None
    role: str | None
    access_token: str
    claims: dict[str, Any]
    is_demo: bool = False


def _unauthorized(message: str, code: str = "unauthorized") -> HTTPException:
    return HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail={"code": code, "message": message},
    )


def _fetch_jwk_set(jwks_url: str, *, force_refresh: bool = False) -> PyJWKSet:
    """
    Fetch and cache Supabase's public JWKS using httpx (certifi SSL)
    instead of urllib, which can fail on some Linux/container environments.
    """
    now = time.monotonic()
    cached = _jwks_cache.get(jwks_url)
    if not force_refresh and cached is not None:
        fetched_at, jwk_set = cached
        if now - fetched_at < _JWKS_TTL_SECONDS:
            return jwk_set

    response = httpx.get(
        jwks_url,
        headers={"Accept": "application/json", "User-Agent": "cropilot-backend/1.0"},
        timeout=10.0,
    )
    response.raise_for_status()
    jwk_set = PyJWKSet.from_dict(response.json())
    _jwks_cache[jwks_url] = (now, jwk_set)
    return jwk_set


def _get_signing_key(token: str, jwks_url: str) -> PyJWK:
    """Find the matching signing key by `kid`, refreshing JWKS once on cache miss."""
    header = jwt.get_unverified_header(token)
    kid = header.get("kid")

    jwk_set = _fetch_jwk_set(jwks_url)
    for key in jwk_set.keys:
        if kid is None or key.key_id == kid:
            return key

    # Key may have rotated; force one refresh before failing.
    jwk_set = _fetch_jwk_set(jwks_url, force_refresh=True)
    for key in jwk_set.keys:
        if kid is None or key.key_id == kid:
            return key

    raise InvalidTokenError(f"Signing key not found in JWKS for kid={kid}")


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
            signing_key = _get_signing_key(token, settings.supabase_jwks_url)
            return jwt.decode(
                token,
                signing_key.key,
                algorithms=[alg],
                audience=settings.supabase_jwt_audience,
                leeway=10,
            )
        except InvalidTokenError as exc:
            raise _unauthorized("Invalid or expired access token", code="invalid_token") from exc
        except Exception as exc:
            logger.warning("JWKS verification failed for %s: %s", settings.supabase_jwks_url, exc)
            raise _unauthorized(
                "Unable to verify token against JWKS",
                code="jwks_error",
            ) from exc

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
                leeway=10,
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

    email = claims.get("email")
    is_demo = bool(claims.get("is_demo")) or (
        isinstance(email, str)
        and bool(settings.demo_user_email)
        and email.strip().lower() == settings.demo_user_email.strip().lower()
    )
    return AuthenticatedUser(
        user_id=str(subject),
        email=email,
        role=claims.get("role"),
        access_token=credentials.credentials,
        claims=claims,
        is_demo=is_demo,
    )
