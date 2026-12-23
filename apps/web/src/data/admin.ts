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
  { label: "Support", href: "/admin/support", icon: "chat" },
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

// Colours for status pills and small trend lines (text shades pass WCAG AA on their tint).
export const tones = {
  blue: { pill: "bg-brand-soft text-brand-ink", text: "text-brand-ink", bar: "bg-brand", icon: "bg-brand-soft text-brand" },
  amber: { pill: "bg-[#fff4dc] text-[#985c00]", text: "text-[#985c00]", bar: "bg-[#e09000]", icon: "bg-[#fff4dc] text-[#c77a00]" },
  red: { pill: "bg-[#fdecec] text-[#b42318]", text: "text-[#b42318]", bar: "bg-[#dc3b3b]", icon: "bg-[#fdecec] text-[#dc3b3b]" },
  green: { pill: "bg-[#e8f7f0] text-[#027a50]", text: "text-[#027a50]", bar: "bg-[#019762]", icon: "bg-[#e8f7f0] text-[#019762]" },
};

export type Tone = keyof typeof tones;

// ---- dashboard (A-02), GET /api/v1/admin/dashboard ----

export type Dashboard = {
  requests_today: number;
  pending_verification: number;
  active_bookings: number;
  open_tickets: number;
  new_website_leads: number;
  unassigned_requests: number;
  open_disputes: number;
  revenue_week: number;
  platform_fees_week: number;
  category_usage: { category: string; jobs: number }[];
  jobs_per_day: { date: string; jobs: number }[];
};

// ---- platform settings (GET /api/v1/admin/settings) used by the matching screens ----

export type Setting = { key: string; value: unknown; default: unknown; updated_at: string | null };

export type MatchingWeights = { distance: number; trust: number; response: number; category: number };

export function settingValue<T>(items: Setting[] | undefined, key: string, fallback: T): T {
  const row = items?.find((s) => s.key === key);
  return row ? (row.value as T) : fallback;
}

export const matchingKeys = ["matching_weights", "matching_radius_km", "matching_max_offers"];

export const matchingLinks = [
  { title: "Live settings", text: "Current matching settings", href: "/admin/matching" },
  { title: "Simulation", text: "Check who a job would go to", href: "/admin/matching/simulate" },
  { title: "Service areas", text: "Where categories are live", href: "/admin/catalogue/areas" },
  { title: "Audit trail", text: "See every change", href: "/admin/staff" },
];
