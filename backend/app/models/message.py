"""
SkillConnect — Messaging Models

Conversations are created when a booking is accepted (or manually started).
Messages belong to a conversation.
"""

from sqlalchemy import Column, Integer, Text, Boolean, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func

from app.database import Base


class Conversation(Base):
    __tablename__ = "conversations"

    id          = Column(Integer, primary_key=True, index=True)
    customer_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    worker_id   = Column(Integer, ForeignKey("workers.id", ondelete="CASCADE"), nullable=False)
    booking_id  = Column(Integer, ForeignKey("bookings.id", ondelete="SET NULL"), nullable=True)
    created_at  = Column(DateTime, nullable=False, server_default=func.now())
    updated_at  = Column(DateTime, nullable=False, server_default=func.now(), onupdate=func.now())

    # ── Relationships ─────────────────────────────────────────
    customer  = relationship("User", foreign_keys=[customer_id])
    worker    = relationship("Worker", foreign_keys=[worker_id])
    booking   = relationship("Booking")
    messages  = relationship("Message", back_populates="conversation",
                             cascade="all, delete-orphan",
                             order_by="Message.created_at")

    def __repr__(self):
        return f"<Conversation(id={self.id}, customer={self.customer_id}, worker={self.worker_id})>"


class Message(Base):
    __tablename__ = "messages"

    id              = Column(Integer, primary_key=True, index=True)
    conversation_id = Column(Integer, ForeignKey("conversations.id", ondelete="CASCADE"), nullable=False)
    sender_id       = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    content         = Column(Text, nullable=False)
    is_read         = Column(Boolean, nullable=False, default=False)
    created_at      = Column(DateTime, nullable=False, server_default=func.now())

    # ── Relationships ─────────────────────────────────────────
    conversation = relationship("Conversation", back_populates="messages")
    sender       = relationship("User", foreign_keys=[sender_id])

    def __repr__(self):
        return f"<Message(id={self.id}, sender={self.sender_id}, read={self.is_read})>"