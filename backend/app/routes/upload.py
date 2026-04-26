"""
SkillConnect — Upload Routes

Handles profile image uploads for users and workers.
Images are stored on Cloudinary and the URL is saved in PostgreSQL.
"""

from fastapi import APIRouter, Depends, HTTPException, UploadFile, File, status
from sqlalchemy.orm import Session
from pydantic import BaseModel

from app.database import get_db
from app.models.user import User
from app.models.worker import Worker
from app.dependencies import get_current_user
from app.cloudinary_upload import upload_image

router = APIRouter(prefix="/upload", tags=["Upload"])


# ── Response Schema ───────────────────────────────────────────

class ImageUploadResponse(BaseModel):
    """Response after a successful image upload."""
    message: str
    image_url: str


# ── Routes ────────────────────────────────────────────────────

@router.post("/profile-image", response_model=ImageUploadResponse)
def upload_profile_image(
    file: UploadFile = File(..., description="Profile image (JPEG, PNG, or WebP, max 5 MB)"),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    Upload or replace the authenticated user's profile image.

    - Accepts JPEG, PNG, or WebP (max 5 MB)
    - Auto-crops to 500×500 (face-focused)
    - Stores the Cloudinary URL in the users table
    - Returns the new image URL
    """

    result = upload_image(file, folder="skillconnect/profiles")
    image_url = result["url"]

    # Save URL to the user's profile
    current_user.profile_image_url = image_url
    db.commit()
    db.refresh(current_user)

    return ImageUploadResponse(
        message="Profile image uploaded successfully",
        image_url=image_url,
    )


@router.post("/worker-image", response_model=ImageUploadResponse)
def upload_worker_portfolio_image(
    file: UploadFile = File(..., description="Work portfolio image (JPEG, PNG, or WebP, max 5 MB)"),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    Upload a portfolio/work-sample image for the worker's profile.

    Updates the worker's user profile_image_url.
    Workers must have a worker profile to use this endpoint.
    """

    if current_user.role != "worker":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only workers can upload worker images",
        )

    # Verify worker profile exists
    worker = db.query(Worker).filter(Worker.user_id == current_user.id).first()
    if not worker:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Worker profile not found. Create a worker profile first.",
        )

    result = upload_image(file, folder="skillconnect/workers")
    image_url = result["url"]

    # Save to the user's profile image
    current_user.profile_image_url = image_url
    db.commit()
    db.refresh(current_user)

    return ImageUploadResponse(
        message="Worker image uploaded successfully",
        image_url=image_url,
    )
