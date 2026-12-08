from datetime import date, datetime
from typing import Literal

from pydantic import BaseModel, Field


class FarmCreate(BaseModel):
    name: str = Field(min_length=1, max_length=120)
    location: str | None = Field(default=None, max_length=200)
    latitude: float | None = Field(default=None, ge=-90.0, le=90.0)
    longitude: float | None = Field(default=None, ge=-180.0, le=180.0)
    total_area: float | None = Field(default=None, gt=0)
    area_unit: str = Field(default="acres", max_length=24)
    farm_type: str | None = Field(default=None, max_length=80)


class FarmUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=120)
    location: str | None = Field(default=None, max_length=200)
    latitude: float | None = Field(default=None, ge=-90.0, le=90.0)
    longitude: float | None = Field(default=None, ge=-180.0, le=180.0)
    total_area: float | None = Field(default=None, gt=0)
    area_unit: str | None = Field(default=None, max_length=24)
    farm_type: str | None = Field(default=None, max_length=80)


class FarmOut(BaseModel):
    id: str
    user_id: str
    name: str
    location: str | None = None
    latitude: float | None = None
    longitude: float | None = None
    total_area: float | None = None
    area_unit: str | None = "acres"
    farm_type: str | None = None
    created_at: datetime | None = None
    updated_at: datetime | None = None


class PlotCreate(BaseModel):
    farm_id: str = Field(min_length=1)
    name: str = Field(min_length=1, max_length=120)
    crop: str = Field(min_length=1, max_length=80)
    area: float = Field(gt=0)
    area_unit: str = Field(default="acres", max_length=24)
    growth_stage: str = Field(min_length=1, max_length=80)
    sowing_date: date | None = None


class PlotUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=120)
    crop: str | None = Field(default=None, min_length=1, max_length=80)
    area: float | None = Field(default=None, gt=0)
    area_unit: str | None = Field(default=None, max_length=24)
    growth_stage: str | None = Field(default=None, min_length=1, max_length=80)
    sowing_date: date | None = None


class PlotOut(BaseModel):
    id: str
    user_id: str
    farm_id: str
    name: str
    crop: str
    area: float
    area_unit: str | None = "acres"
    growth_stage: str
    sowing_date: date | None = None
    created_at: datetime | None = None
    updated_at: datetime | None = None


class FarmBrainChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=2000)
    conversation_id: str | None = Field(default=None, max_length=64)
    scan_id: str | None = Field(default=None, max_length=64)
    farm_id: str | None = Field(default=None, max_length=64)
    response_style: Literal["default", "spoken"] = "default"
    lang: Literal["en", "ta", "hi"] | None = None


class FarmBrainChatResponse(BaseModel):
    reply: str
    conversation_id: str
    source: str = "gemini"
    follow_ups: list[str] = Field(default_factory=list)


class ProfilePreferencesUpdate(BaseModel):
    preferred_language: Literal["en", "ta", "hi"] | None = None
    theme_mode: Literal["system", "light", "dark"] | None = None


class ProfilePreferencesOut(BaseModel):
    user_id: str
    preferred_language: str | None = None
    theme_mode: str | None = None


class ChatMessageOut(BaseModel):

    id: str
    conversation_id: str
    role: str
    content: str
    source_label: str | None = None
    created_at: datetime | None = None


class TreatmentGuidelineOut(BaseModel):
    id: str = ""
    crop: str = ""
    issue_key: str = ""
    issue_name: str = ""
    category: str = "natural"
    product_or_method: str = ""
    active_ingredient: str | None = None
    usage_amount_text: str = ""
    application_frequency: str = ""
    max_applications: int | None = None
    pre_harvest_interval_days: int | None = None
    safety_notes: str = ""
    source_name: str = ""
    source_url: str = ""
    source_year: int | None = None
    review_status: str = "pending_expert_review"
    translation_status: str = "english"


class TreatmentOptionsGrouped(BaseModel):
    natural: list[TreatmentGuidelineOut] = Field(default_factory=list)
    nutrient: list[TreatmentGuidelineOut] = Field(default_factory=list)
    chemical: list[TreatmentGuidelineOut] = Field(default_factory=list)


class ScanResultOut(BaseModel):
    id: str
    crop: str
    image_path: str | None = None
    image_url: str | None = None
    is_plant_leaf: bool | None = None
    image_quality: str | None = None
    visible_symptoms: list[str] = Field(default_factory=list)
    issue_keys: list[str] = Field(default_factory=list)
    possible_issues: list[str] = Field(default_factory=list)
    general_care_tips: list[str] = Field(default_factory=list)
    see_expert: bool = False
    see_expert_reason: str | None = None
    source_label: str | None = "gemini"
    disclaimer: str = "AI-suggested, not a confirmed diagnosis"
    treatment_options: TreatmentOptionsGrouped = Field(default_factory=TreatmentOptionsGrouped)
    has_pending_review: bool = False
    treatment_message: str | None = None
    general_care_fallback: list[str] = Field(default_factory=list)
    safety_box: list[str] = Field(default_factory=list)
    created_at: datetime | None = None
