from datetime import datetime, timezone

from fastapi import APIRouter, Depends, Query
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.deps import current_user
from app.core.errors import forbidden, not_found
from app.db.models import Address, DeviceToken, Job, Notification, Payment, ProfessionalProfile, Profile, Review
from app.db.session import get_db
from app.schemas.requests import AddressIn, AddressPatch, DeviceIn, ProfileUpdate
from app.schemas.views import iso, job_card, payment_view, pro_card, user_view
from app.services.events import queue_event

router = APIRouter(tags=["me"])


@router.get("/me")
def get_me(user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    data = user_view(user)
    data["stats"] = {
        "jobs": db.scalar(select(func.count(Job.id)).where(Job.customer_id == user.id)) or 0,
        "reviews": db.scalar(select(func.count(Review.id)).where(Review.customer_id == user.id)) or 0,
        "unread_notifications": db.scalar(
            select(func.count(Notification.id)).where(Notification.user_id == user.id, Notification.read_at.is_(None))
        ) or 0,
    }
    return data


@router.patch("/me")
def update_me(body: ProfileUpdate, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    changes = body.model_dump(exclude_unset=True)
    if "avatar_path" in changes and changes["avatar_path"] and not changes["avatar_path"].startswith(f"{user.id}/"):
        raise forbidden("This photo does not belong to you.")
    for key in ("consents", "notification_prefs"):
        if key in changes and changes[key] is not None:
            changes[key] = {**(getattr(user, key) or {}), **changes[key]}
    for key, value in changes.items():
        setattr(user, key, value)
    db.commit()
    return user_view(user)


@router.delete("/me")
def request_deletion(user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    # account closure needs a review because job and payment history must be kept
    user.deletion_requested_at = datetime.now(timezone.utc)
    queue_event(db, [], "account.deletion_requested", user_id=str(user.id))
    db.commit()
    return {"ok": True, "message": "Your request was received. We will close the account within 7 days."}


@router.get("/me/export")
def export_my_data(user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    jobs = db.scalars(select(Job).where(Job.customer_id == user.id).order_by(Job.created_at.desc())).all()
    payments = db.scalars(select(Payment).where(Payment.customer_id == user.id)).all()
    addresses = db.scalars(select(Address).where(Address.user_id == user.id, Address.deleted_at.is_(None))).all()
    return {
        "profile": user_view(user),
        "addresses": [_address(a) for a in addresses],
        "jobs": [{**job_card(j), "description": j.description} for j in jobs],
        "payments": [payment_view(p) for p in payments],
        "exported_at": iso(datetime.now(timezone.utc)),
    }


@router.post("/me/devices")
def add_device(body: DeviceIn, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    row = db.scalar(select(DeviceToken).where(DeviceToken.token == body.token))
    if row is None:
        row = DeviceToken(token=body.token, user_id=user.id, platform=body.platform)
        db.add(row)
    else:
        row.user_id = user.id  # same phone, new account signed in
    db.commit()
    return {"ok": True}


# ---------- notifications ----------

@router.get("/notifications")
def list_notifications(limit: int = Query(30, le=100), before: str | None = None,
                       user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    q = select(Notification).where(Notification.user_id == user.id)
    if before:
        q = q.where(Notification.created_at < datetime.fromisoformat(before))
    rows = db.scalars(q.order_by(Notification.created_at.desc()).limit(limit)).all()
    return {
        "items": [
            {"id": str(n.id), "kind": n.kind, "title": n.title, "body": n.body, "data": n.data,
             "read": n.read_at is not None, "created_at": iso(n.created_at)}
            for n in rows
        ],
        "next_cursor": iso(rows[-1].created_at) if len(rows) == limit else None,
    }


@router.post("/notifications/{notification_id}/read")
def read_notification(notification_id: str, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    if notification_id == "all":
        for n in db.scalars(select(Notification).where(Notification.user_id == user.id, Notification.read_at.is_(None))):
            n.read_at = datetime.now(timezone.utc)
    else:
        n = db.get(Notification, _uuid(notification_id))
        if n is None or n.user_id != user.id:
            raise not_found("Notification")
        n.read_at = n.read_at or datetime.now(timezone.utc)
    db.commit()
    return {"ok": True}


# ---------- addresses ----------

def _address(a: Address) -> dict:
    return {
        "id": str(a.id), "label": a.label, "address_text": a.address_text, "area": a.area, "city": a.city,
        "latitude": a.latitude, "longitude": a.longitude, "landmark": a.landmark,
        "contact_name": a.contact_name, "contact_phone": a.contact_phone, "is_default": a.is_default,
    }


def _own_address(db: Session, address_id, user: Profile) -> Address:
    a = db.get(Address, _uuid(address_id))
    if a is None or a.user_id != user.id or a.deleted_at:
        raise not_found("Address")
    return a


def _make_default(db: Session, user: Profile, keep: Address):
    for other in db.scalars(select(Address).where(Address.user_id == user.id, Address.id != keep.id)):
        other.is_default = False


@router.get("/addresses")
def list_addresses(user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    rows = db.scalars(select(Address).where(Address.user_id == user.id, Address.deleted_at.is_(None))
                      .order_by(Address.is_default.desc(), Address.created_at)).all()
    return {"items": [_address(a) for a in rows]}


@router.post("/addresses", status_code=201)
def add_address(body: AddressIn, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    has_any = db.scalar(select(func.count(Address.id)).where(Address.user_id == user.id, Address.deleted_at.is_(None)))
    a = Address(user_id=user.id, **body.model_dump())
    if not has_any:
        a.is_default = True
    db.add(a)
    db.flush()
    if a.is_default:
        _make_default(db, user, a)
    db.commit()
    return _address(a)


@router.patch("/addresses/{address_id}")
def edit_address(address_id: str, body: AddressPatch, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    a = _own_address(db, address_id, user)
    for key, value in body.model_dump(exclude_unset=True).items():
        setattr(a, key, value)
    if a.is_default:
        _make_default(db, user, a)
    db.commit()
    return _address(a)


@router.delete("/addresses/{address_id}")
def delete_address(address_id: str, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    a = _own_address(db, address_id, user)
    # soft delete: old jobs keep their own snapshot of the address anyway
    a.deleted_at = datetime.now(timezone.utc)
    if a.is_default:
        a.is_default = False
        nxt = db.scalar(select(Address).where(Address.user_id == user.id, Address.deleted_at.is_(None), Address.id != a.id))
        if nxt:
            nxt.is_default = True
    db.commit()
    return {"ok": True}


def _uuid(value: str):
    import uuid

    try:
        return uuid.UUID(value)
    except ValueError:
        raise not_found()


# ---------- saved professionals (C-28) ----------

def _pro_or_404(db: Session, pro_id: str) -> ProfessionalProfile:
    import uuid

    try:
        pro = db.get(ProfessionalProfile, uuid.UUID(pro_id))
    except ValueError:
        pro = None
    if pro is None:
        raise not_found("Professional")
    return pro


@router.get("/me/saved-pros")
def saved_pros(user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    items = []
    for pro_id in user.saved_pro_ids or []:
        try:
            items.append(pro_card(_pro_or_404(db, pro_id)))
        except Exception:
            continue  # pro was removed, just skip him
    return {"items": items}


@router.post("/me/saved-pros/{pro_id}")
def save_pro(pro_id: str, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    pro = _pro_or_404(db, pro_id)
    ids = list(user.saved_pro_ids or [])
    if str(pro.id) not in ids:
        ids.append(str(pro.id))
    user.saved_pro_ids = ids  # new list so SQLAlchemy sees the change
    db.commit()
    return {"ok": True, "saved": ids}


@router.delete("/me/saved-pros/{pro_id}")
def unsave_pro(pro_id: str, user: Profile = Depends(current_user), db: Session = Depends(get_db)):
    user.saved_pro_ids = [i for i in (user.saved_pro_ids or []) if i != pro_id]
    db.commit()
    return {"ok": True, "saved": user.saved_pro_ids}
