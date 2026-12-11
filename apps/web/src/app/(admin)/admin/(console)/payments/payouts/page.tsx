import { PageHeader, Card, DataTable, Pill, RowLink, InfoNote, ActivityList } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { payoutBatch, commissionRate, rupees, paymentActivity, paymentLinks } from "@/data/admin-money";

// A-43 Payout batch preparation & release
export default function PayoutsPage() {
  const batch = payoutBatch;

  return (
    <>
      <PageHeader
        title={`Payout Batch ${batch.id}`}
        text={`${batch.pros} professionals · ${rupees(batch.total)}`}
        back={{ href: "/admin/payments", label: "Payments" }}
        actions={
          <>
            <ConfirmAction label="Hold" title={`Hold batch ${batch.id}`} done="Payout batch put on hold" />
            <ConfirmAction
              label="Release batch"
              icon="wallet"
              variant="primary"
              title={`Release batch ${batch.id}`}
              text={`${batch.pros} professionals will be paid ${rupees(batch.total)} in total. Pros on hold are skipped. This is recorded in the audit log.`}
              done="Payout batch released"
              confirmLabel="Release"
            />
          </>
        }
      />

      <Card className="mb-4">
        <DataTable
          rows={batch.lines}
          rowKey={(p) => p.id}
          columns={[
            { label: "Professional", cell: (p) => <RowLink href={`/admin/professionals/${p.id}`}>{p.pro}</RowLink> },
            { label: "Jobs", cell: (p) => p.jobs },
            { label: "Gross", cell: (p) => rupees(p.gross) },
            { label: "Commission", cell: (p) => rupees(Math.round(p.gross * commissionRate)) },
            { label: "Net", cell: (p) => rupees(p.gross - Math.round(p.gross * commissionRate)) },
            { label: "Status", cell: (p) => (p.onHold ? <Pill tone="amber">On hold</Pill> : <Pill tone="green">Ready</Pill>) },
          ]}
        />
      </Card>

      <div className="mb-4">
        <InfoNote tone="amber">Proposed: 10% commission, weekly payout every Friday. To be confirmed by the team.</InfoNote>
      </div>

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
