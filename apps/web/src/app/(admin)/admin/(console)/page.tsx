import { PageHeader, ButtonLink, StatCard, StatGrid, Card, CardLink, ProgressRow, DataTable, Pill, RowLink } from "@/components/admin/ui";
import { kpis, weeklyRequests, jobsByStatus, latestRequests } from "@/data/admin";

// A-02 Operations dashboard
export default function DashboardPage() {
  const max = Math.max(...weeklyRequests.map((d) => d.count));
  const busiest = weeklyRequests.find((d) => d.count === max)?.day;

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

      <StatGrid>
        {kpis.map((kpi) => (
          <StatCard key={kpi.label} {...kpi} />
        ))}
      </StatGrid>

      <div className="mb-4 grid gap-4 xl:grid-cols-[minmax(0,1fr)_389px]">
        <Card title="Requests this week" action={<span className="text-[12px] font-medium text-brand-ink">Last 7 days</span>}>
          <ul className="flex h-[200px] items-end justify-between gap-2" aria-label="Requests per day">
            {weeklyRequests.map((d) => (
              <li key={d.day} className="group flex flex-1 flex-col items-center gap-1.5">
                {/* the count shows on hover, and is always read out by screen readers */}
                <span className="text-[11px] font-semibold text-ink opacity-0 transition group-hover:opacity-100">{d.count}</span>
                <span
                  aria-label={`${d.day}: ${d.count} requests`}
                  className={`w-full max-w-[26px] rounded-[7px] ${d.day === busiest ? "bg-[linear-gradient(180deg,#0a8fe0,#0062f0)]" : "bg-[#d5e4fa] group-hover:bg-[#b9d2f7]"}`}
                  style={{ height: `${(d.count / max) * 150}px` }}
                />
                <span className="text-[10.5px] font-medium text-muted">{d.day}</span>
              </li>
            ))}
          </ul>
        </Card>

        <Card title="Jobs by status">
          <div className="flex flex-col gap-3.5">
            {jobsByStatus.map((s) => (
              <ProgressRow key={s.label} label={s.label} percent={s.percent} tone={s.tone} />
            ))}
          </div>
        </Card>
      </div>

      <Card title="Latest requests" action={<CardLink href="/admin/ai">View all</CardLink>}>
        <DataTable
          rows={latestRequests}
          rowKey={(r) => r.id}
          columns={[
            { label: "Request", cell: (r) => <RowLink href={`/admin/ai/${r.id}`}>{r.id}</RowLink> },
            { label: "Customer", cell: (r) => r.customer },
            { label: "Category", cell: (r) => r.category },
            { label: "Status", cell: (r) => <Pill tone={r.tone}>{r.status}</Pill> },
            { label: "Updated", cell: (r) => r.updated },
          ]}
        />
      </Card>
    </>
  );
}
