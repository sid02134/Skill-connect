"""
SkillConnect — Workers Routes

ADDED: GET /workers/me and PATCH /workers/me so a worker can read and
update their own profile from the app without needing their worker ID.
"""

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session, joinedload

from app.database import get_db
from app.models.user import User
from app.models.worker import Worker
from app.models.service import Service
from app.models.worker_service import WorkerService
from app.schemas.worker import (
    WorkerDetailResponse, WorkerListResponse, WorkerUpdate,
)
from app.dependencies import get_current_user, require_role

router = APIRouter(prefix="/workers", tags=["Workers"])


def _get_worker_or_404(db: Session, user: User) -> Worker:
    worker = db.query(Worker).filter(Worker.user_id == user.id).first()
    if not worker:
        raise HTTPException(status_code=404, detail="Worker profile not found. Please complete setup.")
    return worker


def _worker_with_relations(db: Session, worker_id: int) -> Worker | None:
    return (
        db.query(Worker)
        .options(
            joinedload(Worker.user),
            joinedload(Worker.services).joinedload(WorkerService.service),
            joinedload(Worker.reviews),
        )
        .filter(Worker.id == worker_id)
        .first()
    )


# ── Worker self-service ───────────────────────────────────────

@router.get("/me", response_model=WorkerDetailResponse)
def get_my_worker_profile(
    current_user: User = Depends(require_role("worker")),
    db: Session = Depends(get_db),
):
    """Worker fetches their own full profile."""
    worker = _get_worker_or_404(db, current_user)
    full = _worker_with_relations(db, worker.id)
    return full


@router.patch("/me", response_model=WorkerDetailResponse)
def update_my_worker_profile(
    data: WorkerUpdate,
    current_user: User = Depends(require_role("worker")),
    db: Session = Depends(get_db),
):
    """Worker updates their own profile (bio, experience, area, availability)."""
    worker = _get_worker_or_404(db, current_user)

    for field, value in data.model_dump(exclude_unset=True).items():
        setattr(worker, field, value)

    db.commit()
    db.refresh(worker)
    return _worker_with_relations(db, worker.id)


# ── Public listing ────────────────────────────────────────────

@router.get("/", response_model=list[WorkerListResponse])
def list_workers(
    service_id: int = Query(None),
    area: str = Query(None),
    min_rating: float = Query(None, ge=0, le=5),
    available_only: bool = Query(False),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
):
    query = (
        db.query(Worker)
        .options(
            joinedload(Worker.user),
            joinedload(Worker.services).joinedload(WorkerService.service),
        )
    )
    if service_id:
        query = query.filter(
            Worker.services.any(WorkerService.service_id == service_id)
        )
    if area:
        query = query.filter(Worker.service_area.ilike(f"%{area}%"))
    if min_rating:
        query = query.filter(Worker.rating_avg >= min_rating)
    if available_only:
        query = query.filter(Worker.is_available == True)

    return query.order_by(Worker.rating_avg.desc()).offset(skip).limit(limit).all()


@router.get("/{worker_id}", response_model=WorkerDetailResponse)
def get_worker_detail(
    worker_id: int,
    db: Session = Depends(get_db),
):
    worker = _worker_with_relations(db, worker_id)
    if not worker:
        raise HTTPException(status_code=404, detail="Worker not found")
    return worker