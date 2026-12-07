from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Application settings loaded from environment variables or backend/.env."""

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    app_name: str = "CROPILOT API"
    environment: str = "development"
    # Comma-separated list of allowed origins, or "*" for all origins in development.
    cors_origins: str = "*"

    # Supabase Auth & PostgREST settings (set these in backend/.env and Render dashboard)
    supabase_url: str = ""
    supabase_anon_key: str = ""
    supabase_jwt_secret: str = ""
    supabase_jwt_audience: str = "authenticated"

    # Google Gemini API settings (used only on the backend)
    gemini_api_key: str = ""
    gemini_model: str = "gemini-3.5-flash-lite"
    gemini_fast_model: str = "gemini-3.5-flash-lite"
    gemini_reasoning_model: str = "gemini-3.5-flash"
    farmbrain_temperature: float = 0.4
    farmbrain_max_output_tokens: int = 1600
    farmbrain_spoken_max_output_tokens: int = 400
    farmbrain_thinking_budget: int = 256
    farmbrain_timeout_seconds: float = 45.0

    # Dedicated demo user credentials (kept strictly on backend, never in mobile app)
    demo_user_email: str = "demo@cropilot.in"
    demo_user_password: str = ""

    @property
    def cors_origin_list(self) -> list[str]:
        if self.cors_origins.strip() == "*":
            return ["*"]
        return [origin.strip() for origin in self.cors_origins.split(",") if origin.strip()]

    @property
    def supabase_jwks_url(self) -> str:
        base = self.supabase_url.strip().rstrip("/")
        return f"{base}/auth/v1/.well-known/jwks.json" if base else ""


@lru_cache
def get_settings() -> Settings:
    """Cache settings so .env is read once per process."""
    return Settings()
