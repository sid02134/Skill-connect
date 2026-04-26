"""
SkillConnect — User Schemas

FIXED: Merged original UserCreate, UserLogin, Token (required by schemas/__init__.py)
with the new UserProfileUpdate class added for the profile edit feature.
"""

from datetime import datetime
from typing import Optional
from enum import Enum

from pydantic import BaseModel, EmailStr, Field


# ── Enums ─────────────────────────────────────────────────────

class UserRole(str, Enum):
    customer = "customer"
    worker   = "worker"


class PreferredLanguage(str, Enum):
    en = "en"
    hi = "hi"
    mr = "mr"
    ta = "ta"
    te = "te"
    kn = "kn"
    gu = "gu"
    pa = "pa"
    bn = "bn"
    ml = "ml"


# ── Request Schemas ───────────────────────────────────────────

class UserCreate(BaseModel):
    """Schema for user registration."""
    full_name:          str = Field(..., min_length=2, max_length=100)
    email:              EmailStr
    phone:              str = Field(..., min_length=10, max_length=15)
    password:           str = Field(..., min_length=6, max_length=128)
    role:               UserRole = UserRole.customer
    address:            Optional[str] = None
    preferred_language: PreferredLanguage = PreferredLanguage.en
    latitude:           Optional[float] = None
    longitude:          Optional[float] = None


class UserLogin(BaseModel):
    """Schema for user login."""
    email:    EmailStr
    password: str


class UserProfileUpdate(BaseModel):
    """Schema for updating a user's own profile (PATCH /auth/profile)."""
    full_name:          Optional[str] = Field(None, min_length=2, max_length=100)
    phone:              Optional[str] = Field(None, min_length=10, max_length=15)
    address:            Optional[str] = None
    preferred_language: Optional[str] = None
    profile_image_url:  Optional[str] = None
    latitude:           Optional[float] = None
    longitude:          Optional[float] = None


# ── Response Schemas ──────────────────────────────────────────

class UserResponse(BaseModel):
    """Schema for user data in API responses."""
    id:                 int
    full_name:          str
    email:              str
    phone:              str
    role:               str
    address:            Optional[str] = None
    preferred_language: str
    profile_image_url:  Optional[str] = None
    latitude:           Optional[float] = None
    longitude:          Optional[float] = None
    created_at:         Optional[datetime] = None

    class Config:
        from_attributes = True


# ── Auth Token ────────────────────────────────────────────────

class Token(BaseModel):
    """JWT token response after login."""
    access_token: str
    token_type:   str = "bearer"


class LoginResponse(BaseModel):
    """Full login response including token and user metadata."""
    access_token: str
    token_type:   str = "bearer"
    role:         str
    user_id:      int