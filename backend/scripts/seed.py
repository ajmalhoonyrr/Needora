"""Fills the database with the master data Needora needs to run.

    python -m scripts.seed            # catalogue, zones, FAQs, policies, templates, first admin
    python -m scripts.seed --demo     # also demo professionals and a demo customer (for testing only)

Safe to run again: existing rows are left as they are.
"""

import sys
from datetime import datetime, timezone

from sqlalchemy import select

from app.core.enums import ProStatus, Role
from app.db.models import (
    Address,
    ContentPage,
    Faq,
    NotificationTemplate,
    ProfessionalProfile,
    ProfessionalServiceArea,
    ProfessionalSkill,
    Profile,
    ServiceCategory,
    ServiceSubcategory,
    ServiceZone,
)
from app.db.session import SessionLocal
from app.core.security import hash_password
from app.services.accounts import add_role, create_profile

# The 16 categories shown in the app (Figma C-08 catalogue).
CATEGORIES = [
    ("electrical", "Electrical", "بجلی کا کام", "bolt", 500, ["electric", "shock", "fire"],
     "Wiring faults, switches, sockets, fans and lights.",
     ["Wiring fault", "Switch and socket", "Fan installation", "Light fitting", "Breaker tripping"]),
    ("plumbing", "Plumbing", "پلمبنگ", "water_drop", 500, ["water"],
     "Leaking taps, blocked drains, pipes and bathroom fittings.",
     ["Tap and leak repair", "Drain unblock", "Pipe fitting", "Bathroom fitting", "Water tank"]),
    ("ac", "AC and cooling", "اے سی", "ac_unit", 800, ["electric", "refrigerant"],
     "AC servicing, gas refill, installation and cooling faults.",
     ["AC servicing", "Not cooling", "Gas refill", "Installation", "Water leakage"]),
    ("cleaning", "Cleaning", "صفائی", "auto_awesome", 0, ["chemicals"],
     "Home, kitchen and bathroom deep cleaning.",
     ["Deep cleaning", "Kitchen cleaning", "Bathroom cleaning", "Move in / move out"]),
    ("appliances", "Appliances", "گھریلو آلات", "build", 500, ["electric"],
     "Washing machine, fridge, oven and small appliance repair.",
     ["Washing machine", "Refrigerator", "Microwave", "Water dispenser"]),
    ("painting", "Painting", "رنگ و روغن", "format_paint", 0, ["chemicals"],
     "Interior and exterior paint, polish and wall finishing.",
     ["Room painting", "Exterior painting", "Wood polish", "Wall putty"]),
    ("sofa", "Carpet and sofa", "قالین اور صوفہ", "weekend", 0, ["chemicals"],
     "Sofa, carpet and mattress shampoo cleaning.",
     ["Sofa cleaning", "Carpet cleaning", "Mattress cleaning"]),
    ("solar_wash", "Solar panel washing", "سولر پینل دھلائی", "wb_sunny", 0, ["height", "electric"],
     "Safe washing of rooftop solar panels.",
     ["Panel washing", "Monthly washing plan"]),
    ("carpentry", "Carpentry", "بڑھئی کا کام", "handyman", 500, ["tools"],
     "Doors, cabinets, shelves, beds and furniture repair.",
     ["Door repair", "Cabinet and shelf", "Furniture repair", "Lock fitting"]),
    ("solar", "Solar, UPS and inverter", "سولر، یو پی ایس", "solar_power", 800, ["electric", "battery"],
     "Solar, UPS, inverter and battery installation and faults.",
     ["UPS repair", "Inverter installation", "Battery replacement", "Solar system fault"]),
    ("cctv", "CCTV and networking", "سی سی ٹی وی", "videocam", 500, ["privacy"],
     "Camera installation, DVR setup and home WiFi networking.",
     ["Camera installation", "DVR / NVR setup", "WiFi and networking"]),
    ("pumps", "Water pumps", "واٹر پمپ", "water", 500, ["electric", "water"],
     "Motor and pump repair, installation and pressure issues.",
     ["Motor repair", "Pump installation", "Pressure pump"]),
    ("geyser", "Geyser and heater", "گیزر اور ہیٹر", "local_fire_department", 500, ["gas", "fire"],
     "Gas and electric geyser and heater installation and repair.",
     ["Geyser repair", "Geyser installation", "Gas heater"]),
    ("generator", "Generator", "جنریٹر", "electrical_services", 800, ["fuel", "electric"],
     "Generator servicing, repair and changeover setup.",
     ["Generator service", "Not starting", "Changeover fitting"]),
    ("seepage", "Seepage and waterproofing", "سیلن اور واٹر پروفنگ", "roofing", 800, ["height"],
     "Roof leaks, damp walls and waterproofing.",
     ["Roof waterproofing", "Damp walls", "Bathroom seepage"]),
    ("pest", "Pest control", "کیڑے مار سپرے", "bug_report", 500, ["chemicals", "pesticide"],
     "Termite, cockroach, mosquito and rodent control.",
     ["Cockroach control", "Termite treatment", "Mosquito spray", "Rodent control"]),
]

SAFETY = {
    "gas": "If you smell gas, leave the room, do not use switches and call 1122.",
    "electric": "If there is sparking or a burning smell, switch off the main breaker if it is safe and keep away.",
    "fire": "If there is smoke or fire, leave the house and call 16 / 1122.",
}

# Sahiwal areas (pilot city). Coordinates are approximate area centres.
ZONES = [
    ("Sahiwal", "Model Town", 30.6611, 73.1086),
    ("Sahiwal", "Farid Town", 30.6745, 73.1195),
    ("Sahiwal", "Civil Lines", 30.6676, 73.1003),
    ("Sahiwal", "Jahaz Ground", 30.6560, 73.1080),
    ("Sahiwal", "Fareed Town Extension", 30.6790, 73.1240),
    ("Sahiwal", "Ghalla Mandi", 30.6640, 73.1150),
    ("Sahiwal", "Canal Colony", 30.6705, 73.0950),
    ("Sahiwal", "Shadab Town", 30.6530, 73.1180),
]

FAQS = [
    ("customer", "Requests", "How do I book a professional?",
     "Open the app, tap Start a report, describe the problem or choose a service, confirm the address and pick a professional. You see the visit fee before you send the request."),
    ("customer", "Pricing", "When do I pay?",
     "You pay in cash after the work is complete and you have confirmed it in the app. The final price is the quote you approved."),
    ("customer", "Pricing", "Can the price change after the visit?",
     "Only with your approval. The professional sends a quote after inspecting the problem and work starts only after you approve it."),
    ("customer", "Safety", "Are professionals verified?",
     "Yes. Every professional submits CNIC and a selfie and our team checks them before they can accept jobs."),
    ("customer", "Problems", "What if I am not happy with the work?",
     "Do not confirm completion. You can ask the professional to finish it or open a dispute from the job screen within 72 hours."),
    ("professional", "Joining", "How do I join as a professional?",
     "Download the app, choose I am a professional, add your skills and service area and upload your CNIC and selfie. Our team reviews it within 2 working days."),
    ("professional", "Earnings", "How much does Needora charge?",
     "Needora keeps a 10 percent platform fee on completed jobs. You see the fee on every transaction."),
    ("all", "General", "Which cities does Needora cover?",
     "Needora is starting with Sahiwal. More cities will be added after the pilot."),
]

PAGES = {
    "terms": ("Terms of Service", "These terms explain how customers and professionals use Needora. Needora connects you with independent, verified professionals. Prices are agreed in the app before work starts. Review by a legal advisor is pending before public launch."),
    "privacy": ("Privacy Policy", "We collect your name, phone number, addresses and job details to match you with professionals. Identity documents of professionals are kept private and only seen by our verification team. You can ask for a copy of your data or ask us to close your account from the app."),
    "cancellation": ("Cancellation Policy", "You can cancel a request free of charge before the professional arrives. After work has started, talk to the professional or open a dispute."),
    "disputes": ("Dispute Policy", "Disputes can be opened from the job screen within 72 hours of completion. Our support team reviews evidence from both sides and decides within 3 working days."),
    "safety": ("Safety Guidelines", "Meet professionals only through the app. For gas smell, fire, smoke or electric shock, leave the area and call 1122. Needora is not an emergency service."),
}

TEMPLATES = {
    "lead_new": ("New job request", "{job} in {area}. Visit fee Rs {fee}."),
    "job_accepted": ("{pro} accepted", "{pro} confirmed your visit for {job}."),
    "quote_sent": ("Quote received", "{pro} sent a quote of Rs {total}."),
    "completion_requested": ("Work done", "{pro} marked the job complete. Please confirm."),
    "payment_confirmed": ("Payment confirmed", "Rs {amount} cash received. Thank you."),
}

DEMO_PROS = [
    ("+923011111111", "Bilal Ahmed", ["plumbing", "geyser", "pumps"], "Model Town", 30.6611, 73.1086, 8, "Honda CD70", 4.9, 126, 212),
    ("+923022222222", "Sana Raza", ["cleaning", "sofa"], "Farid Town", 30.6745, 73.1195, 5, "Suzuki Mehran", 4.8, 64, 87),
    ("+923033333333", "Usman Tariq", ["electrical", "solar", "generator"], "Civil Lines", 30.6676, 73.1003, 6, "Honda 125", 4.7, 98, 145),
    ("+923044444444", "Hamza Ali", ["ac", "appliances"], "Jahaz Ground", 30.6560, 73.1080, 4, "Honda CD70", 4.6, 51, 73),
    ("+923055555555", "Ali Raza", ["plumbing", "electrical"], "Model Town", 30.6620, 73.1100, 4, "Honda CD70", 4.8, 40, 60),
    # extra demo accounts (2026-12-15), easy names for the viva
    ("+923066666666", "Imran Khan", ["electrical", "cctv"], "Farid Town", 30.6740, 73.1190, 7, "Honda 125", 4.7, 35, 52),
    ("+923077777777", "Kashif Ali", ["ac", "geyser"], "Civil Lines", 30.6680, 73.1010, 5, "Honda CD70", 4.6, 28, 41),
    ("+923088888888", "Nadeem Akhtar", ["painting", "carpentry", "seepage"], "Model Town", 30.6605, 73.1092, 9, "Suzuki Bolan", 4.8, 44, 66),
    ("+923099999999", "Faisal Iqbal", ["cleaning", "pest", "solar_wash"], "Jahaz Ground", 30.6565, 73.1075, 3, "Honda CD70", 4.5, 19, 27),
]

DEMO_PASSWORD = "1122Qwert"

DEMO_CUSTOMERS = [
    ("+923001234567", "Ajmal Khan", "House 12, Street 4, Model Town", "Model Town", 30.6615, 73.1090),
    ("+923121111111", "Sara Ahmed", "House 7, Block B, Farid Town", "Farid Town", 30.6748, 73.1201),
    ("+923132222222", "Zain Ali", "House 21, Street 2, Civil Lines", "Civil Lines", 30.6671, 73.1008),
    ("+923143333333", "Hina Akram", "House 3, Gulshan Colony, Jahaz Ground", "Jahaz Ground", 30.6558, 73.1085),
    ("+923154444444", "Omer Farooq", "House 45, Street 9, Model Town", "Model Town", 30.6630, 73.1105),
]


def seed(demo: bool = False, admin_phone: str = "+923000000001"):
    db = SessionLocal()
    try:
        cats = {c.slug: c for c in db.scalars(select(ServiceCategory))}
        for order, (slug, name, name_ur, icon, fee, risks, desc, subs) in enumerate(CATEGORIES, start=1):
            if slug in cats:
                continue
            note = " ".join(SAFETY[r] for r in risks if r in SAFETY) or None
            c = ServiceCategory(slug=slug, name=name, name_ur=name_ur, icon_key=icon, visit_fee=fee, risk_tags=risks,
                                description=desc, safety_note=note, sort_order=order, synonyms=[])
            db.add(c)
            db.flush()
            for i, sub in enumerate(subs, start=1):
                db.add(ServiceSubcategory(category_id=c.id, slug="-".join(sub.lower().replace("/", " ").split()), name=sub, sort_order=i))
            cats[slug] = c

        if not db.scalar(select(ServiceZone)):
            for city, name, lat, lng in ZONES:
                db.add(ServiceZone(city=city, name=name, latitude=lat, longitude=lng))
        if not db.scalar(select(Faq)):
            for i, (aud, topic, q, a) in enumerate(FAQS):
                db.add(Faq(audience=aud, topic=topic, question=q, answer=a, sort_order=i))
        for slug, (title, body) in PAGES.items():
            if db.get(ContentPage, slug) is None:
                db.add(ContentPage(slug=slug, title=title, body=body))
        for key, (title, body) in TEMPLATES.items():
            if db.get(NotificationTemplate, key) is None:
                db.add(NotificationTemplate(key=key, title=title, body=body))

        admin = db.scalar(select(Profile).where(Profile.phone == admin_phone))
        if admin is None:
            admin = create_profile(db, admin_phone)
            admin.full_name = "Needora Admin"
        add_role(db, admin, Role.SUPER_ADMIN)
        add_role(db, admin, Role.ADMIN)

        if demo:
            _demo(db, cats)
            # every demo account gets the same easy password for the viva
            demo_phones = [admin_phone] + [p[0] for p in DEMO_PROS] + [c[0] for c in DEMO_CUSTOMERS]
            for user in db.scalars(select(Profile).where(Profile.phone.in_(demo_phones))):
                if not user.password_hash:
                    user.password_hash = hash_password(DEMO_PASSWORD)
        db.commit()
        print(f"Seed done. Categories: {len(cats)}. Admin phone: {admin_phone}")
    finally:
        db.close()


def _demo(db, cats):
    for phone, name, skills, area, lat, lng, years, vehicle, rating, count, done in DEMO_PROS:
        if db.scalar(select(Profile).where(Profile.phone == phone)):
            continue
        user = create_profile(db, phone)
        user.full_name = name
        user.city = "Sahiwal"
        add_role(db, user, Role.PROFESSIONAL)
        pro = ProfessionalProfile(user_id=user.id, public_name=name, city="Sahiwal", experience_years=years, vehicle=vehicle,
                                  verification_status=ProStatus.APPROVED, approved_at=datetime.now(timezone.utc),
                                  is_online=True, base_latitude=lat, base_longitude=lng, rating_avg=rating,
                                  rating_count=count, jobs_completed=done, trust_score=85,
                                  bio=f"{years} years of experience in Sahiwal.")
        db.add(pro)
        db.flush()
        for s in skills:
            db.add(ProfessionalSkill(professional_id=pro.id, category_id=cats[s].id, skill_status="APPROVED"))
        db.add(ProfessionalServiceArea(professional_id=pro.id, city="Sahiwal", area_name=area, latitude=lat, longitude=lng, radius_km=10))

    for phone, name, line, area, lat, lng in DEMO_CUSTOMERS:
        if db.scalar(select(Profile).where(Profile.phone == phone)):
            continue
        user = create_profile(db, phone)
        user.full_name = name
        user.city = "Sahiwal"
        add_role(db, user, Role.CUSTOMER)
        db.add(Address(user_id=user.id, label="Home", address_text=line, area=area,
                       city="Sahiwal", latitude=lat, longitude=lng, is_default=True))

if __name__ == "__main__":
    seed(demo="--demo" in sys.argv)
