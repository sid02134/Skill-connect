"""
SkillConnect — Review Routes

Handles submitting reviews (only for completed bookings)
and listing reviews for a worker.
"""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.database import get_db
from app.models.user import User
from app.models.booking import Booking
from app.models.review import Review
from app.models.worker import Worker
from app.schemas.review import ReviewCreate, ReviewResponse
from app.dependencies import get_current_user, require_role

router = APIRouter(prefix="/reviews", tags=["Reviews"])


@router.post("/", response_model=ReviewResponse, status_code=status.HTTP_201_CREATED)
def create_review(
    review_data: ReviewCreate,
    current_user: User = Depends(require_role("customer")),
    db: Session = Depends(get_db),
):
    """Submit a review for a completed booking (only customers can review)."""

    # Verify booking exists
    booking = db.query(Booking).filter(Booking.id == review_data.booking_id).first()
    if not booking:
        raise HTTPException(status_code=404, detail="Booking not found")

    # Only the customer who made the booking can review
    if booking.customer_id != current_user.id:
        raise HTTPException(status_code=403, detail="You can only review your own bookings")

    # Only completed bookings can be reviewed
    if booking.status != "completed":
        raise HTTPException(status_code=400, detail="Can only review completed bookings")

    # Check if already reviewed
    if db.query(Review).filter(Review.booking_id == review_data.booking_id).first():
        raise HTTPException(status_code=400, detail="Booking already has a review")

    # Create review
    new_review = Review(
        booking_id=review_data.booking_id,
        customer_id=current_user.id,
        worker_id=booking.worker_id,
        rating=review_data.rating,
        comment=review_data.comment,
    )
    db.add(new_review)

    # ── Update worker's average rating ────────────────────────
    worker = db.query(Worker).filter(Worker.id == booking.worker_id).first()
    if worker:
        total = worker.total_reviews
        current_avg = float(worker.rating_avg or 0)
        new_avg = ((current_avg * total) + review_data.rating) / (total + 1)
        worker.rating_avg = round(new_avg, 1)
        worker.total_reviews = total + 1

    db.commit()
    db.refresh(new_review)
    return new_review


@router.get("/worker/{worker_id}", response_model=list[ReviewResponse])
def get_worker_reviews(worker_id: int, db: Session = Depends(get_db)):
    """List all reviews for a specific worker (public)."""
    reviews = db.query(Review).filter(Review.worker_id == worker_id).order_by(Review.created_at.desc()).all()
    return reviews
