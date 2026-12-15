from sqlalchemy.orm import Session

from app.db.models import Notification
from app.services.events import queue_event, queue_push


def notify(db: Session, user_id, kind: str, title: str, body: str, **data):
    """Saves an in-app notification, pushes it live and (if FCM is set up) sends a push."""
    row = Notification(user_id=user_id, kind=kind, title=title, body=body, data={k: str(v) for k, v in data.items()})
    db.add(row)
    db.flush()
    queue_event(db, [user_id], "notification.new", staff=False, notification_id=str(row.id), kind=kind, title=title)
    queue_push(db, user_id, title, body, {"kind": kind, **{k: str(v) for k, v in data.items()}})
    return row
