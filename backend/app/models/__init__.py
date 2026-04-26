# SkillConnect — Model Registry
# Import all models here so SQLAlchemy's Base.metadata knows about them
# and create_all() creates every table.

from app.models.user import User                    # noqa: F401
from app.models.worker import Worker                # noqa: F401
from app.models.service import Service              # noqa: F401
from app.models.worker_service import WorkerService # noqa: F401
from app.models.booking import Booking              # noqa: F401
from app.models.review import Review                # noqa: F401
from app.models.job_post import JobPost             # noqa: F401
from app.models.job_application import JobApplication  # noqa: F401
from app.models.message import Conversation, Message   # noqa: F401