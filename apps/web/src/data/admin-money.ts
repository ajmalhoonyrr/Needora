import type { Tone } from "./admin";

// Ratings & trust, payments and matching. Demo records until the admin API is live.

// only these jobs have a demo detail page, the rest open the jobs list
export function jobHref(job: string) {
  return ["JOB-1182", "JOB-1140", "JOB-1098"].includes(job) ? `/admin/jobs/${job}` : "/admin/jobs";
}

// "Rs 1,650"
export function rupees(amount: number) {
  return `Rs ${amount.toLocaleString("en-PK")}`;
}

// ---- ratings & reviews (A-13, A-40) ----

export type Review = {
  id: string;
  title: string;
  text: string;
  pro: string;
  proId: string;
  rating: number;
  reported: boolean;
  job: string;
  date: string;
  status: "Published" | "Review" | "Removed";
  reportedBy?: string;
  reason?: string;
};

export const reviewStatusTone: Record<Review["status"], Tone> = { Published: "green", Review: "amber", Removed: "red" };

export const reviews: Review[] = [
  {
    id: "REV-3305",
    title: "Quick and polite",
    text: "Quick and polite. Fixed the tap in 20 minutes and cleaned up after.",
    pro: "Ali Raza",
    proId: "PRO-0087",
    rating: 5,
    reported: false,
    job: "JOB-1182",
    date: "Today",
    status: "Published",
  },
  {
    id: "REV-3302",
    title: "Arrived late",
    text: "Arrived late, but the work itself was fine.",
    pro: "Imran Shah",
    proId: "PRO-0094",
    rating: 3,
    reported: false,
    job: "JOB-1140",
    date: "Yesterday",
    status: "Published",
  },
  {
    id: "REV-3298",
    title: "Rude behaviour",
    text: "Very rude behaviour. Would not recommend.",
    pro: "Zeeshan Ali",
    proId: "PRO-0207",
    rating: 1,
    reported: true,
    job: "JOB-1166",
    date: "2 d ago",
    status: "Review",
    reportedBy: "Professional",
    reason: "Abusive language",
  },
];

export function getReview(id: string) {
  return reviews.find((r) => r.id === id);
}

// ---- trust scores (A-41) ----

export type TrustProfile = {
  id: string;
  name: string;
  score: number;
  newScore: number;
  updated: string;
  factors: { label: string; weight: number; tone: Tone }[];
};

// same formula for every professional for now
const trustFactors: TrustProfile["factors"] = [
  { label: "Ratings", weight: 35, tone: "green" },
  { label: "On-time", weight: 25, tone: "blue" },
  { label: "Completion", weight: 20, tone: "blue" },
  { label: "Disputes", weight: 20, tone: "amber" },
];

export const trustProfiles: TrustProfile[] = [
  { id: "PRO-0207", name: "Zeeshan Ali", score: 74, newScore: 76, updated: "2 d ago", factors: trustFactors },
  { id: "PRO-0087", name: "Ali Raza", score: 88, newScore: 88, updated: "Today", factors: trustFactors },
  { id: "PRO-0094", name: "Imran Shah", score: 63, newScore: 61, updated: "5 d ago", factors: trustFactors },
];

export function getTrustProfile(id: string) {
  return trustProfiles.find((p) => p.id === id);
}

export const trustActivity = [
  { title: "Documents uploaded", text: "CNIC and certificate", meta: "2 min ago" },
  { title: "Verification reviewed", text: "By verification officer", meta: "18 min ago" },
  { title: "Trust score updated", text: "After the latest job", meta: "1 h ago" },
  { title: "Note added", text: "Internal comment saved", meta: "3 h ago" },
];

export const trustLinks = [
  { title: "Verification file", text: "Open submitted documents", href: "/admin/verification" },
  { title: "Completed jobs", text: "Open job history", href: "/admin/jobs" },
  { title: "Ratings", text: "Open customer reviews", href: "/admin/ratings" },
  { title: "Audit trail", text: "See every change", href: "/admin/staff" },
];

// ---- payments (A-14, A-42) ----

export type Transaction = {
  id: string;
  job: string;
  customerId: string;
  method: "Cash" | "Online card";
  amount: number;
  date: string;
  status: "Paid" | "Failed";
  gateway: string;
  // ledger steps: started, callback, reconciled
  ledger: { started: string; callback?: string; reconciled?: string };
};

export const txnStatusTone: Record<Transaction["status"], Tone> = { Paid: "green", Failed: "red" };

export const transactions: Transaction[] = [
  {
    id: "TXN-9021",
    job: "JOB-1182",
    customerId: "CUS-0412",
    method: "Cash",
    amount: 1650,
    date: "Today",
    status: "Paid",
    gateway: "Cash collected",
    ledger: { started: "Today 10:12", callback: "Today 10:12", reconciled: "Today 10:40" },
  },
  {
    id: "TXN-9020",
    job: "JOB-1181",
    customerId: "CUS-0418",
    method: "Online card",
    amount: 2200,
    date: "Today",
    status: "Paid",
    gateway: "00 Approved",
    ledger: { started: "Today 09:05", callback: "Today 09:05", reconciled: "Today 09:30" },
  },
  {
    id: "TXN-9018",
    job: "JOB-1177",
    customerId: "CUS-0431",
    method: "Online card",
    amount: 900,
    date: "Yesterday",
    status: "Failed",
    gateway: "Callback missing",
    ledger: { started: "Yesterday 18:02" },
  },
];

export function getTransaction(id: string) {
  return transactions.find((t) => t.id === id);
}

export const paymentActivity = [
  { title: "Payment captured", text: "Card or wallet", meta: "2 min ago" },
  { title: "Ledger entry added", text: "Recorded by the system", meta: "18 min ago" },
  { title: "Review completed", text: "By finance staff", meta: "1 h ago" },
  { title: "Export generated", text: "CSV for this view", meta: "3 h ago" },
];

// "Related records" card on payment screens
export function paymentLinks(job: string, customerId: string, ledgerHref: string) {
  return [
    { title: "Linked job", text: "Open the job record", href: jobHref(job) },
    { title: "Customer", text: "Open the customer profile", href: `/admin/customers/${customerId}` },
    { title: "Professional", text: "Open the professional profile", href: "/admin/professionals/PRO-0207" },
    { title: "Ledger", text: "Open the ledger entry", href: ledgerHref },
  ];
}

// ---- payouts (A-43) ----

// Proposed: Needora keeps 10% commission, to be confirmed by the team
export const commissionRate = 0.1;

export const payoutBatch = {
  id: "PB-014",
  pros: 12,
  total: 186400,
  lines: [
    { id: "PRO-0087", pro: "Ali Raza", jobs: 9, gross: 14200, onHold: false },
    { id: "PRO-0094", pro: "Imran Shah", jobs: 7, gross: 11900, onHold: false },
    { id: "PRO-0207", pro: "Zeeshan Ali", jobs: 4, gross: 6800, onHold: true },
  ],
};

// ---- refunds (A-44) ----

export const refund = {
  id: "RF-052",
  job: "JOB-1179",
  customerId: "CUS-0447",
  original: 3400,
  amount: 1200,
  method: "Original card",
  approvedBy: "Hamza R.",
  approvedAt: "Today",
};

// ---- matching (A-15, A-45, A-46) ----

export type Weights = { distance: number; trust: number; response: number; category: number };

// short label for the bars, long label for the settings list
export const weightLabels: { key: keyof Weights; label: string; long: string; tone: Tone }[] = [
  { key: "distance", label: "Distance", long: "Distance weight", tone: "blue" },
  { key: "trust", label: "Trust", long: "Trust weight", tone: "green" },
  { key: "response", label: "Response", long: "Response speed", tone: "amber" },
  { key: "category", label: "Category fit", long: "Category fit", tone: "blue" },
];

export const activeConfig = {
  version: "v7",
  weights: { distance: 35, trust: 30, response: 20, category: 15 } as Weights,
  maxRadius: 25,
  maxOffers: 5,
};

export const matchingActivity = [
  { title: "Draft v8 saved", text: "By Ayesha Bilal", meta: "2 min ago" },
  { title: "Simulation run", text: "v7 and v8 on 200 past requests", meta: "18 min ago" },
  { title: "v7 published", text: "Live in all apps", meta: "1 h ago" },
  { title: "Audit entry", text: "Recorded automatically", meta: "3 h ago" },
];

export const matchingLinks = [
  { title: "Live version", text: "Current v7 settings", href: "/admin/matching" },
  { title: "Simulation", text: "Compare v7 and v8", href: "/admin/matching/simulate" },
  { title: "Service areas", text: "Where categories are live", href: "/admin/catalogue/areas" },
  { title: "Audit trail", text: "See every change", href: "/admin/staff" },
];

// v7 vs v8 run on 200 past requests
export const simExamples = [
  { request: "REQ-2012", v7: "Ali Raza", v8: "Imran Shah", why: "Higher trust" },
  { request: "REQ-2013", v7: "Bilal A.", v8: "Bilal A.", why: "No change" },
];
