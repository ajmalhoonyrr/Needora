"use client";

import { PageHeader, ButtonLink, Card, DataTable, Pill, RowLink, StatCard, ActivityList, EmptyState } from "@/components/admin/ui";
import { useAdminData, rupees, shortDate, timeAgo, label } from "@/lib/admin-api";
import { moneyStatusTone, paymentLinks, type ApiPayment, type ApiPayout } from "@/data/admin-money";

const LIVE = ["payment.", "payout.", "job."];

// A-14 Payments & Payouts
export default function PaymentsPage() {
  const { data, error, loading } = useAdminData<{ items: ApiPayment[] }>("/admin/payments", LIVE);
  const payouts = useAdminData<{ items: ApiPayout[] }>("/admin/payouts?status=REQUESTED", LIVE);

  const rows = data?.items ?? [];
  const today = new Date().toDateString();
  const collected = rows.filter(
    (p) => ["CASH_CONFIRMED", "PAID"].includes(p.status) && new Date(p.settled_at ?? p.created_at).toDateString() === today,
  );
  const cashDue = rows.filter((p) => p.status === "CASH_DUE").length;
  const pending = payouts.data?.items ?? [];
  const pendingPros = new Set(pending.map((p) => p.professional_id)).size;
  const first = rows[0];

  return (
    <>
      <PageHeader
        title="Payments & Payouts"
        text="Transactions, payouts and ledger"
        actions={
          <ButtonLink href="/admin/payments/payouts" variant="primary" icon="wallet">
            Review payouts
          </ButtonLink>
        }
      />

      <div className="mb-4 grid gap-3 sm:grid-cols-3">
        <StatCard
          label="Collected today"
          value={rupees(collected.reduce((sum, p) => sum + p.amount, 0))}
          note={`${collected.length} payments`}
          icon="wallet"
          tone="green"
        />
        <StatCard
          label="Pending payouts"
          value={rupees(pending.reduce((sum, p) => sum + p.amount, 0))}
          note={`${pendingPros} pros`}
          icon="bell"
          tone="amber"
          href="/admin/payments/payouts"
        />
        <StatCard label="Cash due" value={String(cashDue)} note="waiting for cash confirmation" icon="alert" tone="red" />
      </div>

      <Card className="mb-4">
        {loading ? (
          <p className="py-10 text-center text-[13.5px] text-muted">Loading payments...</p>
        ) : error ? (
          <EmptyState title="Could not load payments" text={error.message} />
        ) : (
          <DataTable
            rows={rows}
            rowKey={(t) => t.id}
            emptyTitle="No payments yet"
            empty="Payments show up here when a job is completed."
            columns={[
              { label: "Transaction", cell: (t) => <RowLink href={`/admin/payments/${t.id}`}>{t.code}</RowLink> },
              { label: "Job", cell: (t) => t.job_code },
              { label: "Method", cell: (t) => (t.method === "CASH" ? "Cash" : t.test_mode ? <Pill tone="amber">Online (test)</Pill> : "Online") },
              { label: "Amount", cell: (t) => rupees(t.amount) },
              { label: "Date", cell: (t) => shortDate(t.created_at) },
              { label: "Status", cell: (t) => <Pill tone={moneyStatusTone(t.status)}>{label(t.status)}</Pill> },
            ]}
          />
        )}
      </Card>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList
            items={rows.slice(0, 4).map((p) => ({
              title: `${p.code} ${label(p.status).toLowerCase()}`,
              text: p.job_title,
              meta: timeAgo(p.created_at),
              href: `/admin/payments/${p.id}`,
            }))}
          />
        </Card>
        <Card title="Related records">
          <ActivityList
            items={paymentLinks(
              first?.job_id ?? null,
              first?.customer_id ?? null,
              first?.professional_id ?? null,
              first ? `/admin/payments/${first.id}#ledger` : "/admin/payments",
            )}
          />
        </Card>
      </div>
    </>
  );
}
