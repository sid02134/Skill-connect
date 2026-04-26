"""
SkillConnect — Database Connection

Sets up SQLAlchemy engine, session factory, and Base class
for PostgreSQL connection.

Supports both local (psycopg) and cloud (Supabase/psycopg2) connections.
"""

from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, declarative_base

from app.config import settings

# ── Build Database URL ────────────────────────────────────────
# Supabase gives URLs starting with "postgresql://" which works
# with psycopg2. For local dev we use "postgresql+psycopg://".
# This logic auto-detects and normalises the URL.

db_url = settings.DATABASE_URL

# Render/Supabase may provide "postgres://" (legacy) — fix it
if db_url.startswith("postgres://"):
    db_url = db_url.replace("postgres://", "postgresql://", 1)

# If the URL has no driver specified, add psycopg2 for cloud compatibility
if db_url.startswith("postgresql://"):
    db_url = db_url.replace("postgresql://", "postgresql+psycopg2://", 1)

# ── SSL for cloud databases (Supabase requires it) ───────────
connect_args = {}
if "supabase" in db_url or "render" in db_url:
    connect_args["sslmode"] = "require"

# ── SQLAlchemy Engine ─────────────────────────────────────────
engine = create_engine(
    db_url,
    echo=False,
    pool_pre_ping=True,       # Auto-reconnect stale connections
    pool_size=5,              # Connection pool for production
    max_overflow=10,
    connect_args=connect_args,
)

# ── Session Factory ───────────────────────────────────────────
# Each request gets its own database session via dependency injection
SessionLocal = sessionmaker(
    autocommit=False,
    autoflush=False,
    bind=engine,
)

# ── Base Class ────────────────────────────────────────────────
# All ORM models inherit from this base
Base = declarative_base()


def get_db():
    """
    FastAPI dependency that provides a database session.
    Automatically closes the session when the request is done.

    Usage in routes:
        @router.get("/example")
        def example(db: Session = Depends(get_db)):
            ...
    """
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
