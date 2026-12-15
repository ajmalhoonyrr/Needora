import type { Tone } from "./admin";

// Jobs and live operations come from the admin API (GET /api/v1/admin/jobs, /admin/live).
// The types below follow the JSON the backend sends. Disputes further down are still demo records.

// ---- jobs (A-10, A-35) ----

export type JobCard = {
  id: string;
  code: string;
  title: string;
  category: { id: string; name: string };
  status: string;
  urgency: string;
  area: string | null;
  visit_fee: number;
  created_at: string;
  updated_at: string;
};

// one row of GET /admin/jobs
export type AdminJob = JobCard & {
  customer: { id: string; name: string | null };
  professional: { id: string; name: string } | null;
  amount: number | null;
  messages: number;
};

export type JobEvent = { id: string; event_type: string; to_status: string | null; note: string | null; created_at: string };

// GET /admin/jobs/{id}
export type JobDetail = JobCard & {
  description: string | null;
  customer: { id: string; name: string | null; phone: string };
  professional: { id: string; name: string } | null;
  quotes: { id: string; total: number; status: string }[];
  payment: { id: string; amount: number; status: string } | null;
  events: JobEvent[];
  message_count: number;
};

export type Candidate = {
  id: string;
  name: string;
  rating: number;
  distance_km: number | null;
  score: number | null;
  is_online: boolean;
};

// GET /admin/audit
export type AuditRow = { id: string; admin: string | null; action: string; target_id: string; reason: string | null; created_at: string };

const doneStatuses = ["COMPLETED", "CLOSED"];
const activeStatuses = ["QUOTE_ACCEPTED", "BOOKED", "IN_PROGRESS", "COMPLETION_REQUESTED"];
const openStatuses = ["SUBMITTED", "AI_REVIEWED", "NEEDS_DETAILS", "PENDING_MATCH", "OFFERS_AVAILABLE"];

// groups used by the filter chips and the "jobs by status" bars
export function jobGroup(status: string) {
  if (doneStatuses.includes(status)) return "Completed";
  if (activeStatuses.includes(status)) return "In progress";
  if (openStatuses.includes(status)) return "Open";
  if (status === "DISPUTED") return "Disputed";
  return "Cancelled";
}

export function jobTone(status: string): Tone {
  const group = jobGroup(status);
  if (group === "Completed") return "green";
  if (group === "Open") return "amber";
  if (group === "In progress") return "blue";
  return "red";
}

// each timeline step and the job event that finishes it
export const timelineSteps = [
  { label: "Request created", event: "created" },
  { label: "Professional accepted", event: "pro_accepted" },
  { label: "On the way", event: "pro_on_the_way" },
  { label: "Work started", event: "work_started" },
  { label: "Completed", event: "completion_confirmed" },
  { label: "Payment", event: "payment_settled" },
];

// "14 Dec, 09:10"
export function dateTime(iso: string) {
  return new Date(iso).toLocaleString("en-PK", { day: "numeric", month: "short", hour: "2-digit", minute: "2-digit" });
}

// ActivityList keys rows by title, so keep only the newest row of each title
export function uniqueTitles<T extends { title: string }>(items: T[]) {
  const seen = new Set<string>();
  return items.filter((item) => {
    if (seen.has(item.title)) return false;
    seen.add(item.title);
    return true;
  });
}

// newest job events as activity rows
export function eventActivity(events: JobEvent[], count = 4) {
  const rows = [...events].reverse().map((e) => ({
    title: e.event_type.charAt(0).toUpperCase() + e.event_type.slice(1).replace(/_/g, " "),
    text: e.note ?? (e.to_status ? `Status ${e.to_status.toLowerCase().replace(/_/g, " ")}` : "Recorded by the system"),
    meta: dateTime(e.created_at),
  }));
  return uniqueTitles(rows).slice(0, count);
}

// audit rows for setting changes (matching screens) -> activity rows
export function settingActivity(rows: AuditRow[] | undefined) {
  const items = (rows ?? []).map((a) => ({
    title: `${a.target_id.replace(/_/g, " ")} changed`,
    text: `${a.reason ?? ""} (by ${a.admin ?? "staff"})`,
    meta: dateTime(a.created_at),
  }));
  return items.length ? uniqueTitles(items) : [{ title: "No changes yet", text: "Saved changes show here" }];
}

// ---- analytics (A-17, A-50), worked out from GET /admin/jobs ----

export const periods = ["Last 7 days", "Last 30 days", "Last 90 days"];
const DAY = 24 * 60 * 60 * 1000;

// Splits the jobs into bars: one bar per day for 7 days, one per week for longer periods.
// `back` moves the window one whole period back (for compare mode).
export function jobBars(jobs: AdminJob[], period: string, back = 0) {
  const days = parseInt(period.replace(/\D/g, ""), 10);
  const size = days === 7 ? 1 : 7;
  const count = Math.ceil(days / size);
  const end = new Date();
  end.setHours(24, 0, 0, 0);
  const endTime = end.getTime() - back * count * size * DAY;
  return Array.from({ length: count }, (_, i) => {
    const to = endTime - (count - 1 - i) * size * DAY;
    const from = to - size * DAY;
    const label = size === 1 ? new Date(from).toLocaleDateString("en-US", { weekday: "short" }) : `W${i + 1}`;
    const total = jobs.filter((j) => {
      const t = new Date(j.created_at).getTime();
      return t >= from && t < to;
    }).length;
    return { week: label, count: total };
  });
}

// jobs created inside the chosen period
export function jobsInPeriod(jobs: AdminJob[], period: string) {
  const days = parseInt(period.replace(/\D/g, ""), 10);
  return jobs.filter((j) => Date.now() - new Date(j.created_at).getTime() < days * DAY);
}

// ---- live map (A-11) ----

export type PinKind = "job" | "pro" | "unassigned" | "alert";

export const pinTone: Record<PinKind, { dot: string; label: string }> = {
  job: { dot: "bg-brand", label: "Active job" },
  pro: { dot: "bg-[#019762]", label: "Online professional" },
  unassigned: { dot: "bg-[#e09000]", label: "Unassigned request" },
  alert: { dot: "bg-[#dc3b3b]", label: "Alert" },
};

// GET /admin/live
export type LiveData = {
  pros: { id: string; name: string; lat: number | null; lng: number | null; updated_at: string | null }[];
  jobs: (JobCard & { lat: number | null; lng: number | null; kind: PinKind })[];
};

// ---- disputes (A-12, A-38, A-39) ----

export function rupees(value: number) {
  return `Rs ${value.toLocaleString("en-US")}`;
}
