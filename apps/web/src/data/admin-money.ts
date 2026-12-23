import type { Tone } from "./admin";

// Shapes and colour helpers for the payment, dispute and matching screens.

// ---- payments, payouts and refunds (A-14, A-42, A-43, A-44) ----
// These screens read the admin API now; only the colour helpers live here.

// shapes sent back by /admin/payments, /admin/refunds, /admin/payouts and /admin/disputes
export type ApiPayment = {
  id: string;
  code: string;
  job_id: string;
  job_title: string;
  job_code: string;
  method: string;
  test_mode?: boolean; // paid on the practice page, no real money
  amount: number;
  status: string;
  customer_confirmed_at: string | null;
  pro_confirmed_at: string | null;
  settled_at: string | null;
  refunded_amount: number;
  platform_fee: number;
  pro_earning: number;
  created_at: string;
  customer_id?: string;
  professional_id?: string;
};

export type ApiRefund = {
  id: string;
  code: string;
  payment_id: string;
  dispute_id: string | null;
  amount: number;
  reason: string;
  status: string;
  created_at: string;
};

export type ApiPayout = {
  id: string;
  code: string;
  professional: string;
  professional_id: string;
  amount: number;
  method: Record<string, string> | null;
  status: string;
  test_money?: boolean; // the balance includes practice payments
  note: string | null;
  created_at: string;
};

export type ApiDispute = {
  id: string;
  code: string;
  job_id: string;
  job_code: string;
  job_title: string;
  opened_by_role: string;
  reason: string;
  details: string;
  evidence: { url: string; path: string }[];
  status: string;
  resolution: string | null;
  refund_amount: number | null;
  created_at: string;
  resolved_at: string | null;
  amount?: number | null;
};

export type ApiDisputeNote = {
  id: string;
  body: string;
  is_internal: boolean;
  author: string | null;
  author_roles: string[];
  created_at: string;
};

export type ApiDisputeDetail = ApiDispute & {
  job: { id: string; status: string; customer?: { id: string; name: string | null }; professional: { id: string; name: string } | null };
  payment: ApiPayment | null;
  notes: ApiDisputeNote[];
};

// dispute is still waiting for a decision
export function isOpenDispute(status: string) {
  return ["OPEN", "EVIDENCE_REQUESTED", "UNDER_REVIEW"].includes(status);
}

export function disputeTone(status: string): Tone {
  if (status === "OPEN" || status === "EVIDENCE_REQUESTED") return "amber";
  if (status === "UNDER_REVIEW") return "blue";
  return "green";
}

// payment / refund / payout status from the API -> pill colour
export function moneyStatusTone(status: string): Tone {
  if (["CASH_CONFIRMED", "PAID", "SETTLED"].includes(status)) return "green";
  if (["FAILED", "REJECTED", "REFUNDED"].includes(status)) return "red";
  if (["CASH_DUE", "PENDING", "REQUESTED", "REFUND_PENDING", "PARTIALLY_REFUNDED", "INITIATED"].includes(status)) return "amber";
  return "blue";
}

// "Related records" card on payment screens
export function paymentLinks(jobId: string | null, customerId: string | null, proId: string | null, ledgerHref: string) {
  return [
    { title: "Linked job", text: "Open the job record", href: jobId ? `/admin/jobs/${jobId}` : "/admin/jobs" },
    { title: "Customer", text: "Open the customer profile", href: customerId ? `/admin/customers/${customerId}` : "/admin/customers" },
    { title: "Professional", text: "Open the professional profile", href: proId ? `/admin/professionals/${proId}` : "/admin/professionals" },
    { title: "Ledger", text: "Open the ledger entry", href: ledgerHref },
  ];
}

// ---- matching (A-15, A-45, A-46) ----

export type Weights = { distance: number; trust: number; response: number; category: number };

// short label for the bars, long label for the settings list
export const weightLabels: { key: keyof Weights; label: string; long: string; tone: Tone }[] = [
  { key: "distance", label: "Distance", long: "Distance weight", tone: "blue" },
  { key: "trust", label: "Trust", long: "Trust weight", tone: "green" },
  { key: "response", label: "Response", long: "Response speed", tone: "amber" },
  { key: "category", label: "Category fit", long: "Category fit", tone: "blue" },
];

export const matchingLinks = [
  { title: "Live version", text: "Current v7 settings", href: "/admin/matching" },
  { title: "Simulation", text: "Compare v7 and v8", href: "/admin/matching/simulate" },
  { title: "Service areas", text: "Where categories are live", href: "/admin/catalogue/areas" },
  { title: "Audit trail", text: "See every change", href: "/admin/staff" },
];

// v7 vs v8 run on 200 past requests
