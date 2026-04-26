"""
SkillConnect — Messaging Routes

Conversations are auto-created when a booking is accepted.
Users can also manually start a conversation with a worker.
"""

from datetime import datetime

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session, joinedload
from sqlalchemy import or_, desc

from app.database import get_db
from app.models.user import User
from app.models.worker import Worker
from app.models.message import Conversation, Message
from app.schemas.message import (
    MessageCreate, MessageResponse,
    ConversationResponse, ConversationParticipant,
)
from app.dependencies import get_current_user

router = APIRouter(prefix="/messages", tags=["Messages"])


def _get_worker_id_for_user(db: Session, user: User) -> int | None:
    if user.role != "worker":
        return None
    w = db.query(Worker).filter(Worker.user_id == user.id).first()
    return w.id if w else None


def _build_conv_response(conv: Conversation, current_user: User) -> ConversationResponse:
    """Build ConversationResponse with other_party, last_message, unread_count."""
    is_customer = conv.customer_id == current_user.id

    if is_customer:
        # Other party is the worker → get their user record via Worker relationship
        other_name = conv.worker.full_name if conv.worker else "Worker"
        other_image = conv.worker.profile_image_url if conv.worker else None
        other_id = conv.worker.user_id if conv.worker else 0
    else:
        # Other party is the customer
        other_name = conv.customer.full_name if conv.customer else "Customer"
        other_image = conv.customer.profile_image_url if conv.customer else None
        other_id = conv.customer_id

    other_party = ConversationParticipant(
        id=other_id, name=other_name, image_url=other_image
    )

    msgs = conv.messages or []
    last_msg = msgs[-1] if msgs else None
    unread = sum(1 for m in msgs if not m.is_read and m.sender_id != current_user.id)

    return ConversationResponse(
        id=conv.id,
        customer_id=conv.customer_id,
        worker_id=conv.worker_id,
        booking_id=conv.booking_id,
        created_at=conv.created_at,
        updated_at=conv.updated_at,
        other_party=other_party,
        last_message=last_msg.content if last_msg else None,
        last_message_at=last_msg.created_at if last_msg else None,
        unread_count=unread,
    )


@router.get("/conversations", response_model=list[ConversationResponse])
def list_conversations(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """List all conversations for the current user (customer or worker)."""
    worker_id = _get_worker_id_for_user(db, current_user)

    query = db.query(Conversation).options(
        joinedload(Conversation.customer),
        joinedload(Conversation.worker).joinedload(Worker.user),
        joinedload(Conversation.messages),
    )

    if current_user.role == "customer":
        query = query.filter(Conversation.customer_id == current_user.id)
    else:
        if worker_id is None:
            return []
        query = query.filter(Conversation.worker_id == worker_id)

    convs = query.order_by(desc(Conversation.updated_at)).all()
    return [_build_conv_response(c, current_user) for c in convs]


@router.post("/conversations/start/{worker_id}", response_model=ConversationResponse, status_code=201)
def start_conversation(
    worker_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Customer manually starts a conversation with a worker."""
    if current_user.role != "customer":
        raise HTTPException(status_code=403, detail="Only customers can start conversations")

    worker = db.query(Worker).filter(Worker.id == worker_id).first()
    if not worker:
        raise HTTPException(status_code=404, detail="Worker not found")

    existing = db.query(Conversation).filter(
        Conversation.customer_id == current_user.id,
        Conversation.worker_id == worker_id,
        Conversation.booking_id.is_(None),
    ).first()

    if existing:
        # Return the existing conversation
        conv = db.query(Conversation).options(
            joinedload(Conversation.customer),
            joinedload(Conversation.worker).joinedload(Worker.user),
            joinedload(Conversation.messages),
        ).filter(Conversation.id == existing.id).first()
        return _build_conv_response(conv, current_user)

    conv = Conversation(
        customer_id=current_user.id,
        worker_id=worker_id,
    )
    db.add(conv)
    db.commit()
    db.refresh(conv)

    conv = db.query(Conversation).options(
        joinedload(Conversation.customer),
        joinedload(Conversation.worker).joinedload(Worker.user),
        joinedload(Conversation.messages),
    ).filter(Conversation.id == conv.id).first()
    return _build_conv_response(conv, current_user)


@router.get("/conversations/{conv_id}/messages", response_model=list[MessageResponse])
def get_messages(
    conv_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    conv = db.query(Conversation).filter(Conversation.id == conv_id).first()
    if not conv:
        raise HTTPException(status_code=404, detail="Conversation not found")

    worker_id = _get_worker_id_for_user(db, current_user)
    is_member = (conv.customer_id == current_user.id or
                 (worker_id and conv.worker_id == worker_id))
    if not is_member:
        raise HTTPException(status_code=403, detail="Access denied")

    # Mark all unread messages from the other party as read
    db.query(Message).filter(
        Message.conversation_id == conv_id,
        Message.sender_id != current_user.id,
        Message.is_read == False,
    ).update({"is_read": True})
    db.commit()

    return db.query(Message).filter(
        Message.conversation_id == conv_id
    ).order_by(Message.created_at).all()


@router.post("/conversations/{conv_id}/messages", response_model=MessageResponse, status_code=201)
def send_message(
    conv_id: int,
    data: MessageCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    conv = db.query(Conversation).filter(Conversation.id == conv_id).first()
    if not conv:
        raise HTTPException(status_code=404, detail="Conversation not found")

    worker_id = _get_worker_id_for_user(db, current_user)
    is_member = (conv.customer_id == current_user.id or
                 (worker_id and conv.worker_id == worker_id))
    if not is_member:
        raise HTTPException(status_code=403, detail="Access denied")

    msg = Message(
        conversation_id=conv_id,
        sender_id=current_user.id,
        content=data.content,
    )
    db.add(msg)
    # `msg.created_at` is assigned by the database on insert, so using it here
    # would write NULL into a non-nullable column before the flush.
    conv.updated_at = datetime.utcnow()
    db.commit()
    db.refresh(msg)
    return msg
