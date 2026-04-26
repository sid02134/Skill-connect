"""
SkillConnect — User Model

Stores all registered users (both customers and workers).
The 'role' field distinguishes between the two.

UPDATED: added job_posts relationship and expanded preferred_language enum.
"""

from sqlalchemy import Column, Integer, String, Text, Enum, DateTime, Float
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func

from app.database import Base


class User(Base):
    __tablename__ = "users"

    id                 = Column(Integer, primary_key=True, index=True)
    full_name          = Column(String(100), nullable=False)
    email              = Column(String(255), nullable=False, unique=True, index=True)
    phone              = Column(String(15), nullable=False, unique=True, index=True)
    password_hash      = Column(String(255), nullable=False)
    role               = Column(Enum("customer", "worker", name="user_role"), nullable=False, default="customer")
    address            = Column(Text)
    # Expanded to all 10 supported languages
    preferred_language = Column(String(10), nullable=False, default="en")
    profile_image_url  = Column(String(500))
    latitude           = Column(Float)
    longitude          = Column(Float)
    created_at         = Column(DateTime, nullable=False, server_default=func.now())
    updated_at         = Column(DateTime, nullable=False, server_default=func.now(), onupdate=func.now())

    # ── Relationships ─────────────────────────────────────────
    worker_profile = relationship("Worker", back_populates="user", uselist=False, cascade="all, delete-orphan")
    bookings       = relationship("Booking", back_populates="customer", foreign_keys="[Booking.customer_id]")
    reviews        = relationship("Review", back_populates="customer", foreign_keys="[Review.customer_id]")
    job_posts      = relationship("JobPost", back_populates="customer", cascade="all, delete-orphan")

    def __repr__(self):
        return f"<User(id={self.id}, name='{self.full_name}', role='{self.role}')>"