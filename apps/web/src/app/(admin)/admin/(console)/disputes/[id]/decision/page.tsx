"use client";

import { useParams } from "next/navigation";
import { EmptyState } from "@/components/admin/ui";
import { useAdminData, timeAgo } from "@/lib/admin-api";
import type { ApiDisputeDetail } from "@/data/admin-money";
import RecordsRow from "../../../jobs/_components/RecordsRow";
import DecisionForm from "./DecisionForm";

// A-39 Dispute decision & refund resolution
export default function DisputeDecisionPage() {
  const { id } = useParams<{ id: string }>();
  const { data: dispute, error, loading, reload } = useAdminData<ApiDisputeDetail>(`/admin/disputes/${id}`, ["dispute.", "payment.", "job."]);

  if (loading) return <p className="py-10 text-center text-[13.5px] text-muted">Loading dispute...</p>;
  if (error || !dispute) return <EmptyState title="Could not load this dispute" text={error?.message ?? "Dispute not found."} />;

  const customerId = dispute.job.customer?.id;
  const proId = dispute.job.professional?.id;

  return (
    <>
      <DecisionForm dispute={dispute} onSaved={reload} />
      <RecordsRow
        activity={[...dispute.notes]
          .reverse()
          .slice(0, 4)
          .map((n) => ({ title: n.body, text: n.author ?? "Note", meta: timeAgo(n.created_at) }))}
        related={[
          { title: "Linked job", text: "Open the job record", meta: "View", href: `/admin/jobs/${dispute.job_id}` },
          { title: "Customer", text: "Open the customer profile", meta: "View", href: customerId ? `/admin/customers/${customerId}` : "/admin/customers" },
          { title: "Professional", text: "Open the professional profile", meta: "View", href: proId ? `/admin/professionals/${proId}` : "/admin/professionals" },
          { title: "Ledger", text: "Open the ledger entry", meta: "Open", href: dispute.payment ? `/admin/payments/${dispute.payment.id}` : "/admin/payments" },
        ]}
      />
    </>
  );
}
