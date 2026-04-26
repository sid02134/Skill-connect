"""
SkillConnect — Review Model

A customer can leave a review ONLY after a booking is marked 'completed'.
One review per booking (booking_id is UNIQUE).
"""

from sqlalchemy import (
    Column, Integer, SmallInteger, Text,
    DateTime, ForeignKey, CheckConstraint,
)
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func

from app.database import Base


class Review(Base):
    __tablename__ = "reviews"

    id          = Column(Integer, primary_key=True, index=True)
    booking_id  = Column(Integer, ForeignKey("bookings.id", ondelete="CASCADE"), nullable=False, unique=True)
    customer_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    worker_id   = Column(Integer, ForeignKey("workers.id", ondelete="CASCADE"), nullable=False)
    rating      = Column(SmallInteger, nullable=False)
    comment     = Column(Text)
    created_at  = Column(DateTime, nullable=False, server_default=func.now())

    # ── Constraints ───────────────────────────────────────────
    __table_args__ = (
        CheckConstraint("rating >= 1 AND rating <= 5", name="chk_rating_value"),
    )

    # ── Relationships ─────────────────────────────────────────
    booking  = relationship("Booking", back_populates="review")
    customer = relationship("User", back_populates="reviews", foreign_keys=[customer_id])
    worker   = relationship("Worker", back_populates="reviews")

    def __repr__(self):
        return f"<Review(id={self.id}, booking_id={self.booking_id}, rating={self.rating})>"
