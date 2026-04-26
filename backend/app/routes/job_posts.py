"""
SkillConnect — Job Posts & Applications Routes

Customers post jobs → workers browse & apply → customers accept/reject.
"""

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session, joinedload

from app.database import get_db
from app.models.user import User
from app.models.worker import Worker
from app.models.service import Service
from app.models.job_post import JobPost
from app.models.job_application import JobApplication
from app.models.booking import Booking
from app.schemas.job_post import (
    JobPostCreate, JobPostUpdate, JobPostResponse,
    JobPostCustomerResponse, JobApplicationSummary,
    JobApplicationCreate, ApplicationStatusUpdate, ApplicationCompleteRequest, JobApplicationResponse,
)
from app.dependencies import get_current_user, require_role

router = APIRouter(prefix="/job-posts", tags=["Job Posts"])


# ── Helpers ───────────────────────────────────────────────────

def _enrich_post(post: JobPost, db: Session, requester: User) -> JobPostResponse:
    apps = []
    # DIAGNOSTIC LOGGING
    print(f"DEBUG: Enriching post {post.id}. Owner: {post.customer_id}, Requester: {requester.id}")
    
    if int(post.customer_id) == int(requester.id):
        print(f"DEBUG: User is owner. Found {len(post.applications)} applications.")
        for app in post.applications:
            w = app.worker
            if not w:
                print(f"DEBUG: Worker profile missing for application {app.id}")
            apps.append(JobApplicationSummary(
                id=app.id,
                job_post_id=app.job_post_id,
                worker_id=app.worker_id,
                worker_name=w.full_name if w else "Unknown Worker",
                worker_rating=float(w.rating_avg) if w else 0.0,
                proposed_rate=app.proposed_rate,
                status=app.status,
                completion_code=app.completion_code,
                worker_image=w.profile_image_url if w else None,
                created_at=app.created_at,
            ))
    return JobPostResponse(
        id=post.id,
        customer_id=post.customer_id,
        service_id=post.service_id,
        title=post.title,
        description=post.description,
        budget=post.budget,
        location=post.location,
        status=post.status,
        latitude=post.latitude,
        longitude=post.longitude,
        created_at=post.created_at,
        updated_at=post.updated_at,
        customer=JobPostCustomerResponse(
            id=post.customer.id,
            full_name=post.customer.full_name,
            profile_image_url=post.customer.profile_image_url,
        ) if post.customer else None,
        service_name=post.service.name if post.service else None,
        application_count=len(post.applications),
        applications=apps,
    )


# ── Customer: CRUD Job Posts ──────────────────────────────────

@router.post("/", response_model=JobPostResponse, status_code=status.HTTP_201_CREATED)
def create_job_post(
    data: JobPostCreate,
    current_user: User = Depends(require_role("customer")),
    db: Session = Depends(get_db),
):
    if data.service_id:
        if not db.query(Service).filter(Service.id == data.service_id).first():
            raise HTTPException(status_code=404, detail="Service not found")

    post = JobPost(
        customer_id=current_user.id,
        service_id=data.service_id,
        title=data.title,
        description=data.description,
        budget=data.budget,
        location=data.location,
        latitude=data.latitude,
        longitude=data.longitude,
    )
    db.add(post)
    db.commit()
    db.refresh(post)

    post = (
        db.query(JobPost)
        .options(
            joinedload(JobPost.customer),
            joinedload(JobPost.service),
            joinedload(JobPost.applications).joinedload(JobApplication.worker).joinedload(Worker.user),
        )
        .filter(JobPost.id == post.id)
        .first()
    )
    return _enrich_post(post, db, current_user)


@router.get("/my", response_model=list[JobPostResponse])
def get_my_job_posts(
    current_user: User = Depends(require_role("customer")),
    db: Session = Depends(get_db),
):
    posts = (
        db.query(JobPost)
        .options(
            joinedload(JobPost.customer),
            joinedload(JobPost.service),
            joinedload(JobPost.applications).joinedload(JobApplication.worker).joinedload(Worker.user),
        )
        .filter(JobPost.customer_id == current_user.id)
        .order_by(JobPost.created_at.desc())
        .all()
    )
    return [_enrich_post(p, db, current_user) for p in posts]


@router.get("/", response_model=list[JobPostResponse])
def list_open_job_posts(
    service_id: int = Query(None),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """All open job posts — visible to workers to browse and apply."""
    query = (
        db.query(JobPost)
        .options(
            joinedload(JobPost.customer),
            joinedload(JobPost.service),
            joinedload(JobPost.applications).joinedload(JobApplication.worker).joinedload(Worker.user),
        )
        .filter(JobPost.status == "open")
    )
    if service_id:
        query = query.filter(JobPost.service_id == service_id)
    posts = query.order_by(JobPost.created_at.desc()).offset(skip).limit(limit).all()
    return [_enrich_post(p, db, current_user) for p in posts]


@router.patch("/{post_id}", response_model=JobPostResponse)
def update_job_post(
    post_id: int,
    data: JobPostUpdate,
    current_user: User = Depends(require_role("customer")),
    db: Session = Depends(get_db),
):
    post = db.query(JobPost).filter(JobPost.id == post_id).first()
    if not post:
        raise HTTPException(status_code=404, detail="Job post not found")
    if post.customer_id != current_user.id:
        raise HTTPException(status_code=403, detail="Not your job post")

    for field, value in data.model_dump(exclude_unset=True).items():
        setattr(post, field, value)
    db.commit()
    db.refresh(post)

    post = (
        db.query(JobPost)
        .options(
            joinedload(JobPost.customer),
            joinedload(JobPost.service),
            joinedload(JobPost.applications).joinedload(JobApplication.worker).joinedload(Worker.user),
        )
        .filter(JobPost.id == post.id)
        .first()
    )
    return _enrich_post(post, db, current_user)


@router.delete("/{post_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_job_post(
    post_id: int,
    current_user: User = Depends(require_role("customer")),
    db: Session = Depends(get_db),
):
    post = db.query(JobPost).filter(JobPost.id == post_id).first()
    if not post:
        raise HTTPException(status_code=404, detail="Job post not found")
    if post.customer_id != current_user.id:
        raise HTTPException(status_code=403, detail="Not your job post")
    db.delete(post)
    db.commit()


# ── Worker: Applications ──────────────────────────────────────

@router.post("/{post_id}/apply", response_model=JobApplicationResponse, status_code=201)
def apply_to_job(
    post_id: int,
    data: JobApplicationCreate,
    current_user: User = Depends(require_role("worker")),
    db: Session = Depends(get_db),
):
    post = db.query(JobPost).filter(JobPost.id == post_id, JobPost.status == "open").first()
    if not post:
        raise HTTPException(status_code=404, detail="Job post not found or closed")

    worker = db.query(Worker).filter(Worker.user_id == current_user.id).first()
    if not worker:
        raise HTTPException(status_code=400, detail="Worker profile not found")

    existing = db.query(JobApplication).filter(
        JobApplication.job_post_id == post_id,
        JobApplication.worker_id == worker.id,
    ).first()
    if existing:
        raise HTTPException(status_code=400, detail="Already applied to this job")

    app = JobApplication(
        job_post_id=post_id,
        worker_id=worker.id,
        cover_letter=data.cover_letter,
        proposed_rate=data.proposed_rate,
    )
    db.add(app)
    db.commit()
    db.refresh(app)

    return JobApplicationResponse(
        id=app.id,
        job_post_id=app.job_post_id,
        worker_id=app.worker_id,
        cover_letter=app.cover_letter,
        proposed_rate=app.proposed_rate,
        status=app.status,
        completion_code=app.completion_code,
        created_at=app.created_at,
        updated_at=app.updated_at,
        worker_name=worker.full_name,
        worker_rating=float(worker.rating_avg),
        worker_image=worker.profile_image_url,
    )


@router.patch("/{post_id}/applications/{app_id}", response_model=JobApplicationResponse)
def update_application_status(
    post_id: int,
    app_id: int,
    data: ApplicationStatusUpdate,
    current_user: User = Depends(require_role("customer")),
    db: Session = Depends(get_db),
):
    """Customer accepts or rejects a worker's application."""
    post = db.query(JobPost).filter(JobPost.id == post_id, JobPost.customer_id == current_user.id).first()
    if not post:
        # Check if it exists at all to distinguish between 404 and 403
        if not db.query(JobPost).filter(JobPost.id == post_id).first():
            raise HTTPException(status_code=404, detail="Job post not found")
        raise HTTPException(status_code=403, detail="Access denied: You are not the owner of this job post.")

    app = (
        db.query(JobApplication)
        .options(joinedload(JobApplication.worker).joinedload(Worker.user))
        .filter(JobApplication.id == app_id, JobApplication.job_post_id == post_id)
        .first()
    )
    if not app:
        raise HTTPException(status_code=404, detail="Application not found")

    import random, string
    if data.status.value == "accepted":
        if not app.completion_code:
            app.completion_code = "".join(random.choices(string.digits, k=5))
        
        post.status = "closed"
        # Create a booking automatically
        new_booking = Booking(
            customer_id=post.customer_id,
            worker_id=app.worker_id,
            service_id=post.service_id, # Can be None now
            status="accepted",
            start_date=app.created_at.date(), # Use application date as start
            address=post.location,
            price=app.proposed_rate,
            notes=f"Job Post: {post.title}\n{app.cover_letter or ''}",
            completion_code=app.completion_code,
            is_viewed_by_customer=False,
            is_viewed_by_worker=False
        )
        db.add(new_booking)

    app.status = data.status.value
    db.commit()
    db.refresh(app)

    return JobApplicationResponse(
        id=app.id,
        job_post_id=app.job_post_id,
        worker_id=app.worker_id,
        cover_letter=app.cover_letter,
        proposed_rate=app.proposed_rate,
        status=app.status,
        completion_code=app.completion_code,
        created_at=app.created_at,
        updated_at=app.updated_at,
        worker_name=app.worker.full_name if app.worker else None,
        worker_rating=float(app.worker.rating_avg) if app.worker else None,
        worker_image=app.worker.profile_image_url if app.worker else None,
    )


@router.get("/worker/my-applications", response_model=list[JobApplicationResponse])
def get_my_applications(
    current_user: User = Depends(require_role("worker")),
    db: Session = Depends(get_db),
):
    """Worker sees all jobs they applied to."""
    worker = db.query(Worker).filter(Worker.user_id == current_user.id).first()
    if not worker:
        return []
    apps = (
        db.query(JobApplication)
        .options(joinedload(JobApplication.worker).joinedload(Worker.user))
        .filter(JobApplication.worker_id == worker.id)
        .order_by(JobApplication.created_at.desc())
        .all()
    )
    return [
        JobApplicationResponse(
            id=a.id, job_post_id=a.job_post_id, worker_id=a.worker_id,
            cover_letter=a.cover_letter, proposed_rate=a.proposed_rate,
            status=a.status, created_at=a.created_at, updated_at=a.updated_at,
            worker_name=worker.full_name, worker_rating=float(worker.rating_avg),
            worker_image=worker.profile_image_url,
        ) for a in apps
    ]
@router.post("/{post_id}/applications/{app_id}/complete", response_model=JobApplicationResponse)
def complete_job_task(
    post_id: int,
    app_id: int,
    data: ApplicationCompleteRequest,
    current_user: User = Depends(require_role("worker")),
    db: Session = Depends(get_db),
):
    """Worker submits verification code to complete the task."""
    worker = db.query(Worker).filter(Worker.user_id == current_user.id).first()
    if not worker:
        raise HTTPException(status_code=400, detail="Worker profile not found")

    app = (
        db.query(JobApplication)
        .options(joinedload(JobApplication.worker).joinedload(Worker.user))
        .filter(JobApplication.id == app_id, JobApplication.job_post_id == post_id, JobApplication.worker_id == worker.id)
        .first()
    )
    if not app:
        raise HTTPException(status_code=404, detail="Application not found")
        
    if app.status != "accepted":
        raise HTTPException(status_code=400, detail="Task is not in accepted state")

    if app.completion_code and data.code.strip() == app.completion_code:
        app.status = "completed"
        # Since it's completed, the job post goes closed too
        post = db.query(JobPost).filter(JobPost.id == post_id).first()
        if post:
            post.status = "closed"
        db.commit()
        db.refresh(app)
    else:
        raise HTTPException(status_code=400, detail="Invalid completion code")

    return JobApplicationResponse(
        id=app.id,
        job_post_id=app.job_post_id,
        worker_id=app.worker_id,
        cover_letter=app.cover_letter,
        proposed_rate=app.proposed_rate,
        status=app.status,
        completion_code=app.completion_code,
        created_at=app.created_at,
        updated_at=app.updated_at,
        worker_name=app.worker.full_name if app.worker else None,
        worker_rating=float(app.worker.rating_avg) if app.worker else None,
        worker_image=app.worker.profile_image_url if app.worker else None,
    )
