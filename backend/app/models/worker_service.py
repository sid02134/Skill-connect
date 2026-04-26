"""
SkillConnect — WorkerService Model (Junction Table)

Many-to-many mapping between workers and services.
A worker can offer multiple services, each with its own hourly rate.
"""

from sqlalchemy import Column, Integer, Numeric, ForeignKey, UniqueConstraint, CheckConstraint
from sqlalchemy.orm import relationship

from app.database import Base


class WorkerService(Base):
    __tablename__ = "worker_services"

    id         = Column(Integer, primary_key=True, index=True)
    worker_id  = Column(Integer, ForeignKey("workers.id", ondelete="CASCADE"), nullable=False)
    service_id = Column(Integer, ForeignKey("services.id", ondelete="CASCADE"), nullable=False)
    hourly_rate = Column(Numeric(8, 2))

    # ── Constraints ───────────────────────────────────────────
    __table_args__ = (
        UniqueConstraint("worker_id", "service_id", name="uq_worker_service"),
        CheckConstraint("hourly_rate > 0", name="chk_hourly_rate"),
    )

    # ── Relationships ─────────────────────────────────────────
    worker  = relationship("Worker", back_populates="services")
    service = relationship("Service", back_populates="workers")

    def __repr__(self):
        return f"<WorkerService(worker_id={self.worker_id}, service_id={self.service_id}, rate={self.hourly_rate})>"

    @property
    def service_name(self):
        return self.service.name if self.service else None
