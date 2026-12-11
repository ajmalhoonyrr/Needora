import type { Tone } from "./admin";

// Notifications, broadcasts, help content and analytics (A-16, A-17, A-47..A-50).
// Demo records until /api/v1/admin/templates, /broadcasts, /cms and /analytics are live.

// ---- notification templates ----

export type Template = {
  id: string;
  name: string;
  channel: string;
  languages: string;
  updated: string;
  status: "Published" | "Draft";
  titleEn: string;
  bodyEn: string;
  titleUr: string;
};

export const templateStatusTone: Record<Template["status"], Tone> = { Published: "green", Draft: "amber" };

export const templates: Template[] = [
  {
    id: "TPL-101",
    name: "Job accepted",
    channel: "Push",
    languages: "EN / UR",
    updated: "Today",
    status: "Published",
    titleEn: "Your professional is on the way",
    bodyEn: "Ali Raza accepted your request.",
    titleUr: "آپ کا پروفیشنل آ رہا ہے",
  },
  {
    id: "TPL-102",
    name: "Quote ready",
    channel: "Push + SMS",
    languages: "EN / UR",
    updated: "3 d ago",
    status: "Published",
    titleEn: "Your quote is ready",
    bodyEn: "Open the job to review the quote.",
    titleUr: "آپ کا کوٹ تیار ہے",
  },
  {
    id: "TPL-103",
    name: "Payout sent",
    channel: "Push",
    languages: "EN",
    updated: "1 w ago",
    status: "Draft",
    titleEn: "Your payout has been sent",
    bodyEn: "Check your earnings for the details.",
    titleUr: "",
  },
];

export function getTemplate(id: string) {
  return templates.find((t) => t.id === id);
}

// ---- broadcasts ----

export const broadcasts: { id: string; title: string; audience: string; channel: string; when: string; status: string; tone: Tone }[] = [
  { id: "BRD-031", title: "Service update", audience: "Customers · Sahiwal", channel: "Push", when: "Today", status: "Scheduled", tone: "blue" },
  { id: "BRD-030", title: "Update your bank details", audience: "Professionals", channel: "SMS", when: "3 d ago", status: "Sent", tone: "green" },
];

export const audienceRoles = ["Customers", "Professionals", "All users"];

// people we can reach per city, used for the estimated reach card
export const cityReach: { city: string; customers: number; pros: number }[] = [
  { city: "Sahiwal", customers: 1240, pros: 310 },
  { city: "Okara", customers: 860, pros: 190 },
  { city: "Pakpattan", customers: 540, pros: 120 },
  { city: "Vehari", customers: 410, pros: 95 },
  { city: "Arifwala", customers: 280, pros: 60 },
];

// ---- help centre FAQ (A-49) ----

export const faqDraft = {
  question: "How do I pay for a job?",
  category: "Payments",
  status: "Draft",
  answer: "You can pay cash or online after the job is marked complete.",
  slug: "how-do-i-pay-for-a-job",
};

export const helpRows: { question: string; category: string; status: "Draft" | "Published"; editable: boolean }[] = [
  { question: "How do I pay for a job?", category: "Payments", status: "Draft", editable: true },
  { question: "How do I report a problem?", category: "Safety", status: "Published", editable: false },
  { question: "How do I change my number?", category: "Account", status: "Published", editable: false },
];

// ---- analytics (A-17, A-50) ----

export const periods = ["Last 7 days", "Last 30 days", "Last 90 days"];

// jobs completed per week; `previous` is the same week one period earlier (compare mode)
export const weeklyJobs = [
  { week: "W1", count: 310, previous: 280 },
  { week: "W2", count: 342, previous: 301 },
  { week: "W3", count: 328, previous: 316 },
  { week: "W4", count: 371, previous: 322 },
  { week: "W5", count: 395, previous: 340 },
  { week: "W6", count: 382, previous: 351 },
  { week: "W7", count: 420, previous: 366 },
  { week: "W8", count: 446, previous: 372 },
  { week: "W9", count: 431, previous: 390 },
  { week: "W10", count: 468, previous: 402 },
];

export const shareByCategory: { label: string; percent: number; tone: Tone }[] = [
  { label: "Plumbing", percent: 34, tone: "blue" },
  { label: "Electrical", percent: 28, tone: "green" },
  { label: "AC Repair", percent: 22, tone: "amber" },
  { label: "Other", percent: 16, tone: "red" },
];

export const shareByArea: { label: string; percent: number; tone: Tone }[] = [
  { label: "Sahiwal", percent: 44, tone: "blue" },
  { label: "Okara", percent: 24, tone: "green" },
  { label: "Pakpattan", percent: 15, tone: "amber" },
  { label: "Other", percent: 17, tone: "red" },
];

// last 30 days; adds up to the 1,842 rows shown on the export card
export const jobsByArea = [
  { area: "Sahiwal", jobs: 812 },
  { area: "Okara", jobs: 446 },
  { area: "Pakpattan", jobs: 281 },
  { area: "Vehari", jobs: 186 },
  { area: "Arifwala", jobs: 117 },
];

export const exportFormats = ["CSV", "PDF"];

// ---- bottom cards shared by every screen in this section ----

export const sectionActivity = [
  { title: "Draft saved", text: "By a content editor", meta: "2 min ago" },
  { title: "Change reviewed", text: "By a second approver", meta: "18 min ago" },
  { title: "Version published", text: "Live in all apps", meta: "1 h ago" },
  { title: "Audit entry", text: "Recorded automatically", meta: "3 h ago" },
];

export const sectionLinks = [
  { title: "Version history", text: "Open earlier versions", meta: "View", href: "/admin/content" },
  { title: "Broadcasts", text: "Messages sent to users", meta: "View", href: "/admin/content/broadcast" },
  { title: "Audit trail", text: "See every change", meta: "View", href: "/admin/staff" },
  { title: "Help centre", text: "See the live FAQ pages", meta: "Open", href: "/help" },
];
