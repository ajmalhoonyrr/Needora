"""Realtime events and push messages are queued on the DB session and only
sent after the transaction commits, so apps never see data that was rolled back."""

from sqlalchemy import event
from sqlalchemy.orm import Session

from app.core.realtime import STAFF_CHANNEL, hub, user_channel


def queue_event(db: Session, user_ids: list, event_type: str, staff: bool = True, **data):
    channels = [user_channel(uid) for uid in user_ids if uid]
    if staff:
        channels.append(STAFF_CHANNEL)
    db.info.setdefault("rt_events", []).append((channels, {"type": event_type, **data}))


def queue_push(db: Session, user_id, title: str, body: str, data: dict):
    db.info.setdefault("push_jobs", []).append((user_id, title, body, data))


@event.listens_for(Session, "after_commit")
def _flush_events(session: Session):
    events = session.info.pop("rt_events", [])
    pushes = session.info.pop("push_jobs", [])
    for channels, payload in events:
        hub.publish(channels, payload)
    if pushes:
        from app.integrations.push import send_push_batch

        send_push_batch(pushes)


@event.listens_for(Session, "after_rollback")
def _drop_events(session: Session):
    session.info.pop("rt_events", None)
    session.info.pop("push_jobs", None)
