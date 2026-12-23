"use client";

import { PageHeader, Card, DataTable, Pill, RowLink, InfoNote, ActivityList, EmptyState } from "@/components/admin/ui";
import { api, useAdminData, rupees, shortDate, timeAgo, label } from "@/lib/admin-api";
import { moneyStatusTone, paymentLinks, type ApiPayout } from "@/data/admin-money";
import ReasonButton from "../_components/ReasonButton";

// payout_method is whatever the pro saved, e.g. { provider: "JazzCash", account: "..." }
function methodText(method: ApiPayout["method"]) {
  if (!method) return "-";
  return method.provider ?? method.type ?? method.bank ?? (Object.values(method)[0] || "-");
}

// A-43 Payout requests from professionals
export default function PayoutsPage() {
  const { data, error, loading, reload } = useAdminData<{ items: ApiPayout[] }>("/admin/payouts", ["payout.", "payment."]);

  const rows = data?.items ?? [];
  const waiting = rows.filter((p) => p.status === "REQUESTED");
  const total = waiting.reduce((sum, p) => sum + p.amount, 0);

  async function decide(p: ApiPayout, status: "PAID" | "REJECTED", note: string) {
    await api(`/admin/payouts/${p.id}/decision`, { body: { status, note } });
    reload();
    return status === "PAID" ? `${p.code} marked as paid` : `${p.code} rejected`;
  }

  return (
    <>
      <PageHeader
        title="Payout Requests"
        text={`${waiting.length} waiting · ${rupees(total)}`}
        back={{ href: "/admin/payments", label: "Payments" }}
      />

      <Card className="mb-4">
        {loading ? (
          <p className="py-10 text-center text-[13.5px] text-muted">Loading payouts...</p>
        ) : error ? (
          <EmptyState title="Could not load payouts" text={error.message} />
        ) : (
          <DataTable
            rows={rows}
            rowKey={(p) => p.id}
            emptyTitle="No payout requests"
            empty="Professionals request payouts from their app."
            columns={[
              { label: "Professional", cell: (p) => <RowLink href={`/admin/professionals/${p.professional_id}`}>{p.professional}</RowLink> },
              { label: "Request", cell: (p) => p.code },
              { label: "Amount", cell: (p) => rupees(p.amount) },
              { label: "Method", cell: (p) => methodText(p.method) },
              { label: "Date", cell: (p) => shortDate(p.created_at) },
              { label: "Status", cell: (p) => <Pill tone={moneyStatusTone(p.status)}>{label(p.status)}</Pill> },
              { label: "Check", cell: (p) => (p.test_money ? <Pill tone="red">Has test payments</Pill> : "-") },
              {
                label: "Action",
                cell: (p) =>
                  p.status === "REQUESTED" ? (
                    <div className="flex gap-2">
                      <ReasonButton
                        small
                        label="Reject"
                        title={`Reject ${p.code}`}
                        text="The professional is told why. This is recorded in the audit log."
                        confirmLabel="Reject"
                        variant="danger"
                        onConfirm={(note) => decide(p, "REJECTED", note)}
                      />
                      <ReasonButton
                        small
                        label="Mark paid"
                        variant="primary"
                        title={`Pay ${p.code}`}
                        text={`Only confirm after ${rupees(p.amount)} has been sent to ${p.professional}. This is recorded in the audit log.`}
                        field="Note"
                        confirmLabel="Mark paid"
                        onConfirm={(note) => decide(p, "PAID", note)}
                      />
                    </div>
                  ) : (
                    <span className="text-[12.5px] text-muted">{p.note || "-"}</span>
                  ),
              },
            ]}
          />
        )}
      </Card>

      <div className="mb-4">
        <InfoNote tone="amber">Proposed: 10% commission, weekly payout every Friday. To be confirmed by the team.</InfoNote>
      </div>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList
            items={rows.slice(0, 4).map((p) => ({
              title: `${p.code} ${label(p.status).toLowerCase()}`,
              text: `${p.professional} · ${rupees(p.amount)}`,
              meta: timeAgo(p.created_at),
            }))}
          />
        </Card>
        <Card title="Related records">
          <ActivityList items={paymentLinks(null, null, rows[0]?.professional_id ?? null, "/admin/payments")} />
        </Card>
      </div>
    </>
  );
}
