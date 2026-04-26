from app.database import SessionLocal
from app.models.booking import Booking
from app.models.worker import Worker
from app.models.user import User

db = SessionLocal()
b = db.query(Booking).filter(Booking.id == 81).first()
print(f"Booking 81: worker_id={b.worker_id if b else 'Not found'}, customer_id={b.customer_id if b else 'Not found'}, id={b.id if b else 'Not found'}")

user103 = db.query(User).filter(User.id == 103).first()
if user103:
    print(f"User 103 Role: {user103.role}")
    w103 = db.query(Worker).filter(Worker.user_id == 103).first()
    print(f"Worker for User 103: id={w103.id if w103 else 'Not found'}, user_id={w103.user_id if w103 else 'Not found'}")
else:
    print("User 103 not found")
db.close()
