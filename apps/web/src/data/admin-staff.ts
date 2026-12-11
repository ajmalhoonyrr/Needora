import type { Tone } from "./admin";

// Staff, roles, audit log and system settings. Demo records until the admin API is live.
// Ayesha Bilal is the signed-in staff member (staffUser in admin.ts).

// roles a new member can be invited with
export const inviteRoles = ["Operations admin", "Verification", "Finance", "Support", "Read only"];

export type StaffMember = {
  name: string;
  email: string;
  role: string;
  lastActive: string;
  twoFactor: boolean;
  status: "Active" | "Pending";
};

export const staffStatusTone: Record<StaffMember["status"], Tone> = { Active: "green", Pending: "amber" };

export const staffMembers: StaffMember[] = [
  { name: "Ayesha Bilal", email: "ayesha@needora.pk", role: "Operations admin", lastActive: "Today", twoFactor: true, status: "Active" },
  { name: "Hamza Raza", email: "hamza@needora.pk", role: "Finance", lastActive: "Today", twoFactor: true, status: "Active" },
  { name: "Sara Latif", email: "sara@needora.pk", role: "Support", lastActive: "3 d ago", twoFactor: false, status: "Pending" },
];

// ---- A-52 role & permission matrix ----

export const permissions = ["View", "Edit", "Approve", "Export"];

// one row per role, same order as `permissions`
export const roleMatrix: { role: string; allowed: boolean[] }[] = [
  { role: "Verification", allowed: [true, true, true, false] },
  { role: "Finance", allowed: [true, true, true, true] },
  { role: "Support", allowed: [true, true, false, false] },
  { role: "Read only", allowed: [true, false, false, false] },
];

// ---- audit log (A-18 tab, A-53 detail) ----

export type AuditEvent = {
  id: string;
  actor: string;
  action: string;
  area: string;
  time: string;
  // changed fields: "before" is removed, "after" is added
  changes: { field: string; before?: string; after?: string }[];
  // fields that stayed the same, shown greyed out under the diff
  context: { field: string; value: string }[];
};

export const auditEvents: AuditEvent[] = [
  {
    id: "AE-9921",
    actor: "Ayesha Bilal",
    action: "Changed matching radius",
    area: "Matching",
    time: "Today 11:20",
    changes: [{ field: "maxRadius", before: "20 km", after: "25 km" }],
    context: [{ field: "version", value: "v7" }],
  },
  {
    id: "AE-9918",
    actor: "Hamza Raza",
    action: "Issued refund",
    area: "Payments",
    time: "Today 09:41",
    changes: [
      { field: "refunded", before: "Rs 0", after: "Rs 400" },
      { field: "paymentStatus", before: "Paid", after: "Partly refunded" },
    ],
    context: [{ field: "job", value: "JOB-1140" }],
  },
  {
    id: "AE-9912",
    actor: "Ayesha Bilal",
    action: "Changed role permissions",
    area: "Staff & Audit",
    time: "Yesterday 15:30",
    changes: [{ field: "Support.approve", before: "true", after: "false" }],
    context: [{ field: "Support.edit", value: "true" }],
  },
  {
    id: "AE-9907",
    actor: "Sara Latif",
    action: "Added account note",
    area: "Customers",
    time: "Dec 09 14:12",
    changes: [{ field: "note", after: "Repeat-complaint check" }],
    context: [{ field: "customer", value: "CUS-0412" }],
  },
];

export function getAuditEvent(id: string) {
  return auditEvents.find((e) => e.id === id);
}

// ---- A-51 recent invitations ----

export const recentInvites = staffMembers.filter((m) => m.name !== "Hamza Raza");

// ---- A-19 system settings ----

export const generalSettings = {
  platformName: "Needora",
  supportEmail: "help@needora.pk",
  language: "English",
  currency: "PKR",
};

export const languages = ["English", "Urdu"];
export const currencies = ["PKR"];

export const settingSwitches = [
  { label: "Maintenance mode", text: "Pause new requests", on: false },
  { label: "Require 2FA for staff", on: true },
  { label: "Customer chat", on: true },
];

// ---- bottom cards shared by every screen in this section (same as Figma) ----

export const recentActivity = [
  { title: "Role updated", text: "By Ayesha Bilal", meta: "2 min ago" },
  { title: "Invite sent", text: "To a new support agent", meta: "18 min ago" },
  { title: "2FA turned on", text: "For a finance user", meta: "1 h ago" },
  { title: "Audit entry", text: "Recorded automatically", meta: "3 h ago" },
];

export const relatedRecords = [
  { title: "Last change", text: "Open the latest audit event", meta: "View", href: "/admin/staff/audit/AE-9921" },
  { title: "Roles & permissions", text: "Who can do what", meta: "View", href: "/admin/staff/roles" },
  { title: "Audit trail", text: "See every change", meta: "View", href: "/admin/staff" },
  { title: "System settings", text: "Security and platform options", meta: "Open", href: "/admin/settings" },
];
