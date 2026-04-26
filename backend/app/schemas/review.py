"""
SkillConnect — Review Schemas

Pydantic models for review operations.
Reviews are allowed only after a booking is completed.
"""

from datetime import datetime
from typing import Optional

from pydantic import BaseModel, Field


# ── Request Schemas ───────────────────────────────────────────

class ReviewCreate(BaseModel):
    """Schema for submitting a review after a completed booking."""
    booking_id: int
    rating: int = Field(..., ge=1, le=5, examples=[4])
    comment: Optional[str] = None


# ── Response Schemas ──────────────────────────────────────────

class ReviewResponse(BaseModel):
    """Schema for review data in API responses."""
    id: int
    booking_id: int
    customer_id: int
    worker_id: int
    rating: int
    comment: Optional[str] = None
    created_at: datetime

    class Config:
        from_attributes = True
