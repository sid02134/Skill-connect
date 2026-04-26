"""
SkillConnect — FastAPI Application Entry Point

Run with:
    uvicorn app.main:app --reload

NEW ROUTES ADDED:
  /job-posts  — customer CRUD + worker applications
  /messages   — conversations + messaging
  /auth/profile (PATCH) — profile update
  /auth/search (GET)    — global search
"""

from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.database import engine, Base
from app.routes import auth, workers, bookings, reviews, services, upload
from app.routes import job_posts, messages

# Import all models so Base.metadata knows about them
import app.models  # noqa: F401


@asynccontextmanager
async def lifespan(app: FastAPI):
    try:
        Base.metadata.create_all(bind=engine)
        print("[OK] Database tables created / verified")
    except Exception as e:
        print(f"[WARNING] Database connection failed: {e}")
    yield


app = FastAPI(
    title="SkillConnect API",
    description="Marketplace connecting users with blue-collar workers",
    version="2.0.0",
    lifespan=lifespan,
    docs_url="/docs",
    redoc_url="/redoc",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Routers ───────────────────────────────────────────────────
app.include_router(auth.router)
app.include_router(services.router)
app.include_router(workers.router)
app.include_router(bookings.router)
app.include_router(reviews.router)
app.include_router(upload.router)
app.include_router(job_posts.router)
app.include_router(messages.router)


@app.get("/", tags=["Health"])
def root():
    return {"app": "SkillConnect API", "status": "running", "version": "2.0.0", "docs": "/docs"}
