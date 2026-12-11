"use client";

import { PageHeader, Card, buttonClass, DataTable, Pill, RowLink, ActivityList } from "@/components/admin/ui";
import { FilterBar, ToastButton, useListFilter } from "@/components/admin/interactive";
import { customers, customerStatusTone, customerActivity } from "@/data/admin-people";

// A-03 Customers
export default function CustomersPage() {
  const list = useListFilter(
    customers,
    (c) => `${c.name} ${c.phone} ${c.id} ${c.city}`,
    (c) => c.status,
  );

  return (
    <>
      <PageHeader
        title="Customers"
        text={`${customers.length} registered customers`}
        actions={<ToastButton label="Export" icon="download" message="Customer list export started" />}
      />

      <FilterBar
        query={list.query}
        onQuery={list.setQuery}
        placeholder="Search name, phone or ID"
        filters={["All", "Active", "Suspended", "New"]}
        active={list.filter}
        onFilter={list.setFilter}
      />

      <Card className="mb-4">
        <DataTable
          rows={list.filtered}
          rowKey={(c) => c.id}
          emptyTitle="No customers match your filters"
          empty="Try clearing a filter or searching with a different name or phone number."
          emptyAction={
            <button
              type="button"
              onClick={() => {
                list.setQuery("");
                list.setFilter("All");
              }}
              className={buttonClass("primary")}
            >
              Clear filters
            </button>
          }
          columns={[
            {
              label: "Customer",
              cell: (c) => (
                <>
                  <RowLink href={`/admin/customers/${c.id}`}>{c.name}</RowLink>
                  <span className="block text-[12px] text-muted">{c.id}</span>
                </>
              ),
            },
            { label: "Phone", cell: (c) => c.phone },
            { label: "City", cell: (c) => c.city },
            { label: "Jobs", cell: (c) => c.jobs },
            { label: "Joined", cell: (c) => c.joined },
            { label: "Status", cell: (c) => <Pill tone={customerStatusTone[c.status]}>{c.status}</Pill> },
          ]}
        />
      </Card>

      <Card title="Recent activity">
        <ActivityList items={customerActivity} />
      </Card>
    </>
  );
}
