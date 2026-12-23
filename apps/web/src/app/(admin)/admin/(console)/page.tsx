"use client";

import Link from "next/link";
import { PageHeader, ButtonLink, StatCard, StatGrid, Card, CardLink, ProgressRow, DataTable, Pill, RowLink, InfoNote } from "@/components/admin/ui";
import { useAdminData, rupees, timeAgo, label } from "@/lib/admin-api";
import type { Dashboard, Tone } from "@/data/admin";
import { jobGroup, jobTone, type AdminJob } from "@/data/admin-jobs";
import AdminLoading from "./loading";

const statusRows: { label: string; tone: Tone }[] = [
  { label: "Completed", tone: "green" },
  { label: "In progress", tone: "blue" },
  { label: "Open", tone: "amber" },
  { label: "Disputed", tone: "red" },
  { label: "Cancelled", tone: "red" },
];

// A-02 Operations dashboard
export default function DashboardPage() {
  const stats = useAdminData<Dashboard>("/admin/dashboard", ["job.", "verification.", "dispute.", "payment."]);
  const recent = useAdminData<{ items: AdminJob[] }>("/admin/jobs?limit=100", ["job."]);

  if (stats.loading || recent.loading) return <AdminLoading />;
  if (!stats.data || !recent.data) return <InfoNote tone="red">{(stats.error ?? recent.error)?.message}</InfoNote>;

  const d = stats.data;
  const jobs = recent.data.items;

  const kpis = [
    { label: "Open requests", value: String(d.unassigned_requests), note: `${d.requests_today} new today`, tone: "blue" as Tone, icon: "bell" as const, href: "/admin/jobs" },
    { label: "Active jobs", value: String(d.active_bookings), note: `${d.open_disputes} open ${d.open_disputes === 1 ? "dispute" : "disputes"}`, tone: "amber" as Tone, icon: "wrench" as const, href: "/admin/jobs" },
    { label: "Pending verifications", value: String(d.pending_verification), note: "Waiting for review", tone: "red" as Tone, icon: "shield" as const, href: "/admin/verification" },
    { label: "Revenue this week", value: rupees(d.revenue_week), note: `Fees ${rupees(d.platform_fees_week)}`, tone: "green" as Tone, icon: "wallet" as const, href: "/admin/payments" },
  ];

  const week = d.jobs_per_day.map((row) => ({
    day: new Date(`${row.date}T00:00`).toLocaleDateString("en-US", { weekday: "short" }),
    count: row.jobs,
  }));
  const max = Math.max(1, ...week.map((w) => w.count));
  const busiest = week.find((w) => w.count === max)?.day;

  // share of the last 100 jobs in each status group
  const percent = (group: string) => (jobs.length ? Math.round((jobs.filter((j) => jobGroup(j.status) === group).length / jobs.length) * 100) : 0);

  return (
    <>
      <PageHeader
        title="Operations Dashboard"
        text="Live view of Needora today"
        actions={
          <>
            <ButtonLink href="/admin/analytics/export" icon="download">
              Export
            </ButtonLink>
            <ButtonLink href="/admin/content/broadcast" variant="primary" icon="megaphone">
              New broadcast
            </ButtonLink>
          </>
        }
      />

      {(d.open_tickets > 0 || d.new_website_leads > 0) && (
        <Link href="/admin/support" className="mb-4 block rounded-xl bg-brand-soft px-4 py-3 text-[13.5px] font-medium text-brand-ink hover:underline">
          Waiting in Support: {d.open_tickets} open {d.open_tickets === 1 ? "ticket" : "tickets"} and {d.new_website_leads} new website {d.new_website_leads === 1 ? "message" : "messages"}
        </Link>
      )}

      <StatGrid>
        {kpis.map((kpi) => (
          <StatCard key={kpi.label} {...kpi} />
        ))}
      </StatGrid>

      <div className="mb-4 grid gap-4 xl:grid-cols-[minmax(0,1fr)_389px]">
        <Card title="Requests this week" action={<span className="text-[12px] font-medium text-brand-ink">Last 7 days</span>}>
          <ul className="flex h-[200px] items-end justify-between gap-2" aria-label="Requests per day">
            {week.map((w) => (
              <li key={w.day} className="group flex flex-1 flex-col items-center gap-1.5">
                {/* the count shows on hover, and is always read out by screen readers */}
                <span className="text-[11px] font-semibold text-ink opacity-0 transition group-hover:opacity-100">{w.count}</span>
                <span
                  aria-label={`${w.day}: ${w.count} requests`}
                  className={`w-full max-w-[26px] rounded-[7px] ${w.day === busiest && w.count > 0 ? "bg-[linear-gradient(180deg,#0a8fe0,#0062f0)]" : "bg-[#d5e4fa] group-hover:bg-[#b9d2f7]"}`}
                  style={{ height: `${Math.max(4, (w.count / max) * 150)}px` }}
                />
                <span className="text-[10.5px] font-medium text-muted">{w.day}</span>
              </li>
            ))}
          </ul>
        </Card>

        <Card title="Jobs by status">
          <div className="flex flex-col gap-3.5">
            {statusRows.map((s) => (
              <ProgressRow key={s.label} label={s.label} percent={percent(s.label)} tone={s.tone} />
            ))}
          </div>
        </Card>
      </div>

      <Card title="Latest requests" action={<CardLink href="/admin/jobs">View all</CardLink>}>
        <DataTable
          rows={jobs.slice(0, 5)}
          rowKey={(r) => r.id}
          empty="No requests yet."
          columns={[
            { label: "Request", cell: (r) => <RowLink href={`/admin/jobs/${r.id}`}>{r.code}</RowLink> },
            { label: "Customer", cell: (r) => r.customer.name ?? "-" },
            { label: "Category", cell: (r) => r.category.name },
            { label: "Status", cell: (r) => <Pill tone={jobTone(r.status)}>{label(r.status)}</Pill> },
            { label: "Updated", cell: (r) => timeAgo(r.updated_at) },
          ]}
        />
      </Card>
    </>
  );
}
