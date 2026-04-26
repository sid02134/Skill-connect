import sys
import os
import random
import string
from datetime import datetime, timedelta

# Add backend to path
sys.path.insert(0, os.path.abspath(os.path.dirname(__file__)))

from faker import Faker
from sqlalchemy.orm import Session
from passlib.context import CryptContext

from app.database import engine, Base
from app import models

fake = Faker('en_IN')
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def get_password_hash(password):
    # Hardcoded hash for 'password123' to bypass passlib bug
    return "$2b$12$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjIQqiRQYq"

def seed_db():
    print("Starting database seeding...")
    
    # Drop tables to apply new schema changes
    Base.metadata.drop_all(bind=engine)
    # Create tables if not exist
    Base.metadata.create_all(bind=engine)
    
    with Session(engine) as session:
        # Generate Customers
        print("Generating 50 Customers...")
        customers = []
        for _ in range(50):
            customer = models.User(
                full_name=fake.name(),
                email=fake.unique.email(),
                phone=f"+91{fake.numerify('##########')}",
                password_hash=get_password_hash("password123"),
                role="customer",
                address=fake.address().replace('\n', ', '),
                preferred_language=random.choice(["en", "hi", "mr", "ta"]),
                latitude=float(fake.latitude()),
                longitude=float(fake.longitude())
            )
            customers.append(customer)
        session.add_all(customers)
        session.commit()
        
        # Generate Workers
        print("Generating 50 Workers...")
        workers = []
        for _ in range(50):
            worker_user = models.User(
                full_name=fake.name(),
                email=fake.unique.email(),
                phone=f"+91{fake.numerify('##########')}",
                password_hash=get_password_hash("password123"),
                role="worker",
                address=fake.address().replace('\n', ', '),
                preferred_language=random.choice(["en", "hi", "mr", "ta"]),
                latitude=float(fake.latitude()),
                longitude=float(fake.longitude())
            )
            session.add(worker_user)
            session.commit()
            session.refresh(worker_user)
            
            worker = models.Worker(
                user_id=worker_user.id,
                rating_avg=round(random.uniform(3.5, 5.0), 2),
                bio=fake.text(max_nb_chars=200),
                experience_years=random.randint(1, 20)
            )
            workers.append(worker)
        session.add_all(workers)
        session.commit()
        
        # Generate Services
        print("Generating Services (at least 50)...")
        services = []
        categories = ['Plumber', 'Electrician', 'Carpenter', 'Cleaner', 'Driver', 'Cook', 'Painter', 'AC Service', 'Pest Control']
        for _ in range(60):
            base_category = random.choice(categories)
            service = models.Service(
                name=f"{base_category} - {fake.unique.word()}",
                description=fake.catch_phrase(),
                icon_url="https://example.com/icon.png"
            )
            services.append(service)
        session.add_all(services)
        session.commit()
        
        # Generate WorkerServices
        print("Generating WorkerServices...")
        worker_services = []
        for worker in workers:
            # Assign 2-5 services per worker
            assigned_services = random.sample(services, random.randint(2, 5))
            for service in assigned_services:
                ws = models.WorkerService(
                    worker_id=worker.id,
                    service_id=service.id
                )
                worker_services.append(ws)
        session.add_all(worker_services)
        session.commit()
        
        # Generate Bookings
        print("Generating 80 Bookings...")
        bookings = []
        for _ in range(80):
            customer = random.choice(customers)
            worker = random.choice(workers)
            service = random.choice(services)
            status_choices = ["requested", "accepted", "rejected", "completed", "cancelled"]
            status = random.choice(status_choices)
            
            random_date = fake.future_datetime(end_date='+30d')
            booking = models.Booking(
                customer_id=customer.id,
                worker_id=worker.id,
                service_id=service.id,
                status=status,
                start_date=random_date.date(),
                scheduled_time=random_date.time(),
                address=customer.address,
                notes=fake.sentence(),
                completion_code=''.join(random.choices(string.digits, k=6)) if status == 'completed' else None,
                price=random.randint(500, 5000) + random.randint(0, 1000),
                is_viewed_by_customer=random.choice([True, False]),
                is_viewed_by_worker=random.choice([True, False])
            )
            bookings.append(booking)
        session.add_all(bookings)
        session.commit()
        
        # Generate Reviews
        print("Generating 60 Reviews...")
        reviews = []
        completed_bookings = [b for b in bookings if b.status == "completed"]
        for booking in random.sample(completed_bookings, min(60, len(completed_bookings))):
            review = models.Review(
                booking_id=booking.id,
                customer_id=booking.customer_id,
                worker_id=booking.worker_id,
                rating=random.randint(1, 5),
                comment=fake.text(max_nb_chars=150)
            )
            reviews.append(review)
        session.add_all(reviews)
        session.commit()
        
        # Generate JobPosts
        print("Generating 60 JobPosts...")
        job_posts = []
        for _ in range(60):
            customer = random.choice(customers)
            service = random.choice(services)
            job_post = models.JobPost(
                customer_id=customer.id,
                service_id=service.id,
                title=fake.catch_phrase(),
                description=fake.text(max_nb_chars=300),
                budget=random.randint(500, 10000),
                location=fake.city() + ', India',
                latitude=float(fake.latitude()),
                longitude=float(fake.longitude()),
                status=random.choice(["open", "closed"])
            )
            job_posts.append(job_post)
        session.add_all(job_posts)
        session.commit()
        
        # Generate JobApplications
        print("Generating 80 JobApplications...")
        job_apps = []
        seen_apps = set()
        
        while len(job_apps) < 80:
            job_post = random.choice(job_posts)
            worker = random.choice(workers)
            
            if (job_post.id, worker.id) in seen_apps:
                continue
            
            seen_apps.add((job_post.id, worker.id))
            job_app = models.JobApplication(
                job_post_id=job_post.id,
                worker_id=worker.id,
                cover_letter=fake.text(max_nb_chars=200),
                proposed_rate=job_post.budget + random.randint(-500, 500) if job_post.budget else random.randint(500, 5000),
                status=random.choice(["pending", "accepted", "rejected"]),
                completion_code=''.join(random.choices(string.digits, k=6))
            )
            job_apps.append(job_app)
        session.add_all(job_apps)
        session.commit()
        
        # Generate Conversations and Messages
        print("Generating Conversations and Messages...")
        conversations = []
        for _ in range(60):
            customer = random.choice(customers)
            worker = random.choice(workers)
            conversation = models.Conversation(
                customer_id=customer.id,
                worker_id=worker.id,
                booking_id=random.choice(bookings).id if random.random() > 0.5 else None
            )
            conversations.append(conversation)
        session.add_all(conversations)
        session.commit()
        
        messages = []
        for conversation in conversations:
            for _ in range(random.randint(1, 5)):
                message = models.Message(
                    conversation_id=conversation.id,
                    sender_id=random.choice([conversation.customer_id, conversation.worker_id]),
                    content=fake.sentence(),
                    is_read=random.choice([True, False])
                )
                messages.append(message)
        session.add_all(messages)
        session.commit()

        print("Database seeded successfully!")

if __name__ == "__main__":
    seed_db()
