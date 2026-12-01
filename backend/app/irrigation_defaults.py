"""Crop coefficient and soil-water prototype defaults.

IMPORTANT: These are prototype defaults, not agronomically validated.
Calibrate with local KVK / agronomy guidance before production use.
"""

DEFAULTS_NOTICE = "prototype defaults, not agronomically validated"

# Crop coefficient (Kc) by growth stage
STAGE_KC: dict[str, float] = {
    "seedling": 0.45,
    "vegetative": 0.75,
    "flowering": 1.05,
    "fruiting": 1.10,
    "harvesting": 0.70,
}

# Crop-specific multipliers (mild adjustment around stage Kc)
CROP_MULTIPLIER: dict[str, float] = {
    "tomato": 1.05,
    "rice": 1.15,
    "maize": 1.00,
    "wheat": 0.95,
    "potato": 1.00,
    "chilli": 1.00,
    "green gram": 0.85,
    "black gram": 0.85,
}

# Soil retention factor (sand drains fastest -> slightly higher net need; clay retains more)
SOIL_RETENTION_FACTOR: dict[str, float] = {
    "sand": 1.15,
    "loam": 1.00,
    "clay": 0.85,
}
