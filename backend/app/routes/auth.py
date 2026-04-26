"""
SkillConnect — Auth Routes

UPDATED: Added PATCH /auth/profile for editing user info,
and GET /search for global worker + job search.
"""

from fastapi import APIRouter, Depends, HTTPException, Query, status, File, UploadFile
from sqlalchemy.orm import Session, joinedload

from app.database import get_db
from app.models.user import User
from app.models.worker import Worker
from app.models.worker_service import WorkerService
from app.models.service import Service
from app.schemas.user import (
    UserProfileUpdate, UserResponse, UserLogin, UserCreate, LoginResponse
)
from app.schemas.worker import WorkerDetailResponse, WorkerServiceResponse
from app.dependencies import get_current_user
from app.config import settings
# removed stale self-import

import bcrypt
from app.cloudinary_upload import upload_image
from jose import jwt
from datetime import datetime, timedelta
import os

router = APIRouter(prefix="/auth", tags=["Auth"])


def _hash_password(password: str) -> str:
    return bcrypt.hashpw(password.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")


def _verify_password(plain: str, hashed: str) -> bool:
    return bcrypt.checkpw(plain.encode("utf-8"), hashed.encode("utf-8"))


def _create_token(user_id: int) -> str:
    exp = datetime.utcnow() + timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    return jwt.encode({"sub": str(user_id), "exp": exp}, settings.SECRET_KEY, algorithm=settings.ALGORITHM)


# ── Signup ────────────────────────────────────────────────────

@router.post("/signup", response_model=UserResponse, status_code=status.HTTP_201_CREATED)
def signup(data: UserCreate, db: Session = Depends(get_db)):
    if db.query(User).filter(User.email == data.email).first():
        raise HTTPException(status_code=400, detail="Email already registered")
    if db.query(User).filter(User.phone == data.phone).first():
        raise HTTPException(status_code=400, detail="Phone already registered")
    if data.role not in ("customer", "worker"):
        raise HTTPException(status_code=400, detail="Role must be 'customer' or 'worker'")

    user = User(
        full_name=data.full_name,
        email=data.email,
        phone=data.phone,
        password_hash=_hash_password(data.password),
        role=data.role,
        address=data.address,
        preferred_language=data.preferred_language,
        latitude=data.latitude,
        longitude=data.longitude
    )
    db.add(user)
    db.flush()

    if user.role == "worker":
        db.add(Worker(user_id=user.id))

    db.commit()
    db.refresh(user)
    return user


@router.post("/login", response_model=LoginResponse)
def login(data: UserLogin, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.email == data.email).first()
    if not user or not _verify_password(data.password, user.password_hash):
        raise HTTPException(status_code=401, detail="Invalid email or password")

    token = _create_token(user.id)
    return LoginResponse(access_token=token, token_type="bearer", role=user.role, user_id=user.id)


@router.get("/me", response_model=UserResponse)
def get_me(current_user: User = Depends(get_current_user)):
    return current_user


@router.patch("/profile", response_model=UserResponse)
def update_profile(
    data: UserProfileUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Update the authenticated user's own profile."""
    if data.phone:
        existing = db.query(User).filter(
            User.phone == data.phone, User.id != current_user.id
        ).first()
        if existing:
            raise HTTPException(status_code=400, detail="Phone already in use")

    for field, value in data.model_dump(exclude_unset=True).items():
        setattr(current_user, field, value)
    db.commit()
    db.refresh(current_user)
    return current_user


@router.post("/profile/image", response_model=UserResponse)
def upload_profile_image(
    file: UploadFile = File(...),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Upload a profile image to Cloudinary and update the user's profile_image_url."""
    # upload_image validates the file extension and size internally
    upload_result = upload_image(file)
    current_user.profile_image_url = upload_result["url"]
    db.commit()
    db.refresh(current_user)
    return current_user


# ── Global Search ─────────────────────────────────────────────

@router.get("/search")
def global_search(
    q: str = Query(..., min_length=1, description="Search query"),
    db: Session = Depends(get_db),
):
    """
    Global search across workers (name, bio, service area, services offered).
    Handles: partial matches, case-insensitive, multi-word queries,
    minimum 1 char, trims whitespace.
    Returns list of worker summaries ranked by relevance (rating desc).
    """
    query = q.strip()
    if not query:
        return {"workers": [], "query": q}

    # Tokenise so "electrician pune" matches name=Rahul + area=Pune
    tokens = [t for t in query.lower().split() if t]

    base = (
        db.query(Worker)
        .options(
            joinedload(Worker.user),
            joinedload(Worker.services).joinedload(WorkerService.service),
        )
    )

    # Build filter: worker matches if ANY token matches name/bio/area/service
    from sqlalchemy import or_, and_
    results = []
    seen_ids = set()

    for token in tokens:
        like = f"%{token}%"
        matches = (
            base.filter(
                or_(
                    Worker.user.has(User.full_name.ilike(like)),
                    Worker.bio.ilike(like),
                    Worker.service_area.ilike(like),
                    Worker.services.any(
                        WorkerService.service.has(Service.name.ilike(like))
                    ),
                )
            )
            .order_by(Worker.rating_avg.desc())
            .limit(20)
            .all()
        )
        for w in matches:
            if w.id not in seen_ids:
                seen_ids.add(w.id)
                results.append(w)

    # Sort final list by rating descending
    results.sort(key=lambda w: float(w.rating_avg), reverse=True)

    workers_out = []
    for w in results[:20]:
        service_names = [ws.service.name for ws in w.services if ws.service]
        workers_out.append({
            "id": w.id,
            "full_name": w.full_name,
            "profile_image_url": w.profile_image_url,
            "rating_avg": float(w.rating_avg),
            "total_reviews": w.total_reviews,
            "experience_years": w.experience_years,
            "service_area": w.service_area,
            "is_available": w.is_available,
            "services": service_names,
        })

    return {"workers": workers_out, "query": query, "count": len(workers_out)}
