"""
SkillConnect — Worker Model

Extended profile for users with role = 'worker'.
One-to-one relationship with the users table.

UPDATED: added applications relationship for job post applications.
"""

from sqlalchemy import (
    Column, Integer, String, Text, Boolean, SmallInteger,
    Numeric, DateTime, ForeignKey, CheckConstraint,
)
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func

from app.database import Base


class Worker(Base):
    __tablename__ = "workers"

    id               = Column(Integer, primary_key=True, index=True)
    user_id          = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, unique=True)
    bio              = Column(Text)
    experience_years = Column(SmallInteger, default=0)
    rating_avg       = Column(Numeric(2, 1), default=0.0)
    total_reviews    = Column(Integer, default=0)
    service_area     = Column(String(200))
    is_available     = Column(Boolean, nullable=False, default=True)
    created_at       = Column(DateTime, nullable=False, server_default=func.now())
    updated_at       = Column(DateTime, nullable=False, server_default=func.now(), onupdate=func.now())

    # ── Constraints ───────────────────────────────────────────
    __table_args__ = (
        CheckConstraint("experience_years >= 0", name="chk_experience_years"),
        CheckConstraint("rating_avg >= 0 AND rating_avg <= 5", name="chk_rating_range"),
        CheckConstraint("total_reviews >= 0", name="chk_total_reviews"),
    )

    # ── Relationships ─────────────────────────────────────────
    user         = relationship("User", back_populates="worker_profile")
    services     = relationship("WorkerService", back_populates="worker", cascade="all, delete-orphan")
    bookings     = relationship("Booking", back_populates="worker")
    reviews      = relationship("Review", back_populates="worker")
    applications = relationship("JobApplication", back_populates="worker", cascade="all, delete-orphan")

    def __repr__(self):
        return f"<Worker(id={self.id}, user_id={self.user_id}, rating={self.rating_avg})>"

    @property
    def full_name(self):
        return self.user.full_name if self.user else ""

    @property
    def profile_image_url(self):
        return self.user.profile_image_url if self.user else None

    @property
    def email(self):
        return self.user.email if self.user else None

    @property
    def phone(self):
        return self.user.phone if self.user else None
