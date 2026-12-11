import type { IconName } from "@/components/admin/AdminIcon";

// Sidebar order follows the Figma admin page (A-02 sidebar).
export const adminNav: { label: string; href: string; icon: IconName }[] = [
  { label: "Dashboard", href: "/admin", icon: "dashboard" },
  { label: "Customers", href: "/admin/customers", icon: "users" },
  { label: "Professionals", href: "/admin/professionals", icon: "wrench" },
  { label: "Verification", href: "/admin/verification", icon: "shield" },
  { label: "Catalogue", href: "/admin/catalogue", icon: "grid" },
  { label: "AI Operations", href: "/admin/ai", icon: "spark" },
  { label: "Jobs", href: "/admin/jobs", icon: "briefcase" },
  { label: "Live Map", href: "/admin/live-map", icon: "map" },
  { label: "Disputes", href: "/admin/disputes", icon: "alert" },
  { label: "Ratings & Trust", href: "/admin/ratings", icon: "star" },
  { label: "Payments", href: "/admin/payments", icon: "wallet" },
  { label: "Matching", href: "/admin/matching", icon: "shuffle" },
  { label: "Content", href: "/admin/content", icon: "file" },
  { label: "Analytics", href: "/admin/analytics", icon: "chart" },
  { label: "Staff & Audit", href: "/admin/staff", icon: "lock" },
  { label: "Settings", href: "/admin/settings", icon: "settings" },
];

// Signed-in staff member. Comes from the auth session once the backend is live.
export const staffUser = { name: "Ayesha Bilal", role: "Operations admin", initials: "AB" };

// Colours for status pills and small trend lines (text shades pass WCAG AA on their tint).
export const tones = {
  blue: { pill: "bg-brand-soft text-brand-ink", text: "text-brand-ink", bar: "bg-brand", icon: "bg-brand-soft text-brand" },
  amber: { pill: "bg-[#fff4dc] text-[#985c00]", text: "text-[#985c00]", bar: "bg-[#e09000]", icon: "bg-[#fff4dc] text-[#c77a00]" },
  red: { pill: "bg-[#fdecec] text-[#b42318]", text: "text-[#b42318]", bar: "bg-[#dc3b3b]", icon: "bg-[#fdecec] text-[#dc3b3b]" },
  green: { pill: "bg-[#e8f7f0] text-[#027a50]", text: "text-[#027a50]", bar: "bg-[#019762]", icon: "bg-[#e8f7f0] text-[#019762]" },
};

export type Tone = keyof typeof tones;

// ---- dashboard (A-02). Demo figures until GET /api/v1/admin/dashboard exists ----

export const kpis: { label: string; value: string; note: string; tone: Tone; icon: IconName; href: string }[] = [
  { label: "Open requests", value: "128", note: "+12 vs yesterday", tone: "blue", icon: "bell", href: "/admin/ai" },
  { label: "Active jobs", value: "46", note: "8 need attention", tone: "amber", icon: "wrench", href: "/admin/jobs" },
  { label: "Pending verifications", value: "19", note: "5 over 24h", tone: "red", icon: "shield", href: "/admin/verification" },
  { label: "Today's revenue", value: "Rs 412K", note: "+8.4%", tone: "green", icon: "wallet", href: "/admin/payments" },
];

export const weeklyRequests = [
  { day: "Mon", count: 82 },
  { day: "Tue", count: 112 },
  { day: "Wed", count: 101 },
  { day: "Thu", count: 131 },
  { day: "Fri", count: 150 },
  { day: "Sat", count: 120 },
  { day: "Sun", count: 95 },
];

export const jobsByStatus: { label: string; percent: number; tone: Tone }[] = [
  { label: "Completed", percent: 54, tone: "green" },
  { label: "In progress", percent: 28, tone: "blue" },
  { label: "Awaiting quote", percent: 12, tone: "amber" },
  { label: "Disputed", percent: 6, tone: "red" },
];

export const latestRequests: { id: string; customer: string; category: string; status: string; tone: Tone; updated: string }[] = [
  { id: "REQ-2041", customer: "Sana M.", category: "Plumbing", status: "In progress", tone: "blue", updated: "2 min ago" },
  { id: "REQ-2040", customer: "Ahmed K.", category: "Electrical", status: "Pending", tone: "amber", updated: "9 min ago" },
  { id: "REQ-2039", customer: "Usman T.", category: "AC repair", status: "Resolved", tone: "green", updated: "20 min ago" },
];
