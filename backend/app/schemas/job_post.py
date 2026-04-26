"""
SkillConnect — Job Post & Application Schemas
"""

from datetime import datetime
from typing import Optional
from enum import Enum

from pydantic import BaseModel, Field


# ── Enums ─────────────────────────────────────────────────────

class JobPostStatus(str, Enum):
    open   = "open"
    closed = "closed"


class ApplicationStatus(str, Enum):
    pending  = "pending"
    accepted = "accepted"
    rejected = "rejected"
    completed = "completed"


# ── Job Post ──────────────────────────────────────────────────

class JobPostCreate(BaseModel):
    title: str = Field(..., min_length=5, max_length=200)
    description: str = Field(..., min_length=10)
    budget: Optional[int] = Field(None, ge=0)
    location: str = Field(..., min_length=5, max_length=300)
    service_id: Optional[int] = None
    latitude: Optional[float] = None
    longitude: Optional[float] = None


class JobPostUpdate(BaseModel):
    title: Optional[str] = Field(None, min_length=5, max_length=200)
    description: Optional[str] = Field(None, min_length=10)
    budget: Optional[int] = Field(None, ge=0)
    location: Optional[str] = Field(None, min_length=5, max_length=300)
    service_id: Optional[int] = None
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    status: Optional[JobPostStatus] = None


class JobPostCustomerResponse(BaseModel):
    id: int
    full_name: str
    profile_image_url: Optional[str] = None

    class Config:
        from_attributes = True


class JobApplicationSummary(BaseModel):
    """Compact application info shown on job post cards."""
    id: int
    job_post_id: int
    worker_id: int
    worker_name: Optional[str] = None
    worker_rating: Optional[float] = 0.0
    proposed_rate: Optional[int] = None
    status: ApplicationStatus
    completion_code: Optional[str] = None
    worker_image: Optional[str] = None
    created_at: datetime

    class Config:
        from_attributes = True


class JobPostResponse(BaseModel):
    id: int
    customer_id: int
    service_id: Optional[int] = None
    title: str
    description: str
    budget: Optional[int] = None
    location: str
    status: JobPostStatus
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    created_at: datetime
    updated_at: datetime

    # Nested
    customer: Optional[JobPostCustomerResponse] = None
    service_name: Optional[str] = None
    application_count: int = 0
    # Only returned when the requester is the customer who owns the post
    applications: list[JobApplicationSummary] = Field(default_factory=list)

    class Config:
        from_attributes = True


# ── Job Application ───────────────────────────────────────────

class JobApplicationCreate(BaseModel):
    job_post_id: int
    cover_letter: Optional[str] = Field(None, max_length=1000)
    proposed_rate: Optional[int] = Field(None, ge=0)


class ApplicationStatusUpdate(BaseModel):
    status: ApplicationStatus


class ApplicationCompleteRequest(BaseModel):
    code: str

class JobApplicationResponse(BaseModel):
    id: int
    job_post_id: int
    worker_id: int
    cover_letter: Optional[str] = None
    proposed_rate: Optional[int] = None
    status: ApplicationStatus
    completion_code: Optional[str] = None
    created_at: datetime
    updated_at: datetime

    # Nested worker info
    worker_name: Optional[str] = None
    worker_rating: Optional[float] = None
    worker_image: Optional[str] = None

    class Config:
        from_attributes = True
