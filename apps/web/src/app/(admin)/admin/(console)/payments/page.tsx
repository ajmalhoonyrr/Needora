import { PageHeader, ButtonLink, Card, DataTable, Pill, RowLink, StatCard, ActivityList } from "@/components/admin/ui";
import { transactions, txnStatusTone, rupees, paymentActivity, paymentLinks } from "@/data/admin-money";

// A-14 Payments & Payouts
export default function PaymentsPage() {
  return (
    <>
      <PageHeader
        title="Payments & Payouts"
        text="Transactions, payouts and ledger"
        actions={
          <ButtonLink href="/admin/payments/payouts" variant="primary" icon="wallet">
            Create payout batch
          </ButtonLink>
        }
      />

      <div className="mb-4 grid gap-3 sm:grid-cols-3">
        <StatCard label="Collected today" value="Rs 412K" note="+8%" icon="wallet" tone="green" />
        <StatCard label="Pending payouts" value="Rs 186K" note="12 pros" icon="bell" tone="amber" href="/admin/payments/payouts" />
        <StatCard label="Failed callbacks" value="3" note="retry needed" icon="alert" tone="red" href="/admin/payments/TXN-9018" />
      </div>

      <Card className="mb-4">
        <DataTable
          rows={transactions}
          rowKey={(t) => t.id}
          columns={[
            { label: "Transaction", cell: (t) => <RowLink href={`/admin/payments/${t.id}`}>{t.id}</RowLink> },
            { label: "Job", cell: (t) => t.job },
            { label: "Method", cell: (t) => (t.method === "Cash" ? "Cash" : "Online") },
            { label: "Amount", cell: (t) => rupees(t.amount) },
            { label: "Date", cell: (t) => t.date },
            { label: "Status", cell: (t) => <Pill tone={txnStatusTone[t.status]}>{t.status}</Pill> },
          ]}
        />
      </Card>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={paymentActivity} />
        </Card>
        <Card title="Related records">
          <ActivityList items={paymentLinks("JOB-1182", "CUS-0412", "/admin/payments/TXN-9021#ledger")} />
        </Card>
      </div>
    </>
  );
}
