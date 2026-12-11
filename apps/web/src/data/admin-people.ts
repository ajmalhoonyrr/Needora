import type { Tone } from "./admin";

// Customers, professionals and verification. Demo records until the admin API is live.

export type Customer = {
  id: string;
  name: string;
  phone: string;
  city: string;
  jobs: number;
  spent: string;
  disputes: number;
  joined: string;
  status: "Active" | "Suspended" | "New";
};

export const customerStatusTone: Record<Customer["status"], Tone> = { Active: "green", Suspended: "red", New: "blue" };

export const customers: Customer[] = [
  { id: "CUS-0412", name: "Sana Malik", phone: "+92 300 1112233", city: "Sahiwal", jobs: 14, spent: "Rs 31,200", disputes: 1, joined: "Mar 2026", status: "Active" },
  { id: "CUS-0418", name: "Ahmed Khan", phone: "+92 301 4445566", city: "Sahiwal", jobs: 6, spent: "Rs 12,450", disputes: 0, joined: "Apr 2026", status: "Active" },
  { id: "CUS-0431", name: "Usman Tariq", phone: "+92 302 7778899", city: "Okara", jobs: 2, spent: "Rs 3,900", disputes: 2, joined: "May 2026", status: "Suspended" },
  { id: "CUS-0447", name: "Hina Raza", phone: "+92 303 1230987", city: "Sahiwal", jobs: 9, spent: "Rs 18,700", disputes: 0, joined: "Jun 2026", status: "Active" },
  { id: "CUS-0452", name: "Bilal Ahmed", phone: "+92 304 5554433", city: "Pakpattan", jobs: 1, spent: "Rs 1,650", disputes: 0, joined: "Jul 2026", status: "New" },
];

export function getCustomer(id: string) {
  return customers.find((c) => c.id === id);
}

export const customerJobs = [
  { id: "JOB-1182", category: "Plumbing", amount: "Rs 1,650", date: "Today", status: "In progress", tone: "blue" as Tone },
  { id: "JOB-1140", category: "Electrical", amount: "Rs 2,400", date: "Nov 20", status: "Completed", tone: "green" as Tone },
  { id: "JOB-1098", category: "AC repair", amount: "Rs 4,800", date: "Oct 02", status: "Completed", tone: "green" as Tone },
];

export const customerActivity = [
  { title: "Profile viewed", text: "By support agent", meta: "2 min ago" },
  { title: "Address verified", text: "Customer confirmed location", meta: "18 min ago" },
  { title: "Note added", text: "Repeat-complaint check", meta: "1 h ago" },
  { title: "Data export", text: "CSV for audit", meta: "3 h ago" },
];
