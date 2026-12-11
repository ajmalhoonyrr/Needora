import { notFound } from "next/navigation";
import { disputes, getDispute, disputeActivity } from "@/data/admin-jobs";
import RecordsRow from "../../../jobs/_components/RecordsRow";
import DecisionForm from "./DecisionForm";

export const instant = false;

export function generateStaticParams() {
  return disputes.map((d) => ({ id: d.id }));
}

// A-39 Dispute decision & refund resolution
export default async function DisputeDecisionPage(props: PageProps<"/admin/disputes/[id]/decision">) {
  const { id } = await props.params;
  const dispute = getDispute(id);
  if (!dispute) notFound();

  return (
    <>
      <DecisionForm dispute={dispute} />
      <RecordsRow
        activity={disputeActivity}
        related={[
          { title: "Linked job", text: "Open the job record", meta: "View", href: `/admin/jobs/${dispute.jobId}` },
          { title: "Customer", text: "Open the customer profile", meta: "View", href: "/admin/customers" },
          { title: "Professional", text: "Open the professional profile", meta: "View", href: "/admin/professionals" },
          { title: "Ledger", text: "Open the ledger entry", meta: "Open", href: "/admin/payments" },
        ]}
      />
    </>
  );
}
