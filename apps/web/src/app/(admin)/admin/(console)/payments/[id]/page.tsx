"use client";

import { useParams } from "next/navigation";
import { PageHeader, Card, Pill, RowLink, KeyValues, ActivityList, InfoNote, EmptyState, ButtonLink } from "@/components/admin/ui";
import Step from "../_components/Step";
import { useAdminData, rupees, shortDate, timeAgo, label } from "@/lib/admin-api";
import { moneyStatusTone, paymentLinks, type ApiPayment, type ApiRefund } from "@/data/admin-money";

type PaymentDetail = ApiPayment & {
  events: { event_type: string; note: string | null; created_at: string }[];
  refunds: ApiRefund[];
};

function when(iso: string | null) {
  return iso ? `${shortDate(iso)} ${new Date(iso).toLocaleTimeString("en-PK", { hour: "2-digit", minute: "2-digit" })}` : undefined;
}

// A-42 Payment transaction & ledger
export default function TransactionPage() {
  const { id } = useParams<{ id: string }>();
  const { data: txn, error, loading } = useAdminData<PaymentDetail>(`/admin/payments/${id}`, ["payment.", "job."]);

  if (loading) return <p className="py-10 text-center text-[13.5px] text-muted">Loading payment...</p>;
  if (error || !txn) return <EmptyState title="Could not load this payment" text={error?.message ?? "Payment not found."} />;

  const cash = txn.method === "CASH";
  // ledger steps in order; the first one without a time is the current one
  const steps = [
    { title: "Payment created", time: when(txn.created_at) },
    // online money comes through the gateway, nobody has to confirm it by hand
    ...(cash
      ? [
          { title: "Customer confirmed", time: when(txn.customer_confirmed_at) },
          { title: "Cash received by professional", time: when(txn.pro_confirmed_at) },
        ]
      : []),
    { title: cash ? "Settled" : "Paid online", time: when(txn.settled_at) },
  ];
  const current = steps.findIndex((s) => !s.time);
  const pendingRefund = txn.refunds.find((r) => r.status === "PENDING" || r.status === "APPROVED");

  return (
    <>
      <PageHeader
        title={txn.code}
        text={`${cash ? "Cash" : "Online"} payment · ${label(txn.status).toLowerCase()}`}
        back={{ href: "/admin/payments", label: "Payments" }}
        actions={
          pendingRefund && (
            <ButtonLink href="/admin/payments/refunds" variant="primary">
              Open refund
            </ButtonLink>
          )
        }
      />

      <div className="mb-4 grid items-start gap-4 lg:grid-cols-2">
        <div className="flex flex-col gap-4">
          <Card title="Transaction">
            <KeyValues
              items={[
                { label: "Job", value: <RowLink href={`/admin/jobs/${txn.job_id}`}>{txn.job_code}</RowLink> },
                { label: "Method", value: cash ? "Cash" : label(txn.method) },
                { label: "Amount", value: rupees(txn.amount) },
                { label: "Platform fee", value: rupees(txn.platform_fee) },
                { label: "Pro earning", value: rupees(txn.pro_earning) },
                { label: "Refunded", value: rupees(txn.refunded_amount) },
                { label: "Status", value: <Pill tone={moneyStatusTone(txn.status)}>{label(txn.status)}</Pill> },
              ]}
            />
          </Card>
          {txn.test_mode && <InfoNote tone="amber">This was paid on the practice page. No real money moved.</InfoNote>}
        </div>

        <div id="ledger" className="scroll-mt-6">
          <Card title="Ledger">
            <ol className="flex flex-col gap-4">
              {steps.map((s, i) => (
                <Step
                  key={s.title}
                  title={s.title}
                  time={s.time ?? "Not yet"}
                  state={s.time ? "done" : i === current ? "current" : "waiting"}
                />
              ))}
            </ol>
          </Card>
        </div>
      </div>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          {txn.events.length ? (
            <ul className="flex flex-col gap-3">
              {[...txn.events].reverse().map((e, i) => (
                <li key={i} className="flex items-start justify-between gap-3 text-[13.5px]">
                  <span>
                    <span className="block font-medium text-ink">{label(e.event_type)}</span>
                    {e.note && <span className="block text-[12.5px] text-muted">{e.note}</span>}
                  </span>
                  <span className="shrink-0 text-[12px] text-muted">{timeAgo(e.created_at)}</span>
                </li>
              ))}
            </ul>
          ) : (
            <p className="text-[13.5px] text-muted">No activity yet.</p>
          )}
        </Card>
        <Card title="Related records">
          <ActivityList items={paymentLinks(txn.job_id, txn.customer_id ?? null, txn.professional_id ?? null, "#ledger")} />
        </Card>
      </div>
    </>
  );
}
