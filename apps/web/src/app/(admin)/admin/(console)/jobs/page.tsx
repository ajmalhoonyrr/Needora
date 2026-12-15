"use client";

import Link from "next/link";
import { PageHeader, Card, DataTable, Pill, RowLink, InfoNote } from "@/components/admin/ui";
import { FilterBar, useListFilter } from "@/components/admin/interactive";
import { useAdminData, rupees, label, timeAgo } from "@/lib/admin-api";
import { jobGroup, jobTone, uniqueTitles, type AdminJob, type AuditRow } from "@/data/admin-jobs";
import RecordsRow from "./_components/RecordsRow";
import AdminLoading from "../loading";

// A-10 Jobs
export default function JobsPage() {
  const { data, error, loading } = useAdminData<{ items: AdminJob[]; total: number }>("/admin/jobs?limit=200", ["job.", "payment."]);
  const audit = useAdminData<{ items: AuditRow[] }>("/admin/audit?target_type=job&limit=4", ["job."]);

  const list = useListFilter(
    data?.items ?? [],
    (j) => `${j.code} ${j.customer.name ?? ""} ${j.professional?.name ?? ""} ${j.category.name}`,
    (j) => jobGroup(j.status),
  );

  if (loading) return <AdminLoading />;
  if (!data) return <InfoNote tone="red">{error?.message}</InfoNote>;

  const activity = uniqueTitles((audit.data?.items ?? []).map((a) => ({
    title: label(a.action),
    text: a.reason ?? `By ${a.admin ?? "staff"}`,
    meta: timeAgo(a.created_at),
  })));

  return (
    <>
      <PageHeader title="Jobs" text={`All jobs across Needora (${data.total})`} />

      <FilterBar
        query={list.query}
        onQuery={list.setQuery}
        placeholder="Search job ID, customer or professional"
        filters={["All", "Open", "In progress", "Disputed", "Completed"]}
        active={list.filter}
        onFilter={list.setFilter}
      />

      <Card>
        <DataTable
          rows={list.filtered}
          rowKey={(j) => j.id}
          empty="No job matches this search. Try another ID or name."
          columns={[
            { label: "Job", cell: (j) => <RowLink href={`/admin/jobs/${j.id}`}>{j.code}</RowLink> },
            {
              label: "Customer",
              cell: (j) => (
                <Link href={`/admin/customers/${j.customer.id}`} className="hover:text-brand-ink hover:underline">
                  {j.customer.name ?? "Customer"}
                </Link>
              ),
            },
            { label: "Professional", cell: (j) => j.professional?.name ?? "Not assigned" },
            { label: "Category", cell: (j) => j.category.name },
            { label: "Amount", cell: (j) => rupees(j.amount ?? j.visit_fee), className: "whitespace-nowrap" },
            { label: "Status", cell: (j) => <Pill tone={jobTone(j.status)}>{label(j.status)}</Pill> },
          ]}
        />
      </Card>

      <RecordsRow
        activity={activity.length ? activity : [{ title: "No staff actions yet", text: "Dispatches, notes and cancellations show here" }]}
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
