import { notFound } from "next/navigation";
import { PageHeader, ButtonLink, Card, KeyValues, Split } from "@/components/admin/ui";
import { ToastButton } from "@/components/admin/interactive";
import { disputes, getDispute } from "@/data/admin-jobs";

export const instant = false;

export function generateStaticParams() {
  return disputes.map((d) => ({ id: d.id }));
}

// A-38 Dispute evidence investigation
export default async function DisputeEvidencePage(props: PageProps<"/admin/disputes/[id]">) {
  const { id } = await props.params;
  const dispute = getDispute(id);
  if (!dispute) notFound();

  return (
    <>
      <PageHeader
        title={`${dispute.id} Evidence`}
        text="Both sides of the dispute"
        back={{ href: "/admin/disputes", label: "Disputes" }}
        actions={
          <>
            <ToastButton label="Request more" message="Evidence request sent to both parties" />
            <ButtonLink href={`/admin/disputes/${dispute.id}/decision`} variant="primary">
              Go to decision
            </ButtonLink>
          </>
        }
      />

      <Split
        side={
          <Card title="Case">
            <KeyValues
              items={[
                { label: "Opened", value: `${dispute.age} ago` },
                { label: "Evidence received", value: dispute.evidence },
                { label: "Decision", value: dispute.decision },
              ]}
            />
          </Card>
        }
      >
        <Card title="Statements">
          <div className="grid gap-3 sm:grid-cols-2">
            <div className="rounded-xl bg-canvas p-4">
              <p className="text-[12px] font-medium text-muted">Customer claim</p>
              <p className="mt-1 text-[14px] font-semibold text-ink">{dispute.claim}</p>
            </div>
            <div className="rounded-xl bg-canvas p-4">
              <p className="text-[12px] font-medium text-muted">Professional reply</p>
              <p className="mt-1 text-[14px] font-semibold text-ink">{dispute.reply}</p>
            </div>
          </div>
        </Card>
      </Split>
    </>
  );
}
