"""
SkillConnect — Worker Schemas

FIXED: Restored WorkerCreate, WorkerResponse (required by schemas/__init__.py)
alongside WorkerUpdate, WorkerDetailResponse, WorkerListResponse.
"""

from datetime import datetime
from typing import Optional
from decimal import Decimal

from pydantic import BaseModel, Field


# ── Nested Schemas ────────────────────────────────────────────

class WorkerServiceItem(BaseModel):
    service_id:  int
    hourly_rate: Optional[Decimal] = Field(None, gt=0)


class WorkerServiceResponse(BaseModel):
    service_id:   int
    service_name: Optional[str]     = None
    hourly_rate:  Optional[Decimal] = None

    class Config:
        from_attributes = True


# ── Request Schemas ───────────────────────────────────────────

class WorkerCreate(BaseModel):
    bio:              Optional[str] = None
    experience_years: int           = Field(0, ge=0)
    service_area:     Optional[str] = Field(None, max_length=200)
    services:         list[WorkerServiceItem] = Field(..., min_length=1)


class WorkerUpdate(BaseModel):
    bio:              Optional[str]  = Field(None, max_length=500)
    experience_years: Optional[int]  = Field(None, ge=0, le=60)
    service_area:     Optional[str]  = Field(None, max_length=200)
    is_available:     Optional[bool] = None


# ── Response Schemas ──────────────────────────────────────────

class WorkerResponse(BaseModel):
    id:               int
    user_id:          int
    full_name:        Optional[str]     = None
    bio:              Optional[str]     = None
    experience_years: int
    rating_avg:       Decimal
    total_reviews:    int
    service_area:     Optional[str]     = None
    is_available:     bool
    created_at:       datetime

    class Config:
        from_attributes = True


class WorkerListResponse(BaseModel):
    id:                int
    user_id:           int
    full_name:         Optional[str]     = None
    profile_image_url: Optional[str]     = None
    bio:               Optional[str]     = None
    experience_years:  int
    rating_avg:        Decimal
    total_reviews:     int
    service_area:      Optional[str]     = None
    is_available:      bool
    created_at:        Optional[datetime] = None
    services:          list[WorkerServiceResponse] = Field(default_factory=list)

    class Config:
        from_attributes = True


class WorkerDetailResponse(BaseModel):
    id:                int
    user_id:           int
    full_name:         str
    email:             Optional[str]     = None
    phone:             Optional[str]     = None
    profile_image_url: Optional[str]     = None
    bio:               Optional[str]     = None
    experience_years:  int
    rating_avg:        Decimal
    total_reviews:     int
    service_area:      Optional[str]     = None
    is_available:      bool
    services:          list[WorkerServiceResponse] = Field(default_factory=list)
    created_at:        Optional[datetime] = None

    class Config:
        from_attributes = True
