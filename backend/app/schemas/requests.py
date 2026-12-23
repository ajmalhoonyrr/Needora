import uuid
from datetime import date, datetime
from typing import Annotated, Literal

from pydantic import BaseModel, Field, field_validator


class OtpRequest(BaseModel):
    phone: str


class OtpVerify(BaseModel):
    phone: str
    code: str = Field(min_length=4, max_length=6)
    role: Literal["customer", "professional"] = "customer"


class StaffLogin(BaseModel):
    phone: str
    code: str


class PasswordLogin(BaseModel):
    phone: str
    password: str = Field(min_length=1, max_length=128)
    role: Literal["customer", "professional"] = "customer"


class StaffPasswordLogin(BaseModel):
    phone: str
    password: str = Field(min_length=1, max_length=128)


class PasswordSet(BaseModel):
    password: str = Field(min_length=8, max_length=128)
    current_password: str | None = None


class ProfileUpdate(BaseModel):
    full_name: str | None = Field(default=None, max_length=120)
    email: str | None = Field(default=None, max_length=120)
    city: str | None = Field(default=None, max_length=60)
    language: Literal["en", "ur"] | None = None
    avatar_path: str | None = None
    consents: dict | None = None
    notification_prefs: dict | None = None

    @field_validator("email")
    @classmethod
    def check_email(cls, v):
        if v and ("@" not in v or "." not in v.split("@")[-1]):
            raise ValueError("Enter a valid email")
        return v or None


class DeviceIn(BaseModel):
    token: str = Field(max_length=400)
    platform: Literal["android", "ios", "web"] = "android"


class AddressIn(BaseModel):
    label: str = Field(default="Home", max_length=40)
    address_text: str = Field(min_length=3, max_length=300)
    area: str | None = Field(default=None, max_length=80)
    city: str | None = Field(default=None, max_length=60)
    latitude: float | None = Field(default=None, ge=-90, le=90)
    longitude: float | None = Field(default=None, ge=-180, le=180)
    landmark: str | None = Field(default=None, max_length=120)
    contact_name: str | None = None
    contact_phone: str | None = None
    is_default: bool = False


class AddressPatch(BaseModel):
    label: str | None = None
    address_text: str | None = None
    area: str | None = None
    city: str | None = None
    latitude: float | None = None
    longitude: float | None = None
    landmark: str | None = None
    is_default: bool | None = None


class UploadIn(BaseModel):
    purpose: Literal["job", "avatar", "document", "portfolio", "dispute", "chat", "completion"]
    content_type: str


class MediaRef(BaseModel):
    path: str
    media_type: Literal["photo", "video", "voice", "pdf"] = "photo"
    duration_seconds: int | None = None


class JobAddress(BaseModel):
    label: str = "Address"
    address_text: str
    area: str | None = None
    city: str | None = None
    latitude: float | None = None
    longitude: float | None = None
    landmark: str | None = None


class JobCreate(BaseModel):
    category_id: uuid.UUID
    subcategory_id: uuid.UUID | None = None
    title: str | None = Field(default=None, max_length=120)
    description: str = Field(default="", max_length=500)
    answers: dict = {}
    urgency: Literal["NORMAL", "URGENT", "EMERGENCY"] = "NORMAL"
    language: Literal["en", "ur"] = "en"
    address_id: uuid.UUID | None = None
    address: JobAddress | None = None
    preferred_from: datetime | None = None
    preferred_to: datetime | None = None
    media: list[MediaRef] = []
    customer_confirmed_category: bool = False
    ai_assessment_id: uuid.UUID | None = None


class RequestPro(BaseModel):
    professional_id: uuid.UUID


class RescheduleIn(BaseModel):
    preferred_from: datetime
    preferred_to: datetime | None = None


class ReasonIn(BaseModel):
    reason: str = Field(default="", max_length=300)


class QuoteItem(BaseModel):
    label: str = Field(max_length=80)
    kind: Literal["labour", "parts"] = "labour"
    amount: int = Field(ge=0, le=2_000_000)


class QuoteIn(BaseModel):
    items: list[QuoteItem] = Field(min_length=1)
    scope: str = Field(default="", max_length=600)
    exclusions: str = Field(default="", max_length=300)
    note: str | None = Field(default=None, max_length=300)
    estimated_minutes: int | None = Field(default=None, ge=5, le=60 * 24 * 7)
    include_visit_fee: bool = True


class ArriveIn(BaseModel):
    code: str | None = None


class CompletionIn(BaseModel):
    note: str = Field(default="", max_length=600)
    media: list[MediaRef] = []


class LocationIn(BaseModel):
    latitude: float = Field(ge=-90, le=90)
    longitude: float = Field(ge=-180, le=180)


class MessageIn(BaseModel):
    body: str = Field(default="", max_length=1000)
    media: MediaRef | None = None


class ReviewIn(BaseModel):
    rating: int = Field(ge=1, le=5)
    text: str = Field(default="", max_length=600)
    tags: list[str] = []


class ReplyIn(BaseModel):
    text: str = Field(max_length=600)


class DisputeIn(BaseModel):
    reason: str = Field(max_length=120)
    details: str = Field(default="", max_length=1000)
    media: list[MediaRef] = []


class NoteIn(BaseModel):
    body: str = Field(max_length=1000)
    media: list[MediaRef] = []


class TicketIn(BaseModel):
    topic: str = Field(max_length=80)
    subject: str = Field(max_length=160)
    body: str = Field(max_length=1500)
    job_id: uuid.UUID | None = None
    media: list[MediaRef] = []


class ProApplication(BaseModel):
    public_name: str = Field(min_length=2, max_length=120)
    bio: str = Field(default="", max_length=600)
    experience_years: int = Field(default=0, ge=0, le=60)
    city: str = Field(max_length=60)
    vehicle: str | None = None
    category_ids: list[uuid.UUID] = Field(min_length=1, max_length=4)
    areas: list["AreaIn"] = []
    submit: bool = False


class AreaIn(BaseModel):
    city: str
    area_name: str
    latitude: float | None = None
    longitude: float | None = None
    radius_km: float = Field(default=10, ge=1, le=50)


ShortText = Annotated[str, Field(max_length=60)]


class ProUpdate(BaseModel):
    public_name: str | None = None
    bio: str | None = None
    experience_years: int | None = None
    vehicle: str | None = None
    is_online: bool | None = None
    working_hours: dict | None = None
    max_concurrent_jobs: int | None = Field(default=None, ge=1, le=10)
    payout_method: dict | None = None
    sub_skills: list[ShortText] | None = Field(default=None, max_length=40)
    equipment: list[ShortText] | None = Field(default=None, max_length=40)
    cnic_number: str | None = Field(default=None, pattern=r"^\d{5}-\d{7}-\d$")
    date_of_birth: date | None = None
    asked_visit_fee: int | None = Field(default=None, ge=0, le=100000)
    hourly_rate: int | None = Field(default=None, ge=0, le=100000)
    code: str | None = Field(default=None, max_length=8)  # needed to change where the money goes
    base_latitude: float | None = None
    base_longitude: float | None = None


class DocumentIn(BaseModel):
    document_type: Literal["CNIC_FRONT", "CNIC_BACK", "SELFIE", "CERTIFICATE", "POLICE_CERTIFICATE", "OTHER"]
    path: str
    expires_at: datetime | None = None


class PortfolioIn(BaseModel):
    path: str
    caption: str | None = Field(default=None, max_length=120)


class SkillsIn(BaseModel):
    category_ids: list[uuid.UUID] = Field(min_length=1, max_length=4)


class AreasIn(BaseModel):
    areas: list[AreaIn] = Field(min_length=1, max_length=10)


class PayoutIn(BaseModel):
    amount: int = Field(gt=0)


# ---------- website ----------

class ProLeadIn(BaseModel):
    name: str = Field(min_length=2, max_length=120)
    phone: str = Field(min_length=7, max_length=30)
    city: str | None = Field(default=None, max_length=60)
    category: str | None = Field(default=None, max_length=80)
    trade: str | None = Field(default=None, max_length=80)  # website form calls it trade
    experience: str | None = Field(default=None, max_length=40)
    message: str = Field(default="", max_length=1000)


class BusinessLeadIn(BaseModel):
    name: str = Field(min_length=2, max_length=120)
    company: str | None = Field(default=None, max_length=120)
    email: str | None = Field(default=None, max_length=120)
    phone: str | None = Field(default=None, max_length=30)
    city: str | None = None
    message: str = Field(default="", max_length=1500)


class ContactIn(BaseModel):
    name: str = Field(min_length=2, max_length=120)
    email: str | None = Field(default=None, max_length=120)
    phone: str | None = Field(default=None, max_length=30)
    topic: str | None = Field(default=None, max_length=80)
    message: str = Field(min_length=2, max_length=1500)


# ---------- admin ----------

class DecisionIn(BaseModel):
    decision: Literal["APPROVE", "REJECT", "NEEDS_INFO", "SUSPEND", "REINSTATE"]
    reason: str = Field(default="", max_length=300)
    approved_category_ids: list[uuid.UUID] | None = None


class AccountStatusIn(BaseModel):
    status: Literal["ACTIVE", "SUSPENDED", "CLOSED"]
    reason: str = Field(min_length=3, max_length=300)


class CategoryIn(BaseModel):
    name: str | None = None
    name_ur: str | None = None
    description: str | None = None
    icon_key: str | None = None
    synonyms: list[str] | None = None
    risk_tags: list[str] | None = None
    safety_note: str | None = None
    visit_fee: int | None = Field(default=None, ge=0, le=100000)
    is_active: bool | None = None
    sort_order: int | None = None
    reason: str = Field(default="", max_length=300)


class SubcategoryIn(BaseModel):
    name: str
    is_active: bool = True


class ZoneIn(BaseModel):
    city: str
    name: str
    latitude: float | None = None
    longitude: float | None = None
    is_active: bool = True


class SettingIn(BaseModel):
    value: dict | list | int | float | str | bool | None
    reason: str = Field(min_length=3, max_length=300)


class DisputeDecisionIn(BaseModel):
    outcome: Literal["RESOLVED_CUSTOMER", "RESOLVED_PRO", "PARTIAL_REFUND", "CLOSED"]
    resolution: str = Field(min_length=3, max_length=1000)
    refund_amount: int = Field(default=0, ge=0)
    job_status_after: Literal["COMPLETED", "CLOSED", "CANCELLED"] = "CLOSED"


class DisputeStatusIn(BaseModel):
    status: Literal["EVIDENCE_REQUESTED", "UNDER_REVIEW"]
    note: str = Field(default="", max_length=600)
    assign_to_me: bool = True


class DispatchIn(BaseModel):
    professional_id: uuid.UUID
    reason: str = Field(default="Sent by operations", max_length=300)


class JobAdminActionIn(BaseModel):
    action: Literal["cancel", "close", "expire", "note"]
    reason: str = Field(min_length=3, max_length=300)


class ReviewModerationIn(BaseModel):
    state: Literal["PUBLISHED", "REMOVED"]
    reason: str = Field(min_length=3, max_length=300)


class RefundDecisionIn(BaseModel):
    status: Literal["APPROVED", "REJECTED", "PAID"]
    reason: str = Field(min_length=3, max_length=300)


class PayoutDecisionIn(BaseModel):
    status: Literal["PAID", "REJECTED"]
    note: str = Field(default="", max_length=300)


class FaqIn(BaseModel):
    audience: Literal["all", "customer", "professional"] = "all"
    topic: str = "General"
    question: str = Field(min_length=3, max_length=300)
    answer: str = Field(min_length=3)
    sort_order: int = 0
    is_published: bool = True


class PageIn(BaseModel):
    title: str
    body: str
    reason: str = Field(default="Content update", max_length=300)


class TemplateIn(BaseModel):
    title: str
    title_ur: str | None = None
    body: str
    is_active: bool = True


class BroadcastIn(BaseModel):
    audience: Literal["all", "customers", "professionals"]
    title: str = Field(max_length=120)
    body: str = Field(max_length=500)


class StaffIn(BaseModel):
    phone: str
    full_name: str
    role: Literal["support", "admin", "super_admin"]


class TicketReplyIn(BaseModel):
    body: str = Field(max_length=1500)
    status: Literal["OPEN", "ANSWERED", "CLOSED"] = "ANSWERED"


class LeadStatusIn(BaseModel):
    status: Literal["NEW", "CONTACTED", "CONVERTED", "CLOSED"]


ProApplication.model_rebuild()


class NewCategoryIn(BaseModel):
    name: str = Field(min_length=2, max_length=80)
    name_ur: str | None = None
    icon_key: str = ""
    visit_fee: int = Field(default=500, ge=0, le=100000)
    note: str = ""


class PricingIn(BaseModel):
    min_price: int | None = Field(default=None, ge=0, le=1000000)
    max_price: int | None = Field(default=None, ge=0, le=1000000)
    unit: str | None = Field(default=None, max_length=30)


class QuestionIn(BaseModel):
    question: str = Field(min_length=3, max_length=200)
    type: str = "Choice"
    required: bool = False


class SafetyRulesIn(BaseModel):
    rules: list[dict]
    reason: str = ""


class ChecklistIn(BaseModel):
    items: list[str]
    reason: str = ""


class ReasonOnlyIn(BaseModel):
    reason: str = ""
    note: str = ""


class InviteIn(BaseModel):
    phone: str
    name: str | None = None


# ---------- AI ----------

class AiIntakeIn(BaseModel):
    description: str = Field(default="", max_length=1000)
    category_slug: str | None = Field(default=None, max_length=40)  # set when the customer already chose a service


class AiFeedbackIn(BaseModel):
    assessment_id: uuid.UUID
    category_id: uuid.UUID


class AiReviewIn(BaseModel):
    decision: Literal["APPROVED", "CORRECTED", "UNSUPPORTED", "QUEUE"]
    category_id: uuid.UUID | None = None
    note: str = Field(default="", max_length=300)


class AiTestIn(BaseModel):
    text: str = Field(min_length=3, max_length=1000)


class KnowledgeIn(BaseModel):
    title: str = Field(min_length=4, max_length=120)
    body: str = Field(min_length=20, max_length=5000)
    category_id: uuid.UUID | None = None
    language: Literal["en", "ur", "roman"] = "en"
    tags: str = Field(default="", max_length=200)
    source: str = Field(default="", max_length=200)
    status: Literal["DRAFT", "PUBLISHED", "RETIRED"] = "DRAFT"


# ---------- online payment, account ----------

class CheckoutIn(BaseModel):
    payment_id: uuid.UUID
    channel: Literal["CARD", "JAZZCASH", "EASYPAISA"] = "CARD"


class PhoneChangeIn(BaseModel):
    phone: str = Field(max_length=20)


class PhoneVerifyIn(PhoneChangeIn):
    code: str = Field(max_length=8)


class WaitlistIn(BaseModel):
    category_slug: str = Field(max_length=40)
