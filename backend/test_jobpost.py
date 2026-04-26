from fastapi.testclient import TestClient
from app.main import app
from app.database import SessionLocal
from app.models.user import User
from app.dependencies import require_role

client = TestClient(app)

db = SessionLocal()
user = db.query(User).filter(User.role == "customer").first()
db.close()

# Mock the dependency
async def override_require_role():
    return user

app.dependency_overrides[require_role("customer")] = override_require_role

headers = {"Authorization": "Bearer fake"}
response = client.post("/job-posts/", headers=headers, json={
    "title": "Need a big plumber",
    "description": "Please fix my sinking pipe right now before I drown.",
    "location": "Sector 45, Gurgaon",
})
print("STATUS:", response.status_code)
print("BODY:", response.json())
