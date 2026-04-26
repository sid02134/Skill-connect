"""
SkillConnect — Service Routes

Handles listing available service categories.
"""

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from pydantic import BaseModel
from datetime import datetime
from typing import Optional

from app.database import get_db
from app.models.service import Service

router = APIRouter(prefix="/services", tags=["Services"])


class ServiceResponse(BaseModel):
    """Schema for service category in API responses."""
    id: int
    name: str
    description: Optional[str] = None
    icon_url: Optional[str] = None
    created_at: datetime

    class Config:
        from_attributes = True


@router.get("/", response_model=list[ServiceResponse])
def list_services(db: Session = Depends(get_db)):
    """Get all available service categories."""
    return db.query(Service).order_by(Service.name).all()
