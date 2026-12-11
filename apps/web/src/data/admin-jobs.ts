import type { Tone } from "./admin";

// Jobs, live operations and disputes. Demo records until the admin API is live
// (GET /api/v1/admin/jobs, GET /api/v1/admin/live, GET /api/v1/admin/disputes).

// ---- jobs (A-10, A-35) ----

export type JobStatus = "In progress" | "Completed" | "Disputed";

export const jobStatusTone: Record<JobStatus, Tone> = { "In progress": "blue", Completed: "green", Disputed: "red" };

export type Job = {
  id: string;
  customer: string;
  customerId: string;
  pro: string;
  category: string;
  amount: string;
  status: JobStatus;
  times: string[]; // time of each finished timeline step, in order
  messages: number;
};

export const jobs: Job[] = [
  {
    id: "JOB-1182",
    customer: "Sana M.",
    customerId: "CUS-0412",
    pro: "Ali Raza",
    category: "Plumbing",
    amount: "Rs 1,650",
    status: "In progress",
    times: ["Today 09:10", "09:18", "09:40", "10:02"],
    messages: 12,
  },
  {
    id: "JOB-1181",
    customer: "Ahmed K.",
    customerId: "CUS-0418",
    pro: "Imran Shah",
    category: "Electrical",
    amount: "Rs 2,200",
    status: "Completed",
    times: ["Today 08:05", "08:11", "08:30", "08:52", "10:15", "10:17"],
    messages: 7,
  },
  {
    id: "JOB-1179",
    customer: "Usman T.",
    customerId: "CUS-0431",
    pro: "Zeeshan Ali",
    category: "AC Repair",
    amount: "Rs 3,400",
    status: "Disputed",
    times: ["Dec 09 14:20", "14:26", "14:55", "15:20", "17:05"],
    messages: 21,
  },
  {
    id: "JOB-1177",
    customer: "Hina R.",
    customerId: "CUS-0447",
    pro: "Ali Raza",
    category: "Plumbing",
    amount: "Rs 900",
    status: "Completed",
    times: ["Dec 09 11:00", "11:04", "11:20", "11:41", "12:30", "12:31"],
    messages: 4,
  },
  {
    id: "JOB-1166",
    customer: "Bilal A.",
    customerId: "CUS-0452",
    pro: "Imran Shah",
    category: "Electrical",
    amount: "Rs 2,600",
    status: "Disputed",
    times: ["Dec 07 10:30", "10:41", "11:05", "11:30", "13:10"],
    messages: 15,
  },
  {
    id: "JOB-1150",
    customer: "Hina R.",
    customerId: "CUS-0447",
    pro: "Zeeshan Ali",
    category: "AC Repair",
    amount: "Rs 4,100",
    status: "Completed",
    times: ["Dec 05 16:00", "16:09", "16:35", "17:00", "18:20", "18:22"],
    messages: 9,
  },
  {
    id: "JOB-1140",
    customer: "Sana M.",
    customerId: "CUS-0412",
    pro: "Imran Shah",
    category: "Electrical",
    amount: "Rs 2,400",
    status: "Completed",
    times: ["Nov 20 14:40", "14:46", "15:00", "15:12", "17:10", "17:14"],
    messages: 9,
  },
  {
    id: "JOB-1098",
    customer: "Sana M.",
    customerId: "CUS-0412",
    pro: "Zeeshan Ali",
    category: "AC Repair",
    amount: "Rs 4,800",
    status: "Completed",
    times: ["Oct 02 15:10", "15:15", "15:40", "15:58", "17:30", "17:33"],
    messages: 6,
  },
];

export function getJob(id: string) {
  return jobs.find((j) => j.id === id);
}

export const timelineSteps = ["Request created", "Professional accepted", "On the way", "Work started", "Completed", "Payment"];

export const jobActivity = [
  { title: "Job created", text: "Customer request received", meta: "2 min ago" },
  { title: "Professional matched", text: "By the matching engine", meta: "18 min ago" },
  { title: "Status updated", text: "Moved to the next stage", meta: "1 h ago" },
  { title: "Note added", text: "Internal comment saved", meta: "3 h ago" },
];

// ---- manual dispatch (A-36, AM-04) ----

export const candidates = [
  { name: "Imran Shah", distance: "2.1 km", trust: 88, response: "4 min", free: true },
  { name: "Zeeshan Ali", distance: "3.4 km", trust: 81, response: "9 min", free: true },
  { name: "Bilal Ahmad", distance: "6.0 km", trust: 74, response: "12 min", free: false },
];

// ---- live map (A-11) ----

export type PinKind = "job" | "pro" | "unassigned" | "alert";

export const pinTone: Record<PinKind, { dot: string; label: string }> = {
  job: { dot: "bg-brand", label: "Active job" },
  pro: { dot: "bg-[#019762]", label: "Online professional" },
  unassigned: { dot: "bg-[#e09000]", label: "Unassigned request" },
  alert: { dot: "bg-[#dc3b3b]", label: "Alert" },
};

// x and y are percentages inside the map panel
export const mapPins: { id: string; kind: PinKind; category: string; label: string; x: number; y: number; href: string }[] = [
  { id: "JOB-1182", kind: "job", category: "Plumbing", label: "JOB-1182 · Plumbing, in progress", x: 18, y: 21, href: "/admin/jobs/JOB-1182" },
  { id: "unassigned-1", kind: "unassigned", category: "Electrical", label: "Unassigned electrical request", x: 73, y: 30, href: "/admin/jobs" },
  { id: "pro-1", kind: "pro", category: "Plumbing", label: "Ali Raza · Plumbing, online", x: 43, y: 49, href: "/admin/professionals" },
  { id: "pro-2", kind: "pro", category: "Electrical", label: "Imran Shah · Electrical, online", x: 32, y: 77, href: "/admin/professionals" },
  { id: "JOB-1179", kind: "alert", category: "AC", label: "JOB-1179 · AC Repair alert", x: 90, y: 72, href: "/admin/live-map/incident" },
];

export const mapLegend = [
  { label: "Active jobs", value: "46", kind: "job" as PinKind },
  { label: "Online professionals", value: "38", kind: "pro" as PinKind },
  { label: "Unassigned", value: "4", kind: "unassigned" as PinKind },
];

export const liveAlerts = [
  { title: "JOB-1179 · AC Repair", text: "Customer unreachable 14 min", meta: "Alert", tone: "red" as Tone, href: "/admin/live-map/incident" },
];

// ---- incident (A-37) ----

export const incident = { id: "INC-077", title: "Customer unreachable during job", jobId: "JOB-1179", severity: "High", owner: "Hamza R." };

export const incidentActions = [
  { title: "Alert raised", meta: "14 min ago", tone: "red" as Tone },
  { title: "Support called customer", meta: "9 min ago", tone: "amber" as Tone },
  { title: "Resolve or escalate", text: "Next step", tone: "blue" as Tone },
];

// ---- disputes (A-12, A-38, A-39) ----

export type Dispute = {
  id: string;
  jobId: string;
  raisedBy: "Customer" | "Professional";
  reason: string;
  age: string;
  status: "Open" | "Escalated" | "Resolved";
  claim: string;
  reply: string;
  evidence: string;
  decision: string;
  total: number;
  suggested: number;
};

export const disputeStatusTone: Record<Dispute["status"], Tone> = { Open: "amber", Escalated: "red", Resolved: "green" };

export const disputes: Dispute[] = [
  {
    id: "DSP-311",
    jobId: "JOB-1179",
    raisedBy: "Customer",
    reason: "Work not completed",
    age: "2 d",
    status: "Open",
    claim: "Work not completed",
    reply: "Finished on site",
    evidence: "Today",
    decision: "Pending",
    total: 3400,
    suggested: 1200,
  },
  {
    id: "DSP-309",
    jobId: "JOB-1166",
    raisedBy: "Professional",
    reason: "Payment withheld",
    age: "4 d",
    status: "Escalated",
    claim: "Paid only half in cash",
    reply: "Payment withheld",
    evidence: "Yesterday",
    decision: "Escalated",
    total: 2600,
    suggested: 0,
  },
  {
    id: "DSP-305",
    jobId: "JOB-1150",
    raisedBy: "Customer",
    reason: "Overcharged",
    age: "6 d",
    status: "Resolved",
    claim: "Overcharged",
    reply: "Extra gas refill was approved",
    evidence: "Dec 06",
    decision: "Partial refund",
    total: 4100,
    suggested: 800,
  },
];

export function getDispute(id: string) {
  return disputes.find((d) => d.id === id);
}

export const disputeStats = [
  { label: "Open disputes", value: "7", note: "2 over SLA", tone: "red" as Tone, icon: "alert" as const },
  { label: "Avg resolution", value: "2.4 d", note: "-0.3 d", tone: "green" as Tone, icon: "chart" as const },
  { label: "Refunds this week", value: "Rs 18K", tone: "blue" as Tone, icon: "wallet" as const },
];

export const disputeActivity = [
  { title: "Payment captured", text: "Card or wallet", meta: "2 min ago" },
  { title: "Ledger entry added", text: "Recorded by the system", meta: "18 min ago" },
  { title: "Review completed", text: "By finance staff", meta: "1 h ago" },
  { title: "Export generated", text: "CSV for this view", meta: "3 h ago" },
];

export const outcomes = [
  { value: "Refund full amount", text: "Return the whole payment" },
  { value: "Partial refund", text: "Return part of the payment" },
  { value: "Reject dispute", text: "No refund" },
];

export function rupees(value: number) {
  return `Rs ${value.toLocaleString("en-US")}`;
}
