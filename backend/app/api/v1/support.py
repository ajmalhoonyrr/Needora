import uuid

from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.deps import current_user
from app.core.errors import conflict, forbidden, not_found
from app.db.models import Profile, SupportTicket, TicketMessage
from app.db.session import get_db
from app.integrations.storage import signed_url
from app.schemas.requests import NoteIn, TicketIn
from app.schemas.views import iso
from app.services import jobs as job_service
from app.services.events import queue_event
from app.services.platform import new_code

router = APIRouter(prefix="/support", tags=["support"])


def ticket_view(t: SupportTicket, messages: list[TicketMessage] | None = None) -> dict:
    data = {
        "id": str(t.id), "code": t.code, "topic": t.topic, "subject": t.subject, "status": t.status,
        "priority": t.priority, "job_id": str(t.job_id) if t.job_id else None,
        "created_at": iso(t.created_at), "updated_at": iso(t.updated_at),
    }
    if messages is not None:
        data["messages"] = [
            {"id": str(m.id), "body": m.body, "from_staff": m.from_staff,
             "attachments": [signed_url("support-evidence", p) for p in m.attachments], "created_at": iso(m.created_at)}
            for m in messages
        ]
    return data


@router.post("/tickets", status_code=201)
def create_ticket(body: TicketIn, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    if body.job_id:
        job_service.job_access(db, body.job_id, user)
    for m in body.media:
        if not m.path.startswith(f"{user.id}/"):
            raise forbidden("One of the files does not belong to you.")
    t = SupportTicket(code=new_code("TCK"), user_id=user.id, job_id=body.job_id, topic=body.topic, subject=body.subject,
                      priority="HIGH" if "safety" in body.topic.lower() else "NORMAL")
    db.add(t)
    db.flush()
    db.add(TicketMessage(ticket_id=t.id, author_id=user.id, body=body.body, attachments=[m.path for m in body.media]))
    queue_event(db, [], "ticket.new", ticket_id=str(t.id))
    db.commit()
    return ticket_view(t, [])


@router.get("/tickets")
def my_tickets(user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    rows = db.scalars(select(SupportTicket).where(SupportTicket.user_id == user.id).order_by(SupportTicket.updated_at.desc())).all()
    return {"items": [ticket_view(t) for t in rows]}


def _own(db: Session, ticket_id: str, user: Profile) -> SupportTicket:
    try:
        t = db.get(SupportTicket, uuid.UUID(ticket_id))
    except ValueError:
        t = None
    if t is None or t.user_id != user.id:
        raise not_found("Ticket")
    return t


@router.get("/tickets/{ticket_id}")
def get_ticket(ticket_id: str, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    t = _own(db, ticket_id, user)
    msgs = db.scalars(select(TicketMessage).where(TicketMessage.ticket_id == t.id).order_by(TicketMessage.created_at)).all()
    return ticket_view(t, msgs)


@router.post("/tickets/{ticket_id}/messages", status_code=201)
def reply(ticket_id: str, body: NoteIn, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    t = _own(db, ticket_id, user)
    if t.status == "CLOSED":
        raise conflict("TICKET_CLOSED", "This ticket is closed. Open a new one if you still need help.")
    db.add(TicketMessage(ticket_id=t.id, author_id=user.id, body=body.body,
                         attachments=[m.path for m in body.media if m.path.startswith(f"{user.id}/")]))
    t.status = "OPEN"
    queue_event(db, [t.user_id], "ticket.updated", ticket_id=str(t.id))
    db.commit()
    return get_ticket(ticket_id, user, db)
