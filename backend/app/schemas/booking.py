"""
SkillConnect — Booking Schemas

UPDATED: BookingWorkerResponse now includes phone and email fields
so customers can contact workers directly from the My Bookings screen
after a booking is accepted.
"""

from datetime import date, time, datetime
from typing import Optional
from enum import Enum

from pydantic import BaseModel, Field, model_validator


# ── Enums ─────────────────────────────────────────────────────

class BookingStatus(str, Enum):
    requested = "requested"
    accepted = "accepted"
    rejected = "rejected"
    completed = "completed"
    cancelled = "cancelled"


class BookingType(str, Enum):
    one_time = "one_time"
    weekly = "weekly"
    monthly = "monthly"


# ── Request Schemas ───────────────────────────────────────────

class BookingCreate(BaseModel):
    worker_id: int
    service_id: Optional[int] = None
    booking_type: BookingType = BookingType.one_time
    start_date: date
    end_date: Optional[date] = None
    scheduled_time: Optional[time] = None
    address: str = Field(..., min_length=5)
    notes: Optional[str] = None

    @model_validator(mode="after")
    def validate_dates(self):
        if self.end_date and self.end_date < self.start_date:
            raise ValueError("end_date must be on or after start_date")
        if self.booking_type in (BookingType.weekly, BookingType.monthly) and not self.end_date:
            raise ValueError("Long-term bookings (weekly/monthly) require an end_date")
        return self


class BookingStatusUpdate(BaseModel):
    status: BookingStatus


class BookingComplete(BaseModel):
    code: str = Field(..., min_length=5, max_length=5)


# ── Response Schemas ──────────────────────────────────────────

class BookingWorkerResponse(BaseModel):
    id: int
    full_name: str
    profile_image_url: Optional[str] = None
    rating_avg: float
    # Contact details — exposed once a booking exists so customer can reach worker
    phone: Optional[str] = None
    email: Optional[str] = None

    class Config:
        from_attributes = True


class BookingServiceResponse(BaseModel):
    id: int
    name: str

    class Config:
        from_attributes = True


class BookingResponse(BaseModel):
    id: int
    customer_id: int
    worker_id: int
    service_id: Optional[int] = None
    status: BookingStatus
    booking_type: BookingType
    start_date: date
    end_date: Optional[date] = None
    scheduled_time: Optional[time] = None
    address: str
    notes: Optional[str] = None
    created_at: datetime
    updated_at: datetime
    price: Optional[int] = None
    is_viewed_by_customer: bool
    is_viewed_by_worker: bool
    completion_code: Optional[str] = None
    is_reviewed: bool = False
    worker: BookingWorkerResponse
    service: Optional[BookingServiceResponse] = None

    class Config:
        from_attributes = True