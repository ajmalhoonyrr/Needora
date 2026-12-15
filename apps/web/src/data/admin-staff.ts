import type { Tone } from "./admin";
import { label, timeAgo } from "@/lib/admin-api";

// Staff, roles, audit log and system settings. Records come from /api/v1/admin/staff, /admin/audit
// and /admin/settings; this file keeps the shapes and the fixed lists.

// roles a new member can be given (label shown -> backend role code)
export const inviteRoles = ["Support", "Admin", "Super admin"];
export const roleCodes: Record<string, string> = { Support: "support", Admin: "admin", "Super admin": "super_admin" };
export const staffRoles = ["support", "admin", "super_admin"];

// GET /admin/staff -> items[] (user_view)
export type ApiStaff = {
  id: string;
  phone: string;
  email: string | null;
  full_name: string | null;
  roles: string[];
  account_status: string;
  created_at: string;
};

export const staffStatusTone: Record<string, Tone> = { Active: "green", Pending: "amber", Suspended: "red", Banned: "red" };

// highest staff role of a person, e.g. "Super admin"
export function staffRole(m: ApiStaff) {
  const code = [...staffRoles].reverse().find((r) => m.roles.includes(r));
  return code ? label(code) : "-";
}

// ---- A-52 role & permission matrix ----
// These match the checks in the backend (support < admin < super_admin).

export const permissions = ["View", "Edit", "Approve", "Export"];

export const roleMatrix: { role: string; allowed: boolean[] }[] = [
  { role: "Support", allowed: [true, true, false, false] },
  { role: "Admin", allowed: [true, true, true, true] },
  { role: "Super admin", allowed: [true, true, true, true] },
];

// ---- audit log (A-18 tab, A-53 detail) ----

export type AuditEntry = {
  id: string;
  admin: string | null;
  action: string;
  target_type: string;
  target_id: string | null;
  reason: string | null;
  meta: Record<string, unknown> | null;
  created_at: string;
};

// turns audit rows into "Recent activity" items (titles must be unique for the list keys)
export function auditActivity(entries: AuditEntry[], count = 4) {
  const seen = new Set<string>();
  const items: { title: string; text: string; meta: string; href: string }[] = [];
  for (const a of entries) {
    const title = label(a.action);
    if (seen.has(title)) continue;
    seen.add(title);
    items.push({ title, text: `By ${a.admin ?? "system"}`, meta: timeAgo(a.created_at), href: `/admin/staff/audit/${a.id}` });
    if (items.length === count) break;
  }
  return items;
}

// ---- A-19 system settings ----

export type ApiSetting = { key: string; value: unknown; default: unknown; updated_at: string | null };

// text / number settings shown in the "General" card
export const generalFields: { key: string; label: string; type?: string }[] = [
  { key: "support_phone", label: "Support phone" },
  { key: "support_email", label: "Support email", type: "email" },
  { key: "maintenance_banner", label: "Maintenance banner" },
  { key: "platform_fee_percent", label: "Platform fee (%)", type: "number" },
];

// on/off settings shown in the "Switches" card (ai_enabled stays off until the AI module is ready)
export const settingSwitches: { key: string; label: string; text?: string }[] = [
  { key: "auto_broadcast_leads", label: "Auto-send leads", text: "Send new requests to the top 5 pros" },
  { key: "arrival_code_required", label: "Arrival code", text: "Pro enters the customer's 4 digit code" },
  { key: "free_cancel_before_arrival", label: "Free cancel before arrival" },
  { key: "pro_verification_required", label: "Pro verification required" },
];

export const relatedRecords = [
  { title: "Roles & permissions", text: "Who can do what", meta: "View", href: "/admin/staff/roles" },
  { title: "Audit trail", text: "See every change", meta: "View", href: "/admin/staff" },
  { title: "System settings", text: "Security and platform options", meta: "Open", href: "/admin/settings" },
];
