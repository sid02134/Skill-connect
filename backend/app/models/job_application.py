"""
SkillConnect — JobApplication Model

Workers apply to open job posts. Customers review applications
and can accept or reject them, which may then trigger a booking.
"""

from sqlalchemy import Column, Integer, Text, Enum, DateTime, ForeignKey, UniqueConstraint, String
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func

from app.database import Base


class JobApplication(Base):
    __tablename__ = "job_applications"

    id          = Column(Integer, primary_key=True, index=True)
    job_post_id = Column(Integer, ForeignKey("job_posts.id", ondelete="CASCADE"), nullable=False)
    worker_id   = Column(Integer, ForeignKey("workers.id", ondelete="CASCADE"), nullable=False)
    cover_letter = Column(Text, nullable=True)           # optional message from worker
    proposed_rate = Column(Integer, nullable=True)       # worker's proposed price in INR
    status      = Column(
        Enum("pending", "accepted", "rejected", "completed", name="application_status"),
        nullable=False,
        default="pending",
    )
    completion_code = Column(String(20), nullable=True)
    created_at  = Column(DateTime, nullable=False, server_default=func.now())
    updated_at  = Column(DateTime, nullable=False, server_default=func.now(), onupdate=func.now())

    # ── Constraints ───────────────────────────────────────────
    __table_args__ = (
        # A worker can only apply once per job post
        UniqueConstraint("job_post_id", "worker_id", name="uq_job_application"),
    )

    # ── Relationships ─────────────────────────────────────────
    job_post = relationship("JobPost", back_populates="applications")
    worker   = relationship("Worker", back_populates="applications")

    def __repr__(self):
        return f"<JobApplication(job_post_id={self.job_post_id}, worker_id={self.worker_id}, status='{self.status}')>"