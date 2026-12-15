import type { Tone } from "./admin";

// Notifications, broadcasts, help content and analytics (A-16, A-17, A-47..A-50).
// Content records come from /api/v1/admin/templates, /broadcasts, /faqs and /pages; this file keeps the shapes.

// ---- notification templates (GET /admin/templates) ----

export type Template = { key: string; title: string; body: string; is_active: boolean };

export const templateStatusTone: Record<string, Tone> = { Published: "green", Draft: "amber" };

export function templateStatus(t: Template) {
  return t.is_active ? "Published" : "Draft";
}

// ---- broadcasts (GET /admin/broadcasts) ----

export type ApiBroadcast = { id: string; audience: string; title: string; body: string; sent_count: number; created_at: string };

// label shown -> backend audience
export const audienceRoles = ["Customers", "Professionals", "All users"];
export const audienceCodes: Record<string, string> = { Customers: "customers", Professionals: "professionals", "All users": "all" };

// ---- help centre FAQ and pages (A-49) ----

export type ApiFaq = { id: string; audience: string; topic: string; question: string; answer: string; sort_order: number; is_published: boolean };
export type ApiPage = { slug: string; title: string; body: string; version: number; updated_at: string | null };

// ---- analytics (A-17, A-50) ----

export const periods = ["Last 7 days", "Last 30 days", "Last 90 days"];

// jobs completed per week; `previous` is the same week one period earlier (compare mode)

// last 30 days; adds up to the 1,842 rows shown on the export card

// ---- bottom cards shared by every screen in this section ----

export const sectionLinks = [
  { title: "Version history", text: "Open earlier versions", meta: "View", href: "/admin/content" },
  { title: "Broadcasts", text: "Messages sent to users", meta: "View", href: "/admin/content/broadcast" },
  { title: "Audit trail", text: "See every change", meta: "View", href: "/admin/staff" },
  { title: "Help centre", text: "See the live FAQ pages", meta: "Open", href: "/help" },
];
