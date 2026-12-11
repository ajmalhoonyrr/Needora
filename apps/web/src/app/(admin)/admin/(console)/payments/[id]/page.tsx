import { notFound } from "next/navigation";
import { PageHeader, Card, Pill, RowLink, KeyValues, ActivityList, InfoNote } from "@/components/admin/ui";
import { ConfirmAction, ToastButton } from "@/components/admin/interactive";
import Step from "../_components/Step";
import { transactions, getTransaction, txnStatusTone, rupees, jobHref, paymentActivity, paymentLinks } from "@/data/admin-money";

export const instant = false;

export function generateStaticParams() {
  return transactions.map((t) => ({ id: t.id }));
}

// A-42 Payment transaction & ledger reconciliation
export default async function TransactionPage(props: PageProps<"/admin/payments/[id]">) {
  const { id } = await props.params;
  const txn = getTransaction(id);
  if (!txn) notFound();

  const { ledger } = txn;
  const reconciled = Boolean(ledger.reconciled);

  return (
    <>
      <PageHeader
        title={txn.id}
        text={txn.status === "Failed" ? "Failed online payment" : `${txn.method} payment · reconciled`}
        back={{ href: "/admin/payments", label: "Payments" }}
        actions={
          !reconciled && (
            <>
              {!ledger.callback && <ToastButton label="Retry callback" message="Callback retry sent to the gateway" />}
              <ConfirmAction label="Mark reconciled" icon="shield" variant="primary" title={`Mark ${txn.id} as reconciled`} done="Transaction marked as reconciled" />
            </>
          )
        }
      />

      <div className="mb-4 grid items-start gap-4 lg:grid-cols-2">
        <div className="flex flex-col gap-4">
          <Card title="Transaction">
            <KeyValues
              items={[
                { label: "Job", value: <RowLink href={jobHref(txn.job)}>{txn.job}</RowLink> },
                { label: "Method", value: txn.method },
                { label: "Amount", value: rupees(txn.amount) },
                { label: "Gateway code", value: <Pill tone={txnStatusTone[txn.status]}>{txn.gateway}</Pill> },
              ]}
            />
          </Card>
          {txn.status === "Failed" && <InfoNote tone="amber">Gateway response was not received. Check reconciliation.</InfoNote>}
        </div>

        <div id="ledger" className="scroll-mt-6">
          <Card title="Ledger">
            <ol className="flex flex-col gap-4">
              <Step title="Payment started" time={ledger.started} state="done" />
              <Step title="Gateway callback" time={ledger.callback ?? "Not received"} state={ledger.callback ? "done" : "current"} />
              <Step title="Reconciled" time={ledger.reconciled} state={reconciled ? "done" : ledger.callback ? "current" : "waiting"} />
            </ol>
          </Card>
        </div>
      </div>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={paymentActivity} />
        </Card>
        <Card title="Related records">
          <ActivityList items={paymentLinks(txn.job, txn.customerId, "#ledger")} />
        </Card>
      </div>
    </>
  );
}
