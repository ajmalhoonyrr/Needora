"use client";

import { PageHeader, Card, DataTable, Pill, RowLink, ActivityList, InfoNote } from "@/components/admin/ui";
import { FilterBar, ToastButton, useListFilter } from "@/components/admin/interactive";
import { proStatus, proStatusTone, proRelated, auditActivity, skillNames, type AdminPro, type AuditItem } from "@/data/admin-pros";
import { useAdminData } from "@/lib/admin-api";

// A-04 Professionals
export default function ProfessionalsPage() {
  const { data, error, loading } = useAdminData<{ items: AdminPro[] }>("/admin/professionals?limit=200", [
    "verification.",
    "account.",
    "pro.updated",
  ]);
  const activity = useAdminData<{ items: AuditItem[] }>("/admin/audit?target_type=professional&limit=4", ["verification.", "account."]);

  const list = useListFilter(
    data?.items ?? [],
    (p) => `${p.name} ${p.id} ${p.phone} ${skillNames(p)} ${p.city}`,
    (p) => proStatus(p),
  );

  return (
    <>
      <PageHeader
        title="Professionals"
        text="Approve, restrict or revoke professionals"
        actions={<ToastButton label="Invite professional" variant="primary" message="Invite link sent" />}
      />

      <FilterBar
        query={list.query}
        onQuery={list.setQuery}
        placeholder="Search name, skill or ID"
        filters={["All", "Active", "Pending", "Restricted"]}
        active={list.filter}
        onFilter={list.setFilter}
      />

      {error && (
        <div className="mb-4">
          <InfoNote tone="red">{error.message}</InfoNote>
        </div>
      )}

      <Card className="mb-4">
        <DataTable
          rows={list.filtered}
          rowKey={(p) => p.id}
          emptyTitle={loading ? "Loading professionals" : "No results"}
          empty={loading ? "Please wait a moment." : "No professional matches this search. Try a different name, skill or ID."}
          columns={[
            {
              label: "Professional",
              cell: (p) => (
                <>
                  <RowLink href={`/admin/professionals/${p.id}`}>{p.name}</RowLink>
                  <span className="block text-[12px] text-muted">{p.phone}</span>
                </>
              ),
            },
            { label: "Category", cell: (p) => skillNames(p) },
            { label: "Area", cell: (p) => p.areas[0]?.area_name ?? p.city ?? "-" },
            { label: "Trust", cell: (p) => p.trust_score },
            { label: "Jobs", cell: (p) => p.jobs_completed },
            { label: "Status", cell: (p) => <Pill tone={proStatusTone[proStatus(p)]}>{proStatus(p)}</Pill> },
          ]}
        />
      </Card>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={auditActivity(activity.data?.items ?? [])} />
        </Card>
        <Card title="Related records">
          <ActivityList items={proRelated} />
        </Card>
      </div>
    </>
  );
}
