import Link from "next/link";
import { PageHeader, StatCard, Card, DataTable, Pill, RowLink } from "@/components/admin/ui";
import { ToastButton } from "@/components/admin/interactive";
import { disputes, disputeStats, disputeStatusTone, disputeActivity } from "@/data/admin-jobs";
import RecordsRow from "../jobs/_components/RecordsRow";

// A-12 Disputes
export default function DisputesPage() {
  return (
    <>
      <PageHeader
        title="Disputes"
        text="Open disputes and their age"
        actions={
          <>
            <ToastButton label="Request evidence" message="Evidence request sent to both parties" />
            <ToastButton label="Message parties" variant="primary" message="Message sent to both parties" />
          </>
        }
      />

      <div className="mb-4 grid gap-3 sm:grid-cols-3">
        {disputeStats.map((s) => (
          <StatCard key={s.label} {...s} />
        ))}
      </div>

      <Card>
        <DataTable
          rows={disputes}
          rowKey={(d) => d.id}
          columns={[
            { label: "Dispute", cell: (d) => <RowLink href={`/admin/disputes/${d.id}`}>{d.id}</RowLink> },
            {
              label: "Job",
              cell: (d) => (
                <Link href={`/admin/jobs/${d.jobId}`} className="hover:text-brand-ink hover:underline">
                  {d.jobId}
                </Link>
              ),
            },
            { label: "Raised by", cell: (d) => d.raisedBy },
            { label: "Reason", cell: (d) => d.reason },
            { label: "Age", cell: (d) => d.age },
            { label: "Status", cell: (d) => <Pill tone={disputeStatusTone[d.status]}>{d.status}</Pill> },
          ]}
        />
      </Card>

      <RecordsRow
        activity={disputeActivity}
        related={[
          { title: "Linked job", text: "Open the job record", meta: "View", href: "/admin/jobs/JOB-1179" },
          { title: "Customer", text: "Open the customer profile", meta: "View", href: "/admin/customers" },
          { title: "Professional", text: "Open the professional profile", meta: "View", href: "/admin/professionals" },
          { title: "Ledger", text: "Open the ledger entry", meta: "Open", href: "/admin/payments" },
        ]}
      />
    </>
  );
}
