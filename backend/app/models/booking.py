"""
SkillConnect — Booking Model

Represents a service request from a customer to a worker.
Supports both one-time and long-term (weekly/monthly) hiring.

Status flow:
    requested → accepted → completed
    requested → rejected  (worker declines)
    requested → cancelled (customer cancels)
    accepted  → completed
    accepted  → cancelled

DB migration needed after adding `price`:
    ALTER TABLE bookings ADD COLUMN price INTEGER;
"""

from sqlalchemy import (
    Column, Integer, String, Text, Date, Time, Enum,
    DateTime, ForeignKey, CheckConstraint, Boolean,
)
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func

from app.database import Base


class Booking(Base):
    __tablename__ = "bookings"

    id             = Column(Integer, primary_key=True, index=True)
    customer_id    = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    worker_id      = Column(Integer, ForeignKey("workers.id", ondelete="CASCADE"), nullable=False)
    service_id     = Column(Integer, ForeignKey("services.id", ondelete="SET NULL"), nullable=True)
    status         = Column(
        Enum("requested", "accepted", "rejected", "completed", "cancelled", name="booking_status"),
        nullable=False,
        default="requested",
    )
    booking_type   = Column(
        Enum("one_time", "weekly", "monthly", name="booking_type"),
        nullable=False,
        default="one_time",
    )
    start_date     = Column(Date, nullable=False)
    end_date       = Column(Date)
    scheduled_time = Column(Time)
    address        = Column(Text, nullable=False)
    notes          = Column(Text)
    completion_code = Column(String(20), nullable=True)
    # FIX: price was defined in schema but missing from the model — always returned null.
    # Workers can set a price when accepting or after negotiation.
    # Run: ALTER TABLE bookings ADD COLUMN price INTEGER;
    price          = Column(Integer, nullable=True)
    is_viewed_by_customer = Column(Boolean, nullable=False, default=False)
    is_viewed_by_worker   = Column(Boolean, nullable=False, default=False)
    created_at     = Column(DateTime, nullable=False, server_default=func.now())
    updated_at     = Column(DateTime, nullable=False, server_default=func.now(), onupdate=func.now())

    # ── Constraints ───────────────────────────────────────────
    __table_args__ = (
        CheckConstraint("end_date IS NULL OR end_date >= start_date", name="chk_date_range"),
        CheckConstraint("price IS NULL OR price >= 0", name="chk_price_non_negative"),
    )

    # ── Relationships ─────────────────────────────────────────
    customer = relationship("User", back_populates="bookings", foreign_keys=[customer_id])
    worker   = relationship("Worker", back_populates="bookings")
    service  = relationship("Service", back_populates="bookings")
    review   = relationship("Review", back_populates="booking", uselist=False, cascade="all, delete-orphan")

    def __repr__(self):
        return f"<Booking(id={self.id}, status='{self.status}', type='{self.booking_type}')>"