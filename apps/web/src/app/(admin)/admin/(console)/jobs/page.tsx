"use client";

import Link from "next/link";
import { PageHeader, ButtonLink, Card, DataTable, Pill, RowLink } from "@/components/admin/ui";
import { ConfirmAction, FilterBar, useListFilter } from "@/components/admin/interactive";
import { jobs, jobStatusTone, jobActivity } from "@/data/admin-jobs";
import RecordsRow from "./_components/RecordsRow";

// A-10 Jobs
export default function JobsPage() {
  const list = useListFilter(
    jobs,
    (j) => `${j.id} ${j.customer} ${j.pro} ${j.category}`,
    (j) => j.status,
  );

  return (
    <>
      <PageHeader
        title="Jobs"
        text="All jobs across Needora"
        actions={
          <>
            <ButtonLink href="/admin/jobs/JOB-1182/dispatch" icon="shuffle">
              Reassign
            </ButtonLink>
            <ConfirmAction label="Cancel with reason" variant="danger" title="Cancel a job" done="Job cancelled and both parties notified" />
          </>
        }
      />

      <FilterBar
        query={list.query}
        onQuery={list.setQuery}
        placeholder="Search job ID, customer or professional"
        filters={["All", "In progress", "Disputed", "Completed"]}
        active={list.filter}
        onFilter={list.setFilter}
      />

      <Card>
        <DataTable
          rows={list.filtered}
          rowKey={(j) => j.id}
          empty="No job matches this search. Try another ID or name."
          columns={[
            { label: "Job", cell: (j) => <RowLink href={`/admin/jobs/${j.id}`}>{j.id}</RowLink> },
            {
              label: "Customer",
              cell: (j) => (
                <Link href={`/admin/customers/${j.customerId}`} className="hover:text-brand-ink hover:underline">
                  {j.customer}
                </Link>
              ),
            },
            { label: "Professional", cell: (j) => j.pro },
            { label: "Category", cell: (j) => j.category },
            { label: "Amount", cell: (j) => j.amount, className: "whitespace-nowrap" },
            { label: "Status", cell: (j) => <Pill tone={jobStatusTone[j.status]}>{j.status}</Pill> },
          ]}
        />
      </Card>

      <RecordsRow
        activity={jobActivity}
        related={[
          { title: "Customer", text: "Open the customer profile", meta: "View", href: "/admin/customers" },
          { title: "Professional", text: "Open the professional profile", meta: "View", href: "/admin/professionals" },
          { title: "AI analysis", text: "Open the request analysis", meta: "View", href: "/admin/ai" },
          { title: "Payment", text: "Open the transaction", meta: "Open", href: "/admin/payments" },
        ]}
      />
    </>
  );
}
