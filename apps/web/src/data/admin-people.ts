import type { Tone } from "./admin";

// Customers as the admin API sends them (GET /admin/customers, GET /admin/customers/{id}).

export type CustomerStatus = "Active" | "Suspended" | "New" | "Closed";

export const customerStatusTone: Record<CustomerStatus, Tone> = { Active: "green", Suspended: "red", New: "blue", Closed: "amber" };

export type AdminCustomer = {
  id: string;
  phone: string;
  full_name: string | null;
  city: string | null;
  account_status: string;
  created_at: string | null;
  jobs: number;
  spent: number;
  disputes: number;
};

export type CustomerDetail = Omit<AdminCustomer, "jobs" | "spent" | "disputes"> & {
  jobs: { id: string; code: string; title: string; category: { name: string }; status: string; created_at: string | null }[];
  payments: { id: string; job_id: string; amount: number; status: string }[];
  tickets: { id: string; code: string; subject: string; status: string }[];
};

// customers who joined in the last two weeks show as "New"
export function customerStatus(c: { account_status: string; created_at: string | null }): CustomerStatus {
  if (c.account_status === "SUSPENDED") return "Suspended";
  if (c.account_status === "CLOSED") return "Closed";
  const days = c.created_at ? (Date.now() - new Date(c.created_at).getTime()) / 86400000 : 99;
  return days <= 14 ? "New" : "Active";
}

// pill colour for a job status
export function jobTone(status: string): Tone {
  if (["COMPLETED", "CLOSED"].includes(status)) return "green";
  if (["CANCELLED", "EXPIRED", "DISPUTED"].includes(status)) return "red";
  if (["PENDING_MATCH", "COMPLETION_REQUESTED"].includes(status)) return "amber";
  return "blue";
}
