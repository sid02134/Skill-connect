import sqlalchemy
from app.database import engine, SessionLocal
from app.models.user import User
from app.schemas.job_post import JobPostCreate
from app.routes.job_posts import create_job_post

db = SessionLocal()
user = db.query(User).filter(User.role == "customer").first()

data = JobPostCreate(
    title="Need a plumber immediately",
    description="I have a big big issue over here with my plumbing",
    location="Sector 45, Gurgaon",
    budget=1500,
)

try:
    post = create_job_post(data=data, current_user=user, db=db)
    print("SUCCESS")
    print(post)
except Exception as e:
    print("ERROR:", str(e))
    import traceback
    traceback.print_exc()

db.close()
