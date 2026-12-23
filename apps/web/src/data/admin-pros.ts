import type { Tone } from "./admin";
import { label, timeAgo } from "@/lib/admin-api";

// Professionals, verification and the audit trail, as the admin API sends them
// (GET /admin/professionals, /admin/professionals/{id}, /admin/verification, /admin/audit).

export type ProStatus = "Active" | "Pending" | "Restricted";

export const proStatusTone: Record<ProStatus, Tone> = { Active: "green", Pending: "amber", Restricted: "red" };

export type ProSkill = { category_id: string; category: string | null; status: string };

export type AdminPro = {
  id: string;
  user_id: string;
  name: string;
  phone: string;
  city: string | null;
  rating: number;
  rating_count: number;
  jobs_completed: number;
  jobs_cancelled: number;
  leads_received: number;
  leads_answered: number;
  trust_score: number;
  verification_status: string;
  account_status: string;
  review_reason: string | null;
  submitted_at: string | null;
  approved_at: string | null;
  skills: ProSkill[];
  sub_skills: string[];
  equipment: string[];
  asked_visit_fee: number | null;
  hourly_rate: number | null;
  areas: { id: string; city: string; area_name: string }[];
};

export type ProDocument = {
  id: string;
  document_type: string;
  review_status: string;
  review_note: string | null;
  url: string | null;
  created_at: string | null;
};

export type ProJob = {
  id: string;
  code: string;
  title: string;
  category: { id: string; name: string };
  status: string;
  created_at: string | null;
  updated_at: string | null;
};

export type AdminProDetail = AdminPro & {
  cnic_number: string | null;
  date_of_birth: string | null;
  documents: ProDocument[];
  earnings_total: number;
  disputes: number;
  review_history: { action: string; reason: string | null; meta: Record<string, unknown> | null; created_at: string | null }[];
  jobs: ProJob[];
};

export type QueueItem = AdminPro & { waiting_hours: number; over_sla: boolean; reviewer_id: string | null };

export type AuditItem = { id: string; admin: string | null; action: string; reason: string | null; created_at: string | null };

// one status for the tables: live, waiting on review, or blocked
export function proStatus(p: { verification_status: string; account_status?: string }): ProStatus {
  if (p.account_status && p.account_status !== "ACTIVE") return "Restricted";
  if (p.verification_status === "APPROVED") return "Active";
  if (["SUSPENDED", "REJECTED", "EXPIRED"].includes(p.verification_status)) return "Restricted";
  return "Pending";
}

export function skillStatus(status: string): ProStatus {
  if (status === "APPROVED") return "Active";
  if (status === "REJECTED") return "Restricted";
  return "Pending";
}

export function trustNote(p: { trust_score: number; jobs_completed: number }) {
  if (p.jobs_completed === 0) return "No jobs yet";
  if (p.trust_score >= 85) return "Excellent";
  if (p.trust_score >= 70) return "Good";
  return "Needs attention";
}

const docNames: Record<string, string> = {
  CNIC_FRONT: "CNIC front",
  CNIC_BACK: "CNIC back",
  SELFIE: "Selfie",
  CERTIFICATE: "Trade certificate",
  POLICE_CERTIFICATE: "Police clearance",
  OTHER: "Other document",
};

export function docName(type: string) {
  return docNames[type] ?? label(type);
}

export const docStatus: Record<string, { text: string; tone: Tone }> = {
  APPROVED: { text: "Verified", tone: "green" },
  REJECTED: { text: "Rejected", tone: "red" },
  PENDING: { text: "Pending", tone: "amber" },
};

// audit rows -> items for the "Recent activity" card
export function auditActivity(items: { action: string; reason: string | null; admin?: string | null; created_at: string | null }[]) {
  if (items.length === 0) return [{ title: "No activity yet", text: "Changes made by staff show up here" }];
  const seen: Record<string, number> = {};
  return items.map((a) => {
    const name = label(a.action.replace(/^verification_/, ""));
    // ActivityList uses the title as key, so repeated actions get a number
    seen[name] = (seen[name] ?? 0) + 1;
    return {
      title: seen[name] > 1 ? `${name} (${seen[name]})` : name,
      text: a.reason ?? (a.admin ? `By ${a.admin}` : "By staff"),
      meta: timeAgo(a.created_at),
    };
  });
}

// the same links close every People screen in Figma
export const proRelated = [
  { title: "Verification file", text: "Open submitted documents", meta: "View", href: "/admin/verification" },
  { title: "Completed jobs", text: "Open job history", meta: "View", href: "/admin/jobs" },
  { title: "Ratings", text: "Open customer reviews", meta: "View", href: "/admin/ratings" },
  { title: "Audit trail", text: "See every change", meta: "Open", href: "/admin/staff" },
];

export const suspendReasons = ["Safety complaint", "Fraud or payment abuse", "Repeated no-shows", "Misconduct", "Document problem"];

// ---- verification (A-05, A-22, A-23) ----

export type CaseStatus = "Pending" | "In review" | "Needs info";

export const caseStatusTone: Record<CaseStatus, Tone> = { Pending: "amber", "In review": "blue", "Needs info": "red" };

export function caseStatus(status: string): CaseStatus {
  if (status === "UNDER_REVIEW") return "In review";
  if (status === "NEEDS_INFO") return "Needs info";
  return "Pending";
}

export function skillNames(p: { skills: ProSkill[] }) {
  return p.skills.map((s) => s.category).filter(Boolean).join(", ") || "-";
}

// ---- ratings (A-13, A-40, A-41) ----

export type AdminReview = {
  id: string;
  job_id: string;
  rating: number;
  text: string | null;
  moderation_state: string;
  customer_name: string;
  job_title: string;
  professional: string;
  professional_id: string;
  reported_reason: string | null;
  created_at: string | null;
};

export type ReviewStatus = "Published" | "Review" | "Removed";

export const reviewStatusTone: Record<ReviewStatus, Tone> = { Published: "green", Review: "amber", Removed: "red" };

export function reviewStatus(state: string): ReviewStatus {
  if (state === "REMOVED") return "Removed";
  if (state === "FLAGGED") return "Review";
  return "Published";
}

// same formula the backend uses (services/work.py update_trust)
export function trustFactors(p: AdminPro) {
  const done = p.jobs_completed;
  const completion = 1 - p.jobs_cancelled / Math.max(done + p.jobs_cancelled, 1);
  const response = p.leads_received ? p.leads_answered / p.leads_received : 0.6;
  const rating = p.rating_count ? p.rating / 5 : 0.7;
  const experience = Math.min(done / 20, 1);
  const score = Math.round(40 * rating + 25 * completion + 20 * response + 15 * experience);
  return {
    score,
    factors: [
      { label: "Customer rating (40%)", percent: Math.round(rating * 100) },
      { label: "Completed without cancelling (25%)", percent: Math.round(completion * 100) },
      { label: "Lead response (20%)", percent: Math.round(response * 100) },
      { label: "Experience on Needora (15%)", percent: Math.round(experience * 100) },
    ],
  };
}
