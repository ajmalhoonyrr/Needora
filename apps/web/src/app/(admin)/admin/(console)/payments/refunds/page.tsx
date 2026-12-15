"use client";

import { useState } from "react";
import { PageHeader, Card, KeyValues, ActivityList, DataTable, Pill, EmptyState, buttonClass } from "@/components/admin/ui";
import Step from "../_components/Step";
import ReasonButton from "../_components/ReasonButton";
import { api, useAdminData, rupees, shortDate, timeAgo, label } from "@/lib/admin-api";
import { moneyStatusTone, paymentLinks, type ApiPayment, type ApiRefund } from "@/data/admin-money";

type PaymentDetail = ApiPayment & { events: { event_type: string; note: string | null; created_at: string }[] };

const LIVE = ["payment.", "dispute."];

// A-44 Refund & ledger reversal
export default function RefundPage() {
  const { data, error, loading, reload } = useAdminData<{ items: ApiRefund[] }>("/admin/refunds", LIVE);
  const [selectedId, setSelectedId] = useState<string | null>(null);

  const rows = data?.items ?? [];
  // open the clicked refund, otherwise the first one still waiting
  const refund = rows.find((r) => r.id === selectedId) ?? rows.find((r) => r.status === "PENDING" || r.status === "APPROVED") ?? rows[0];
  const payment = useAdminData<PaymentDetail>(refund ? `/admin/payments/${refund.payment_id}` : null, LIVE);
  const pay = payment.data && payment.data.id === refund?.payment_id ? payment.data : null;

  if (loading) return <p className="py-10 text-center text-[13.5px] text-muted">Loading refunds...</p>;
  if (error) return <EmptyState title="Could not load refunds" text={error.message} />;
  if (!refund) {
    return (
      <>
        <PageHeader title="Refunds" text="Refunds come from dispute decisions" back={{ href: "/admin/payments", label: "Payments" }} />
        <Card>
          <EmptyState title="No refunds" text="When a dispute decision includes a refund it shows up here." />
        </Card>
      </>
    );
  }

  async function decide(status: "APPROVED" | "REJECTED" | "PAID", reason: string) {
    await api(`/admin/refunds/${refund.id}/decision`, { body: { status, reason } });
    reload();
    payment.reload();
    if (status === "PAID") return "Refund marked as paid";
    return status === "APPROVED" ? "Refund approved" : "Refund cancelled";
  }

  // time of the last payment event of this kind, e.g. refund_approved
  function eventTime(type: string) {
    const e = pay?.events.filter((ev) => ev.event_type === type).pop();
    return e ? shortDate(e.created_at) : undefined;
  }

  const status = refund.status;
  const open = status === "PENDING" || status === "APPROVED";

  return (
    <>
      <PageHeader
        title={`Refund ${refund.code}`}
        text={pay ? `Reverse payment on ${pay.job_code}` : "Reverse payment"}
        back={{ href: "/admin/payments", label: "Payments" }}
        actions={
          open && (
            <>
              <ReasonButton label="Cancel" title={`Cancel refund ${refund.code}`} confirmLabel="Cancel refund" onConfirm={(r) => decide("REJECTED", r)} />
              {status === "PENDING" ? (
                <ReasonButton
                  label="Approve refund"
                  variant="primary"
                  title={`Approve refund ${refund.code}`}
                  text={`${rupees(refund.amount)} will be returned to the customer. This is recorded in the audit log.`}
                  confirmLabel="Approve"
                  onConfirm={(r) => decide("APPROVED", r)}
                />
              ) : (
                <ReasonButton
                  label="Mark paid"
                  variant="primary"
                  title={`Mark refund ${refund.code} as paid`}
                  text={`Confirm that ${rupees(refund.amount)} cash was handed back to the customer. This is recorded in the audit log.`}
                  confirmLabel="Mark paid"
                  onConfirm={(r) => decide("PAID", r)}
                />
              )}
            </>
          )
        }
      />

      <div className="mb-4 grid items-start gap-4 lg:grid-cols-2">
        <Card title="Refund">
          <KeyValues
            items={[
              { label: "Original", value: pay ? rupees(pay.amount) : "-" },
              { label: "Refund", value: rupees(refund.amount) },
              { label: "Method", value: pay ? (pay.method === "CASH" ? "Cash (handed back by the team)" : label(pay.method)) : "-" },
              { label: "Reason", value: refund.reason },
              { label: "Status", value: <Pill tone={moneyStatusTone(status)}>{label(status)}</Pill> },
            ]}
          />
        </Card>

        <div id="steps" className="scroll-mt-6">
          <Card title="Steps">
            <ol className="flex flex-col gap-4">
              <Step title="Requested" time={shortDate(refund.created_at)} state="done" />
              {status === "REJECTED" ? (
                <Step title="Cancelled" time={eventTime("refund_rejected")} state="done" />
              ) : (
                <>
                  <Step title="Approved" time={eventTime("refund_approved")} state={status === "PENDING" ? "current" : "done"} />
                  <Step title="Paid to customer" time={eventTime("refund_paid")} state={status === "PAID" ? "done" : status === "APPROVED" ? "current" : "waiting"} />
                </>
              )}
            </ol>
          </Card>
        </div>
      </div>

      <Card title="All refunds" className="mb-4">
        <DataTable
          rows={rows}
          rowKey={(r) => r.id}
          columns={[
            { label: "Refund", cell: (r) => <span className="font-semibold text-ink">{r.code}</span> },
            { label: "Amount", cell: (r) => rupees(r.amount) },
            { label: "Reason", cell: (r) => r.reason },
            { label: "Date", cell: (r) => shortDate(r.created_at) },
            { label: "Status", cell: (r) => <Pill tone={moneyStatusTone(r.status)}>{label(r.status)}</Pill> },
            {
              label: "Open",
              cell: (r) =>
                r.id === refund.id ? (
                  <span className="text-[12.5px] text-muted">Showing</span>
                ) : (
                  <button type="button" onClick={() => setSelectedId(r.id)} className={buttonClass("ghost", true)}>
                    Open
                  </button>
                ),
            },
          ]}
        />
      </Card>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList
            items={rows.slice(0, 4).map((r) => ({
              title: `${r.code} ${label(r.status).toLowerCase()}`,
              text: rupees(r.amount),
              meta: timeAgo(r.created_at),
            }))}
          />
        </Card>
        <Card title="Related records">
          <ActivityList
            items={paymentLinks(pay?.job_id ?? null, pay?.customer_id ?? null, pay?.professional_id ?? null, `/admin/payments/${refund.payment_id}#ledger`)}
          />
        </Card>
      </div>
    </>
  );
}
