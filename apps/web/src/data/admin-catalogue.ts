import type { Tone } from "./admin";

// Service catalogue (A-06, A-24..A-30, A-54). Records come from /api/v1/admin/categories and /admin/zones.
// This file keeps the shapes the API sends back plus a few fixed lists used by the forms.

export type CatalogueState = "Published" | "Draft";
export const stateTone: Record<string, Tone> = { Published: "green", Active: "green", Live: "green", Draft: "amber" };

// GET /admin/categories -> items[]
export type ApiCategory = {
  id: string;
  slug: string;
  name: string;
  name_ur: string | null;
  description: string | null;
  icon_key: string | null;
  risk_tags: string[] | null;
  safety_note: string | null;
  visit_fee: number;
  is_active: boolean;
  sort_order: number;
  synonyms?: string[] | null;
  jobs_total?: number;
  pros_approved?: number;
  subcategories: { id: string; slug: string; name: string; is_active: boolean }[];
};

// GET /admin/zones -> items[]
export type ApiZone = { id: string; city: string; name: string; latitude: number | null; longitude: number | null; is_active: boolean };

// active categories show as "Published", hidden ones as "Draft"
export function categoryState(c: ApiCategory): CatalogueState {
  return c.is_active ? "Published" : "Draft";
}

export const catalogueLinks = [
  { title: "Version history", text: "Open earlier versions", meta: "View", href: "/admin/catalogue/categories" },
  { title: "Affected categories", text: "Open the category list", meta: "View", href: "/admin/catalogue" },
  { title: "Audit trail", text: "See every change", meta: "View", href: "/admin/staff" },
  { title: "Service areas", text: "Where each category is live", meta: "Open", href: "/admin/catalogue/areas" },
];

// ---- A-26 pricing ----

export const priceUnits = ["Per job", "Per hour", "Per point", "Per sq ft"];

// ---- A-27 skills (no skills table in the backend yet, see backend-gaps.md) ----

export type SkillRow = { name: string; category_slug: string; docs: string; status: "Active" | "Draft" };

export const checklist = [
  { title: "CNIC", text: "Always required" },
  { title: "Trade certificate", text: "Per skill" },
  { title: "Police clearance", text: "High-risk skills" },
];

// ---- A-28 safety rules (no table yet) ----

export type SafetyRule = { label: string; on: boolean };

// ---- A-29 question templates (no table yet) ----

export type QuestionRow = { question: string; type: string; required: boolean; usedIn: string; status: "Active" | "Draft" };
export const questionTypes = ["Choice", "Yes / No", "Photo", "Short text"];
