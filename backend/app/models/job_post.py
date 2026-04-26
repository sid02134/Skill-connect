"""
SkillConnect — JobPost Model

Customers post jobs that workers can browse and apply for.
Think of it as a reverse marketplace — instead of browsing workers,
customers post what they need and workers come to them.
"""

from sqlalchemy import Column, Integer, String, Text, Enum, DateTime, ForeignKey, Float
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func

from app.database import Base


class JobPost(Base):
    __tablename__ = "job_posts"

    id          = Column(Integer, primary_key=True, index=True)
    customer_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    service_id  = Column(Integer, ForeignKey("services.id", ondelete="SET NULL"), nullable=True)
    title       = Column(String(200), nullable=False)
    description = Column(Text, nullable=False)
    budget      = Column(Integer, nullable=True)          # in INR, null = negotiable
    location    = Column(String(300), nullable=False)
    latitude    = Column(Float)
    longitude   = Column(Float)
    status      = Column(
        Enum("open", "closed", name="job_post_status"),
        nullable=False,
        default="open",
    )
    created_at  = Column(DateTime, nullable=False, server_default=func.now())
    updated_at  = Column(DateTime, nullable=False, server_default=func.now(), onupdate=func.now())

    # ── Relationships ─────────────────────────────────────────
    customer     = relationship("User", back_populates="job_posts")
    service      = relationship("Service", back_populates="job_posts")
    applications = relationship("JobApplication", back_populates="job_post", cascade="all, delete-orphan")

    def __repr__(self):
        return f"<JobPost(id={self.id}, title='{self.title}', status='{self.status}')>"