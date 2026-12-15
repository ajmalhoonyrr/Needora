"""Deterministic matching (guide 5.4).

Filter: approved + active, approved skill for the category, online, covers the
job area within radius, not over max concurrent jobs.
Rank: distance, trust, response rate, rating confidence. New pros get a fair
neutral score so they are not hidden forever.
"""

import math

from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.enums import JobStatus, LeadStatus, ProStatus
from app.core.errors import ApiError, conflict
from app.db.models import Job, JobLead, ProfessionalProfile, ProfessionalSkill
from app.services.jobs import add_event, lead_expiry
from app.services.notify import notify
from app.services.platform import get_setting


def distance_km(lat1, lng1, lat2, lng2) -> float | None:
    if None in (lat1, lng1, lat2, lng2):
        return None
    r = 6371
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dp, dl = math.radians(lat2 - lat1), math.radians(lng2 - lng1)
    a = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return round(2 * r * math.asin(math.sqrt(a)), 1)


def _active_jobs(db: Session, pro_id) -> int:
    return db.scalar(
        select(func.count(Job.id)).where(
            Job.assigned_professional_id == pro_id, Job.status.in_([JobStatus.BOOKED, JobStatus.IN_PROGRESS])
        )
    ) or 0


def _pro_distance(pro: ProfessionalProfile, job: Job) -> float | None:
    points = [(a.latitude, a.longitude) for a in pro.areas if a.is_active]
    points.append((pro.live_latitude, pro.live_longitude))
    points.append((pro.base_latitude, pro.base_longitude))
    found = [d for d in (distance_km(lat, lng, job.latitude, job.longitude) for lat, lng in points) if d is not None]
    return min(found) if found else None


def _covers_area(pro: ProfessionalProfile, job: Job, dist: float | None, max_radius: float) -> bool:
    if dist is not None:
        radius = max([a.radius_km for a in pro.areas if a.is_active] or [max_radius])
        return dist <= min(radius, max_radius)
    # no coordinates: fall back to area / city names
    names = {a.area_name.lower() for a in pro.areas if a.is_active}
    job_area = (job.area or "").lower()
    job_city = (job.address_snapshot or {}).get("city", "") or ""
    return bool(job_area and job_area in names) or (bool(job_city) and (pro.city or "").lower() == job_city.lower())


def candidates(db: Session, job: Job, limit: int | None = None, include_offline: bool = False) -> list[dict]:
    max_radius = float(get_setting(db, "matching_radius_km"))
    weights = get_setting(db, "matching_weights")
    skilled_ids = select(ProfessionalSkill.professional_id).where(
        ProfessionalSkill.category_id == job.category_id, ProfessionalSkill.skill_status == "APPROVED"
    )
    query = select(ProfessionalProfile).where(
        ProfessionalProfile.verification_status == ProStatus.APPROVED,
        ProfessionalProfile.id.in_(skilled_ids),
    )
    if not include_offline:
        query = query.where(ProfessionalProfile.is_online.is_(True))

    results = []
    for pro in db.scalars(query).unique():
        if pro.user.account_status != "ACTIVE" or pro.user_id == job.customer_id:
            continue
        dist = _pro_distance(pro, job)
        if not _covers_area(pro, job, dist, max_radius):
            continue
        if _active_jobs(db, pro.id) >= pro.max_concurrent_jobs:
            continue

        dist_score = 1 - min(dist if dist is not None else max_radius / 2, max_radius) / max_radius
        trust_score = pro.trust_score / 100
        response = pro.leads_answered / pro.leads_received if pro.leads_received >= 3 else 0.6
        # rating confidence: few reviews pull the score towards a neutral 3.5
        rating = (pro.rating_avg * pro.rating_count + 3.5 * 5) / (pro.rating_count + 5) / 5
        score = (
            weights["distance"] * dist_score
            + weights["trust"] * trust_score
            + weights["response"] * response
            + weights["category"] * rating
        )
        results.append({"pro": pro, "distance_km": dist, "score": round(score, 2)})

    results.sort(key=lambda r: r["score"], reverse=True)
    return results[:limit] if limit else results


def send_lead(db: Session, job: Job, pro: ProfessionalProfile, direct: bool, score: float = 0, dist=None, actor_id=None) -> JobLead:
    if job.status not in (JobStatus.PENDING_MATCH, JobStatus.OFFERS_AVAILABLE):
        raise conflict("JOB_NOT_OPEN", "This request is no longer looking for a professional.")
    lead = db.scalar(select(JobLead).where(JobLead.job_id == job.id, JobLead.professional_id == pro.id))
    if lead and lead.status in (LeadStatus.DECLINED,):
        raise conflict("PRO_DECLINED", f"{pro.public_name} already declined this request.")
    if lead is None:
        lead = JobLead(job_id=job.id, professional_id=pro.id)
        db.add(lead)
        pro.leads_received += 1
    lead.status = LeadStatus.SENT
    lead.is_direct = lead.is_direct or direct
    lead.score = score
    lead.distance_km = dist
    lead.expires_at = lead_expiry(db)
    db.flush()
    add_event(db, job, actor_id, "lead_sent", professional_id=str(pro.id), direct=direct)
    title = "New job request" if not direct else "A customer requested you"
    notify(db, pro.user_id, "lead", title, f"{job.title} in {job.area or 'your area'}. Visit fee Rs {job.visit_fee}.",
           job_id=job.id, lead_id=lead.id)
    return lead


def broadcast_leads(db: Session, job: Job):
    limit = int(get_setting(db, "matching_max_offers"))
    for row in candidates(db, job, limit=limit):
        send_lead(db, job, row["pro"], direct=False, score=row["score"], dist=row["distance_km"])


def request_pro(db: Session, job: Job, pro_id, actor_id) -> JobLead:
    pro = db.get(ProfessionalProfile, pro_id)
    if pro is None:
        raise ApiError(404, "NOT_FOUND", "Professional not found")
    match = next((r for r in candidates(db, job, include_offline=True) if r["pro"].id == pro.id), None)
    if match is None:
        raise conflict("PRO_NOT_ELIGIBLE", "This professional is not available for this request.")
    return send_lead(db, job, pro, direct=True, score=match["score"], dist=match["distance_km"], actor_id=actor_id)
