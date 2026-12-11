import { PageHeader, Card, KeyValues, ActivityList } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import Step from "../_components/Step";
import { refund, rupees, paymentActivity, paymentLinks } from "@/data/admin-money";

// A-44 Refund & ledger reversal
export default function RefundPage() {
  return (
    <>
      <PageHeader
        title={`Refund ${refund.id}`}
        text={`Reverse payment on ${refund.job}`}
        back={{ href: "/admin/payments", label: "Payments" }}
        actions={
          <>
            <ConfirmAction label="Cancel" title={`Cancel refund ${refund.id}`} done="Refund cancelled" confirmLabel="Cancel refund" />
            <ConfirmAction
              label="Process refund"
              variant="primary"
              title={`Process refund ${refund.id}`}
              text={`${rupees(refund.amount)} goes back to the customer's ${refund.method.toLowerCase()} and the ledger entries are reversed. This is recorded in the audit log.`}
              done="Refund processed"
              confirmLabel="Process refund"
            />
          </>
        }
      />

      <div className="mb-4 grid items-start gap-4 lg:grid-cols-2">
        <Card title="Refund">
          <KeyValues
            items={[
              { label: "Original", value: rupees(refund.original) },
              { label: "Refund", value: rupees(refund.amount) },
              { label: "Method", value: refund.method },
              { label: "Approved by", value: refund.approvedBy },
            ]}
          />
        </Card>

        <div id="steps" className="scroll-mt-6">
          <Card title="Steps">
            <ol className="flex flex-col gap-4">
              <Step title="Approved" time={refund.approvedAt} state="done" />
              <Step title="Ledger reversed" state="current" />
              <Step title="Customer notified" state="waiting" />
            </ol>
          </Card>
        </div>
      </div>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={paymentActivity} />
        </Card>
        <Card title="Related records">
          <ActivityList items={paymentLinks(refund.job, refund.customerId, "#steps")} />
        </Card>
      </div>
    </>
  );
}
