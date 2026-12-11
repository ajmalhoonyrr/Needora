import type { Tone } from "./admin";
import { categories } from "./categories";

// Service catalogue (A-06, A-24..A-30, A-54). Demo records until the
// /api/v1/admin/catalog endpoints are live. Slugs and names come from the
// public website categories so both sides stay in step.

export type CatalogueState = "Published" | "Draft";
export const stateTone: Record<string, Tone> = { Published: "green", Active: "green", Live: "green", Draft: "amber" };

export type AdminCategory = {
  slug: string;
  name: string;
  urdu: string;
  icon: string;
  state: CatalogueState;
  subcategoryCount: number;
  serviceCount: number;
  lastEdited: string;
  editor: string;
  safetyRules: number;
  subcategories: { name: string; services: number }[];
};

// numbers per slug: [subcategories, services, services in each listed subcategory]
const extra: Record<string, Omit<AdminCategory, "slug" | "name" | "subcategories"> & { perSub: number[] }> = {
  plumbing: { urdu: "پلمبنگ", icon: "wrench", state: "Published", subcategoryCount: 6, serviceCount: 24, lastEdited: "Today, 10:20 AM", editor: "Ayesha K.", safetyRules: 3, perSub: [8, 5, 6] },
  electrical: { urdu: "بجلی کا کام", icon: "bolt", state: "Published", subcategoryCount: 5, serviceCount: 19, lastEdited: "Nov 28, 4:05 PM", editor: "Hamza R.", safetyRules: 3, perSub: [7, 6, 6] },
  "ac-repair": { urdu: "اے سی مرمت", icon: "snowflake", state: "Published", subcategoryCount: 4, serviceCount: 12, lastEdited: "Nov 28, 11:40 AM", editor: "Hamza R.", safetyRules: 2, perSub: [4, 5, 3] },
  carpentry: { urdu: "بڑھئی کا کام", icon: "hammer", state: "Draft", subcategoryCount: 3, serviceCount: 9, lastEdited: "Nov 12, 2:15 PM", editor: "Ayesha K.", safetyRules: 1, perSub: [3, 4, 2] },
  painting: { urdu: "رنگ و روغن", icon: "brush", state: "Draft", subcategoryCount: 4, serviceCount: 11, lastEdited: "Nov 12, 9:30 AM", editor: "Ayesha K.", safetyRules: 1, perSub: [5, 3, 3] },
  cleaning: { urdu: "صفائی", icon: "sparkle", state: "Draft", subcategoryCount: 3, serviceCount: 8, lastEdited: "Oct 30, 5:50 PM", editor: "Hamza R.", safetyRules: 2, perSub: [3, 3, 2] },
};

export const adminCategories: AdminCategory[] = categories.map((c) => {
  const { perSub, ...rest } = extra[c.slug];
  return {
    ...rest,
    slug: c.slug,
    name: c.name === "AC repair" ? "AC Repair" : c.name,
    // subcategories reuse the "what we cover" list from the public site
    subcategories: c.covers.map((cover, i) => ({ name: cover.title, services: perSub[i] })),
  };
});

export function getAdminCategory(slug: string) {
  return adminCategories.find((c) => c.slug === slug);
}

export const iconOptions = ["wrench", "bolt", "snowflake", "hammer", "brush", "sparkle"];

// ---- shared side cards (A-06, A-24, A-26..A-30, A-54) ----

export const catalogueActivity = [
  { title: "Draft saved", text: "By a catalogue editor", meta: "2 min ago" },
  { title: "Change reviewed", text: "By a second approver", meta: "18 min ago" },
  { title: "Version published", text: "Live in all apps", meta: "1 h ago" },
  { title: "Audit entry", text: "Recorded automatically", meta: "3 h ago" },
];

export const catalogueLinks = [
  { title: "Version history", text: "Open earlier versions", meta: "View", href: "/admin/catalogue/categories" },
  { title: "Affected categories", text: "Open the category list", meta: "View", href: "/admin/catalogue" },
  { title: "Audit trail", text: "See every change", meta: "View", href: "/admin/staff" },
  { title: "Service areas", text: "Where each category is live", meta: "Open", href: "/admin/catalogue/areas" },
];

// ---- A-24 versions ----

export const versions: { version: string; changes: string; author: string; date: string; status: CatalogueState }[] = [
  { version: "v12", changes: "Added 2 services", author: "Ayesha K.", date: "Today", status: "Draft" },
  { version: "v11", changes: "Updated pricing rules", author: "Hamza R.", date: "Nov 28", status: "Published" },
  { version: "v10", changes: "New safety rule", author: "Ayesha K.", date: "Nov 12", status: "Published" },
];

// ---- A-26 pricing rule (one main service per category) ----

export type PricingRule = { service: string; visitFee: number; minPrice: number; maxPrice: number; unit: string };
export const priceUnits = ["Per job", "Per hour", "Per point", "Per sq ft"];

export const pricingRules: Record<string, PricingRule> = {
  plumbing: { service: "Leaking tap repair", visitFee: 500, minPrice: 800, maxPrice: 3500, unit: "Per job" },
  electrical: { service: "Switch or socket change", visitFee: 500, minPrice: 300, maxPrice: 2500, unit: "Per point" },
  "ac-repair": { service: "AC general service", visitFee: 800, minPrice: 2500, maxPrice: 6000, unit: "Per job" },
  carpentry: { service: "Door repair", visitFee: 400, minPrice: 700, maxPrice: 4000, unit: "Per job" },
  painting: { service: "Room painting", visitFee: 500, minPrice: 20, maxPrice: 45, unit: "Per sq ft" },
  cleaning: { service: "Kitchen cleaning", visitFee: 0, minPrice: 2000, maxPrice: 5000, unit: "Per job" },
};

// ---- A-27 skills ----

export const skills: { name: string; category: string; docs: string; status: "Active" | "Draft" }[] = [
  { name: "Geyser fitting", category: "plumbing", docs: "Certificate", status: "Active" },
  { name: "Wiring", category: "electrical", docs: "Certificate + ID", status: "Active" },
  { name: "Gas fitting", category: "plumbing", docs: "License", status: "Draft" },
  { name: "Gas charging", category: "ac-repair", docs: "Certificate", status: "Active" },
  { name: "Door and window repair", category: "carpentry", docs: "CNIC", status: "Active" },
  { name: "Interior painting", category: "painting", docs: "CNIC", status: "Active" },
  { name: "Deep cleaning", category: "cleaning", docs: "CNIC + police clearance", status: "Draft" },
];

export const checklist = [
  { title: "CNIC", text: "Always required" },
  { title: "Trade certificate", text: "Per skill" },
  { title: "Police clearance", text: "High-risk skills" },
];

// ---- A-28 safety ----

export const safetyPolicies: Record<string, { rules: { label: string; on: boolean }[]; highRisk: { service: string; note: string; level: "High" | "Medium" }[] }> = {
  plumbing: {
    rules: [
      { label: "Require photo before quote", on: true },
      { label: "Block gas work without license", on: true },
      { label: "Escalate if customer reports smell", on: true },
    ],
    highRisk: [{ service: "Gas fitting", note: "Licence required", level: "High" }],
  },
  electrical: {
    rules: [
      { label: "Require photo before quote", on: true },
      { label: "Block main board work without license", on: true },
      { label: "Escalate if customer reports sparks", on: true },
    ],
    highRisk: [{ service: "Wiring", note: "Licence required", level: "High" }],
  },
  "ac-repair": {
    rules: [
      { label: "Require photo before quote", on: true },
      { label: "Harness for outdoor units above ground floor", on: true },
    ],
    highRisk: [{ service: "Gas charging", note: "Certificate required", level: "Medium" }],
  },
  carpentry: { rules: [{ label: "Require photo before quote", on: false }], highRisk: [] },
  painting: { rules: [{ label: "Require photo before quote", on: false }], highRisk: [] },
  cleaning: {
    rules: [
      { label: "Require photo before quote", on: false },
      { label: "Only approved cleaning chemicals", on: true },
    ],
    highRisk: [],
  },
};

// ---- A-29 question templates ----

export type QuestionRow = { question: string; type: string; required: boolean; usedIn: string; status: "Active" | "Draft" };
export const questionTypes = ["Choice", "Yes / No", "Photo", "Short text"];

const photoQuestion: QuestionRow = { question: "Upload a photo", type: "Photo", required: false, usedIn: "All", status: "Active" };

export const questionTemplates: Record<string, QuestionRow[]> = {
  plumbing: [
    { question: "Where is the leak?", type: "Choice", required: true, usedIn: "Plumbing", status: "Active" },
    { question: "Is water still running?", type: "Yes / No", required: true, usedIn: "Plumbing", status: "Active" },
    photoQuestion,
  ],
  electrical: [
    { question: "Do you see sparks or smell burning?", type: "Yes / No", required: true, usedIn: "Electrical", status: "Active" },
    { question: "Which room is affected?", type: "Choice", required: true, usedIn: "Electrical", status: "Active" },
    photoQuestion,
  ],
  "ac-repair": [
    { question: "Which AC type do you have?", type: "Choice", required: true, usedIn: "AC Repair", status: "Active" },
    { question: "Is the AC cooling at all?", type: "Yes / No", required: true, usedIn: "AC Repair", status: "Active" },
    photoQuestion,
  ],
  carpentry: [{ question: "What needs fixing?", type: "Choice", required: true, usedIn: "Carpentry", status: "Active" }, photoQuestion],
  painting: [{ question: "Roughly how many rooms?", type: "Short text", required: false, usedIn: "Painting", status: "Draft" }, photoQuestion],
  cleaning: [{ question: "Which areas need cleaning?", type: "Choice", required: true, usedIn: "Cleaning", status: "Draft" }, photoQuestion],
};

// ---- A-30 publish ----

export const releaseChanges: { sign: "+" | "-" | ""; text: string }[] = [
  { sign: "+", text: "Added: Geyser installation" },
  { sign: "+", text: "Added: Drain cleaning" },
  { sign: "-", text: "Removed: Old tap fee rule" },
  { sign: "", text: "Unchanged: 38 services" },
];

export const releaseSteps = [
  { title: "Draft saved", text: "Ayesha K.", done: true },
  { title: "Preview checked", done: true },
  { title: "Publish", done: false },
];

// ---- A-54 service areas ----

export const areaColumns = [
  { slug: "plumbing", label: "Plumbing" },
  { slug: "electrical", label: "Electrical" },
  { slug: "ac-repair", label: "AC Repair" },
];

export type AreaRow = { area: string; available: Record<string, boolean>; status: "Live" | "Draft" };

export const serviceAreas: AreaRow[] = [
  { area: "Sahiwal", available: { plumbing: true, electrical: true, "ac-repair": true }, status: "Live" },
  { area: "Okara", available: { plumbing: true, electrical: true, "ac-repair": false }, status: "Live" },
  { area: "Pakpattan", available: { plumbing: true, electrical: false, "ac-repair": false }, status: "Draft" },
];
