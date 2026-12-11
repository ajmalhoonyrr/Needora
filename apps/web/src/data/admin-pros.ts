import type { Tone } from "./admin";

// Professionals and verification cases. Demo records until the admin API is live
// (GET /api/v1/admin/professionals, GET /api/v1/admin/verifications).

export type ProStatus = "Active" | "Pending" | "Restricted";

export type Professional = {
  id: string;
  name: string;
  category: string;
  skills: string;
  area: string;
  trust: string;
  trustNote: string;
  jobs: number;
  earnings: string;
  disputes: number;
  status: ProStatus;
  caseId?: string;
  performance: { category: string; jobs: number; rating: string; cancelRate: string; status: ProStatus }[];
  documents: { name: string; status: "Verified" | "Pending" }[];
};

export const proStatusTone: Record<ProStatus, Tone> = { Active: "green", Pending: "amber", Restricted: "red" };

export const professionals: Professional[] = [
  {
    id: "PRO-0087",
    name: "Ali Raza",
    category: "Plumbing",
    skills: "Plumbing, geyser fitting",
    area: "Model Town",
    trust: "92",
    trustNote: "Excellent",
    jobs: 124,
    earnings: "Rs 188K",
    disputes: 0,
    status: "Active",
    performance: [
      { category: "Plumbing", jobs: 98, rating: "4.9", cancelRate: "1%", status: "Active" },
      { category: "Geyser fitting", jobs: 26, rating: "4.7", cancelRate: "3%", status: "Active" },
    ],
    documents: [
      { name: "CNIC", status: "Verified" },
      { name: "Trade certificate", status: "Verified" },
      { name: "Police clearance", status: "Pending" },
    ],
  },
  {
    id: "PRO-0094",
    name: "Imran Shah",
    category: "Electrical",
    skills: "Wiring, UPS setup",
    area: "Satellite Town",
    trust: "88",
    trustNote: "Good",
    jobs: 96,
    earnings: "Rs 142K",
    disputes: 1,
    status: "Active",
    performance: [
      { category: "Electrical", jobs: 81, rating: "4.7", cancelRate: "2%", status: "Active" },
      { category: "UPS setup", jobs: 15, rating: "4.5", cancelRate: "4%", status: "Active" },
    ],
    documents: [
      { name: "CNIC", status: "Verified" },
      { name: "Trade certificate", status: "Verified" },
      { name: "Police clearance", status: "Verified" },
    ],
  },
  {
    id: "PRO-0207",
    name: "Zeeshan Ali",
    category: "AC Repair",
    skills: "AC service, gas refill",
    area: "Farid Town",
    trust: "71",
    trustNote: "Needs attention",
    jobs: 40,
    earnings: "Rs 58K",
    disputes: 2,
    status: "Restricted",
    performance: [
      { category: "AC service", jobs: 31, rating: "4.1", cancelRate: "6%", status: "Active" },
      { category: "Gas refill", jobs: 9, rating: "3.6", cancelRate: "11%", status: "Restricted" },
    ],
    documents: [
      { name: "CNIC", status: "Verified" },
      { name: "Trade certificate", status: "Verified" },
      { name: "Police clearance", status: "Pending" },
    ],
  },
  {
    id: "PRO-0112",
    name: "Kamran Yusuf",
    category: "Carpentry",
    skills: "Furniture repair, door fitting",
    area: "City Center",
    trust: "—",
    trustNote: "No jobs yet",
    jobs: 0,
    earnings: "Rs 0",
    disputes: 0,
    status: "Pending",
    caseId: "VER-3301",
    performance: [{ category: "Carpentry", jobs: 0, rating: "—", cancelRate: "—", status: "Pending" }],
    documents: [
      { name: "CNIC", status: "Verified" },
      { name: "Trade certificate", status: "Pending" },
      { name: "Police clearance", status: "Pending" },
    ],
  },
];

export function getPro(id: string) {
  return professionals.find((p) => p.id === id);
}

// the same two cards close every People screen in Figma
export const proActivity = [
  { title: "Documents uploaded", text: "CNIC and certificate", meta: "2 min ago" },
  { title: "Verification reviewed", text: "By verification officer", meta: "18 min ago" },
  { title: "Trust score updated", text: "After the latest job", meta: "1 h ago" },
  { title: "Note added", text: "Internal comment saved", meta: "3 h ago" },
];

export const proRelated = [
  { title: "Verification file", text: "Open submitted documents", meta: "View", href: "/admin/verification" },
  { title: "Completed jobs", text: "Open job history", meta: "View", href: "/admin/jobs" },
  { title: "Ratings", text: "Open customer reviews", meta: "View", href: "/admin/ratings" },
  { title: "Audit trail", text: "See every change", meta: "Open", href: "/admin/staff" },
];

export const suspendReasons = ["Safety complaint", "Fraud or payment abuse", "Repeated no-shows", "Misconduct", "Document problem"];

// ---- verification (A-05, A-22, A-23) ----

export type CaseStatus = "Pending" | "In review";

export type VerificationCase = {
  id: string;
  proId?: string;
  applicant: string;
  category: string;
  submitted: string;
  overSla: boolean;
  documents: string;
  reviewer: string;
  status: CaseStatus;
  // A-22 checklist, one row per document
  checklist: { document: string; note: string; ok: boolean }[];
  // A-23 four-eyes
  reviewer1: { name: string; vote: string };
  reviewer2: string;
  flow: { step: string; when: string; done: boolean }[];
};

export const caseStatusTone: Record<CaseStatus, Tone> = { Pending: "amber", "In review": "blue" };

export const verificationCases: VerificationCase[] = [
  {
    id: "VER-3301",
    proId: "PRO-0112",
    applicant: "Kamran Yusuf",
    category: "Carpentry",
    submitted: "2 h ago",
    overSla: false,
    documents: "4 of 5",
    reviewer: "Unassigned",
    status: "Pending",
    checklist: [
      { document: "CNIC front", note: "Readable · matches name", ok: true },
      { document: "CNIC back", note: "Readable", ok: true },
      { document: "Trade certificate", note: "Expiry unclear", ok: false },
    ],
    reviewer1: { name: "Ayesha K.", vote: "Approve" },
    reviewer2: "Waiting",
    flow: [
      { step: "Submitted", when: "2 h ago", done: true },
      { step: "Reviewer 1 approved", when: "Today 11:20", done: true },
      { step: "Second approval", when: "Waiting", done: false },
      { step: "Account live", when: "Next", done: false },
    ],
  },
  {
    id: "VER-3302",
    applicant: "Nadia Iqbal",
    category: "Cleaning",
    submitted: "5 h ago",
    overSla: false,
    documents: "5 of 5",
    reviewer: "Ayesha",
    status: "In review",
    checklist: [
      { document: "CNIC front", note: "Readable · matches name", ok: true },
      { document: "CNIC back", note: "Readable", ok: true },
      { document: "Work photos", note: "Clear, recent", ok: true },
    ],
    reviewer1: { name: "Ayesha K.", vote: "In review" },
    reviewer2: "Not started",
    flow: [
      { step: "Submitted", when: "5 h ago", done: true },
      { step: "Reviewer 1 approved", when: "In review", done: false },
      { step: "Second approval", when: "Waiting", done: false },
      { step: "Account live", when: "Next", done: false },
    ],
  },
  {
    id: "VER-3303",
    applicant: "Faisal Mehmood",
    category: "Plumbing",
    submitted: "1 d ago",
    overSla: true,
    documents: "3 of 5",
    reviewer: "Unassigned",
    status: "Pending",
    checklist: [
      { document: "CNIC front", note: "Readable · matches name", ok: true },
      { document: "CNIC back", note: "Blurry photo", ok: false },
      { document: "Trade certificate", note: "Not uploaded", ok: false },
    ],
    reviewer1: { name: "Unassigned", vote: "Not started" },
    reviewer2: "Not started",
    flow: [
      { step: "Submitted", when: "1 d ago", done: true },
      { step: "Reviewer 1 approved", when: "Waiting", done: false },
      { step: "Second approval", when: "Waiting", done: false },
      { step: "Account live", when: "Next", done: false },
    ],
  },
];

export function getCase(id: string) {
  return verificationCases.find((c) => c.id === id);
}
