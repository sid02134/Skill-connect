"""
SkillConnect — Booking Routes (updated)

ADDED: worker phone + email now included in BookingWorkerResponse
so the customer can see contact details from the My Bookings screen.
"""

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session, joinedload

from app.database import get_db
from app.models.user import User
from app.models.booking import Booking
from app.models.worker import Worker
from app.models.service import Service
from app.models.message import Conversation
from app.schemas.booking import (
    BookingCreate, BookingResponse, BookingStatusUpdate,
    BookingWorkerResponse, BookingComplete,
)
from app.dependencies import get_current_user, require_role

router = APIRouter(prefix="/bookings", tags=["Bookings"])


# ── Helper ────────────────────────────────────────────────────

def _get_worker_for_user(db: Session, user: User) -> Worker | None:
    if user.role != "worker":
        return None
    return db.query(Worker).filter(Worker.user_id == user.id).first()


def _booking_with_relations(db: Session, booking_id: int) -> Booking | None:
    return (
        db.query(Booking)
        .options(
            joinedload(Booking.worker).joinedload(Worker.user),
            joinedload(Booking.service),
            joinedload(Booking.review),
        )
        .filter(Booking.id == booking_id)
        .first()
    )


def _booking_to_response(booking: Booking, requester_id: int | None = None) -> BookingResponse:
    """
    Build BookingResponse manually so we can inject phone/email
    from worker.user.
    
    Security: completion_code is ONLY returned if the requester is the customer.
    """
    worker_user = booking.worker.user if (booking.worker and booking.worker.user) else None
    
    # Defensive mapping: ensure we don't crash if relationships are missing
    worker_resp = None
    if booking.worker:
        worker_resp = BookingWorkerResponse(
            id=booking.worker.id,
            full_name=booking.worker.full_name,
            profile_image_url=booking.worker.profile_image_url,
            rating_avg=float(booking.worker.rating_avg),
            phone=worker_user.phone if worker_user else None,
            email=worker_user.email if worker_user else None,
        )
    return BookingResponse(
        id=booking.id,
        customer_id=booking.customer_id,
        worker_id=booking.worker_id,
        service_id=booking.service_id,
        status=booking.status,
        booking_type=booking.booking_type,
        start_date=booking.start_date,
        end_date=booking.end_date,
        scheduled_time=booking.scheduled_time,
        address=booking.address,
        notes=booking.notes,
        created_at=booking.created_at,
        updated_at=booking.updated_at,
        price=booking.price,
        is_viewed_by_customer=booking.is_viewed_by_customer,
        is_viewed_by_worker=booking.is_viewed_by_worker,
        completion_code=booking.completion_code if requester_id == booking.customer_id else None,
        is_reviewed=booking.review is not None,
        worker=worker_resp,
        service=booking.service,
    )


# ── Routes ────────────────────────────────────────────────────

@router.post("/", response_model=BookingResponse, status_code=status.HTTP_201_CREATED)
def create_booking(
    booking_data: BookingCreate,
    current_user: User = Depends(require_role("customer")),
    db: Session = Depends(get_db),
):
    worker = db.query(Worker).filter(Worker.id == booking_data.worker_id).first()
    if not worker:
        raise HTTPException(status_code=404, detail="Worker not found")

    service = db.query(Service).filter(Service.id == booking_data.service_id).first()
    if not service:
        raise HTTPException(status_code=404, detail="Service not found")

    if not worker.is_available:
        raise HTTPException(status_code=400, detail="Worker is currently unavailable")

    new_booking = Booking(
        customer_id=current_user.id,
        worker_id=booking_data.worker_id,
        service_id=booking_data.service_id,
        booking_type=booking_data.booking_type.value,
        start_date=booking_data.start_date,
        end_date=booking_data.end_date,
        scheduled_time=booking_data.scheduled_time,
        address=booking_data.address,
        notes=booking_data.notes,
    )
    db.add(new_booking)
    db.commit()
    db.refresh(new_booking)

    full_booking = _booking_with_relations(db, new_booking.id)
    return _booking_to_response(full_booking, requester_id=current_user.id)


@router.get("/my", response_model=list[BookingResponse])
def get_my_bookings(
    booking_status: str = Query(None),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    if current_user.role == "customer":
        query = (
            db.query(Booking)
            .options(
                joinedload(Booking.worker).joinedload(Worker.user),
                joinedload(Booking.service),
                joinedload(Booking.review),
            )
            .filter(Booking.customer_id == current_user.id)
        )
    else:
        worker = _get_worker_for_user(db, current_user)
        if not worker:
            return []
        query = (
            db.query(Booking)
            .options(
                joinedload(Booking.worker).joinedload(Worker.user),
                joinedload(Booking.service),
                joinedload(Booking.review),
            )
            .filter(Booking.worker_id == worker.id)
        )

    if booking_status:
        query = query.filter(Booking.status == booking_status)

    bookings = query.order_by(Booking.created_at.desc()).all()
    print(f"DEBUG: Found {len(bookings)} bookings for user {current_user.id} ({current_user.role})")
    
    return [_booking_to_response(b, requester_id=current_user.id) for b in bookings]


@router.get("/{booking_id}", response_model=BookingResponse)
def get_booking(
    booking_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    booking = _booking_with_relations(db, booking_id)
    if not booking:
        raise HTTPException(status_code=404, detail="Booking not found")

    is_customer = booking.customer_id == current_user.id
    worker = _get_worker_for_user(db, current_user)
    is_worker = worker and booking.worker_id == worker.id

    if not is_customer and not is_worker:
        user_info = f" (User: {current_user.id}, Role: {current_user.role})"
        raise HTTPException(status_code=403, detail=f"Access denied: You are not involved in this booking.{user_info}")

    return _booking_to_response(booking, requester_id=current_user.id)


@router.patch("/{booking_id}/status", response_model=BookingResponse)
def update_booking_status(
    booking_id: int,
    update: BookingStatusUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    booking = db.query(Booking).filter(Booking.id == booking_id).first()
    if not booking:
        raise HTTPException(status_code=404, detail="Booking not found")

    is_customer = booking.customer_id == current_user.id
    worker = _get_worker_for_user(db, current_user)
    is_worker = worker and booking.worker_id == worker.id

    if not is_customer and not is_worker:
        user_info = f" (User: {current_user.id}, Role: {current_user.role})"
        raise HTTPException(status_code=403, detail=f"Access denied: You are not authorized to update this booking status.{user_info}")

    new_status = update.status.value

    worker_transitions = {
        "requested": ["accepted", "rejected"],
        "accepted":  ["completed", "cancelled"],
    }
    customer_transitions = {
        "requested": ["cancelled"],
        "accepted":  ["cancelled"],
    }

    if is_worker:
        allowed = worker_transitions.get(booking.status, [])
    else:
        allowed = customer_transitions.get(booking.status, [])

    if new_status not in allowed:
        role_label = "worker" if is_worker else "customer"
        raise HTTPException(
            status_code=400,
            detail=f"As {role_label}, cannot change status from '{booking.status}' to '{new_status}'",
        )

    booking.status = new_status
    db.commit()
    db.refresh(booking)

    # Auto-create conversation when booking is accepted
    if new_status == "accepted":
        existing_conv = db.query(Conversation).filter(
            Conversation.booking_id == booking.id
        ).first()
        if not existing_conv:
            conv = Conversation(
                customer_id=booking.customer_id,
                worker_id=booking.worker_id,
                booking_id=booking.id,
            )
            db.add(conv)
            db.commit()

    full_booking = _booking_with_relations(db, booking.id)
    return _booking_to_response(full_booking, requester_id=current_user.id)


@router.patch("/{booking_id}/complete", response_model=BookingResponse)
def complete_booking(
    booking_id: int,
    data: BookingComplete,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Worker enters 5-digit code to complete the booking."""
    booking = db.query(Booking).filter(Booking.id == booking_id).first()
    if not booking:
        raise HTTPException(status_code=404, detail="Booking not found")

    # Access check: Must be the assigned worker
    worker = db.query(Worker).filter(Worker.user_id == current_user.id).first()
    if not worker or booking.worker_id != worker.id:
        raise HTTPException(status_code=403, detail="Access denied: You are not the worker for this job.")

    if booking.status != "accepted":
        raise HTTPException(status_code=400, detail=f"Cannot complete job in '{booking.status}' status.")

    if not booking.completion_code or data.code.strip() != booking.completion_code:
        raise HTTPException(status_code=400, detail="Invalid verification code.")

    booking.status = "completed"
    db.commit()
    db.refresh(booking)

    full_booking = _booking_with_relations(db, booking.id)
    return _booking_to_response(full_booking, requester_id=current_user.id)


@router.patch("/{booking_id}/viewed-worker", response_model=BookingResponse)
def mark_booking_viewed_worker(
    booking_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    booking = db.query(Booking).filter(Booking.id == booking_id).first()
    if not booking:
        raise HTTPException(status_code=404, detail="Booking not found")

    # Access check: Must be the worker assigned to this booking
    worker = db.query(Worker).filter(Worker.user_id == current_user.id).first()
    if not worker or booking.worker_id != worker.id:
        raise HTTPException(status_code=403, detail="Access denied: You can only mark your own jobs as viewed.")

    booking.is_viewed_by_worker = True
    db.commit()
    db.refresh(booking)

    full_booking = _booking_with_relations(db, booking.id)
    return _booking_to_response(full_booking, requester_id=current_user.id)


@router.patch("/{booking_id}/viewed", response_model=BookingResponse)
def mark_booking_viewed(
    booking_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    booking = db.query(Booking).filter(Booking.id == booking_id).first()
    if not booking:
        raise HTTPException(status_code=404, detail="Booking not found")

    if booking.customer_id != current_user.id:
        raise HTTPException(status_code=403, detail="Access denied: You can only mark your own bookings as viewed.")

    booking.is_viewed_by_customer = True
    db.commit()
    db.refresh(booking)

    full_booking = _booking_with_relations(db, booking.id)
    return _booking_to_response(full_booking, requester_id=current_user.id)