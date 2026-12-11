"use client";

import { PageHeader, Card, DataTable, Pill, RowLink, ActivityList } from "@/components/admin/ui";
import { FilterBar, ToastButton, useListFilter } from "@/components/admin/interactive";
import { professionals, proStatusTone, proActivity, proRelated } from "@/data/admin-pros";

// A-04 Professionals
export default function ProfessionalsPage() {
  const list = useListFilter(
    professionals,
    (p) => `${p.name} ${p.id} ${p.category} ${p.skills} ${p.area}`,
    (p) => p.status,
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

      <Card className="mb-4">
        <DataTable
          rows={list.filtered}
          rowKey={(p) => p.id}
          empty="No professional matches this search. Try a different name, skill or ID."
          columns={[
            {
              label: "Professional",
              cell: (p) => (
                <>
                  <RowLink href={`/admin/professionals/${p.id}`}>{p.name}</RowLink>
                  <span className="block text-[12px] text-muted">{p.id}</span>
                </>
              ),
            },
            { label: "Category", cell: (p) => p.category },
            { label: "Area", cell: (p) => p.area },
            { label: "Trust", cell: (p) => p.trust },
            { label: "Jobs", cell: (p) => p.jobs },
            { label: "Status", cell: (p) => <Pill tone={proStatusTone[p.status]}>{p.status}</Pill> },
          ]}
        />
      </Card>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={proActivity} />
        </Card>
        <Card title="Related records">
          <ActivityList items={proRelated} />
        </Card>
      </div>
    </>
  );
}
