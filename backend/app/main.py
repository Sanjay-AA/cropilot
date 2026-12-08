from fastapi import Depends, FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.auth import AuthenticatedUser, get_current_user
from app.config import get_settings
from app.errors import register_exception_handlers
from app.routers import crop_doctor, demo, farmbrain, farms, irrigation, plots, profile, weather

settings = get_settings()

app = FastAPI(
    title=settings.app_name,
    version="0.1.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origin_list,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

register_exception_handlers(app)

app.include_router(farms.router)
app.include_router(plots.router)
app.include_router(farmbrain.router)
app.include_router(crop_doctor.router)
app.include_router(weather.router)
app.include_router(irrigation.router)
app.include_router(demo.router)
app.include_router(profile.router)


@app.get("/health")
def health() -> dict[str, str]:
    """Public health check endpoint for Render and uptime monitors."""
    return {
        "status": "ok",
        "service": settings.app_name,
        "environment": settings.environment,
    }


@app.get("/me")
def read_current_user(user: AuthenticatedUser = Depends(get_current_user)) -> dict[str, str | None]:
    """Protected endpoint to verify Supabase JWT authentication."""
    return {
        "user_id": user.user_id,
        "email": user.email,
        "role": user.role,
    }
