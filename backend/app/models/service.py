"""
SkillConnect — Service Model

Master list of service categories offered on the platform.
e.g., Plumbing, Electrical, Carpentry, Cook, Housemaid

UPDATED: added job_posts relationship.
"""

from sqlalchemy import Column, Integer, String, Text, DateTime
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func

from app.database import Base


class Service(Base):
    __tablename__ = "services"

    id          = Column(Integer, primary_key=True, index=True)
    name        = Column(String(100), nullable=False, unique=True)
    description = Column(Text)
    icon_url    = Column(String(500))
    created_at  = Column(DateTime, nullable=False, server_default=func.now())

    # ── Relationships ─────────────────────────────────────────
    workers   = relationship("WorkerService", back_populates="service")
    bookings  = relationship("Booking", back_populates="service")
    job_posts = relationship("JobPost", back_populates="service")

    def __repr__(self):
        return f"<Service(id={self.id}, name='{self.name}')>"