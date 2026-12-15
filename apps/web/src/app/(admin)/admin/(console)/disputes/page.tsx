"use client";

import Link from "next/link";
import { PageHeader, StatCard, Card, DataTable, Pill, RowLink, EmptyState } from "@/components/admin/ui";
import { useAdminData, rupees, timeAgo, label } from "@/lib/admin-api";
import { disputeTone, isOpenDispute, type ApiDispute, type ApiRefund } from "@/data/admin-money";
import RecordsRow from "../jobs/_components/RecordsRow";

const DAY = 24 * 3600 * 1000;

// how old a record is, in ms
function age(iso: string) {
  return Date.now() - new Date(iso).getTime();
}

// A-12 Disputes
export default function DisputesPage() {
  // all disputes, so the stats can use the resolved ones too
  const { data, error, loading } = useAdminData<{ items: ApiDispute[] }>("/admin/disputes", ["dispute.", "payment.", "job."]);
  const refunds = useAdminData<{ items: ApiRefund[] }>("/admin/refunds", ["dispute.", "payment."]);

  const all = data?.items ?? [];
  const open = all.filter((d) => isOpenDispute(d.status));
  const overTwoDays = open.filter((d) => age(d.created_at) > 2 * DAY).length;

  const resolved = all.filter((d) => d.resolved_at);
  const avgDays = resolved.length
    ? resolved.reduce((sum, d) => sum + (new Date(d.resolved_at!).getTime() - new Date(d.created_at).getTime()), 0) / resolved.length / 86400000
    : null;

  const refundedThisWeek = (refunds.data?.items ?? [])
    .filter((r) => r.status !== "REJECTED" && age(r.created_at) < 7 * DAY)
    .reduce((sum, r) => sum + r.amount, 0);

  return (
    <>
      <PageHeader title="Disputes" text="Open disputes and their age" />

      <div className="mb-4 grid gap-3 sm:grid-cols-3">
        <StatCard label="Open disputes" value={String(open.length)} note={`${overTwoDays} older than 2 days`} tone="red" icon="alert" />
        <StatCard label="Avg resolution" value={avgDays == null ? "-" : `${avgDays.toFixed(1)} d`} note={`${resolved.length} resolved`} tone="green" icon="chart" />
        <StatCard label="Refunds this week" value={rupees(refundedThisWeek)} tone="blue" icon="wallet" />
      </div>

      <Card>
        {loading ? (
          <p className="py-10 text-center text-[13.5px] text-muted">Loading disputes...</p>
        ) : error ? (
          <EmptyState title="Could not load disputes" text={error.message} />
        ) : (
          <DataTable
            rows={open}
            rowKey={(d) => d.id}
            emptyTitle="No open disputes"
            empty="New disputes from customers or professionals show up here."
            columns={[
              { label: "Dispute", cell: (d) => <RowLink href={`/admin/disputes/${d.id}`}>{d.code}</RowLink> },
              {
                label: "Job",
                cell: (d) => (
                  <Link href={`/admin/jobs/${d.job_id}`} className="hover:text-brand-ink hover:underline">
                    {d.job_code}
                  </Link>
                ),
              },
              { label: "Raised by", cell: (d) => (d.opened_by_role === "pro" ? "Professional" : "Customer") },
              { label: "Reason", cell: (d) => d.reason },
              { label: "Age", cell: (d) => timeAgo(d.created_at) },
              { label: "Status", cell: (d) => <Pill tone={disputeTone(d.status)}>{label(d.status)}</Pill> },
            ]}
          />
        )}
      </Card>

      <RecordsRow
        activity={all.slice(0, 4).map((d) => ({
          title: `${d.code} ${label(d.status).toLowerCase()}`,
          text: d.reason,
          meta: timeAgo(d.resolved_at ?? d.created_at),
          href: `/admin/disputes/${d.id}`,
        }))}
        related={[
          { title: "Jobs", text: "Open the job records", meta: "View", href: "/admin/jobs" },
          { title: "Customers", text: "Open the customer profiles", meta: "View", href: "/admin/customers" },
          { title: "Professionals", text: "Open the professional profiles", meta: "View", href: "/admin/professionals" },
          { title: "Refunds", text: "Open the refund queue", meta: "Open", href: "/admin/payments/refunds" },
        ]}
      />
    </>
  );
}
