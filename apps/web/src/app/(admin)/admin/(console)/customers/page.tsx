"use client";

import { PageHeader, Card, buttonClass, DataTable, Pill, RowLink, ActivityList, InfoNote } from "@/components/admin/ui";
import { FilterBar, useListFilter } from "@/components/admin/interactive";
import AdminIcon from "@/components/admin/AdminIcon";
import { customerStatus, customerStatusTone, type AdminCustomer } from "@/data/admin-people";
import { auditActivity, type AuditItem } from "@/data/admin-pros";
import { useAdminData, shortDate } from "@/lib/admin-api";

// download the loaded list as a csv file
function exportCsv(rows: AdminCustomer[]) {
  const lines = [["Name", "Phone", "City", "Jobs", "Spent", "Status", "Joined"].join(",")];
  for (const c of rows) {
    lines.push([c.full_name ?? "", c.phone, c.city ?? "", c.jobs, c.spent, c.account_status, c.created_at ?? ""].map((v) => `"${v}"`).join(","));
  }
  const link = document.createElement("a");
  link.href = URL.createObjectURL(new Blob([lines.join("\n")], { type: "text/csv" }));
  link.download = "needora-customers.csv";
  link.click();
}

// A-03 Customers
export default function CustomersPage() {
  const { data, error, loading } = useAdminData<{ items: AdminCustomer[] }>("/admin/customers?limit=200", ["account.", "job."]);
  const activity = useAdminData<{ items: AuditItem[] }>("/admin/audit?target_type=user&limit=4", ["account."]);
  const customers = data?.items ?? [];

  const list = useListFilter(
    customers,
    (c) => `${c.full_name} ${c.phone} ${c.id} ${c.city}`,
    (c) => customerStatus(c),
  );

  return (
    <>
      <PageHeader
        title="Customers"
        text={`${customers.length} registered customers`}
        actions={
          <button type="button" onClick={() => exportCsv(list.filtered)} disabled={!customers.length} className={buttonClass("ghost")}>
            <AdminIcon name="download" className="size-4" />
            Export
          </button>
        }
      />

      <FilterBar
        query={list.query}
        onQuery={list.setQuery}
        placeholder="Search name, phone or ID"
        filters={["All", "Active", "Suspended", "New"]}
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
          rowKey={(c) => c.id}
          emptyTitle={loading ? "Loading customers" : "No customers match your filters"}
          empty={loading ? "Please wait a moment." : "Try clearing a filter or searching with a different name or phone number."}
          emptyAction={
            !loading && (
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
            )
          }
          columns={[
            {
              label: "Customer",
              cell: (c) => (
                <>
                  <RowLink href={`/admin/customers/${c.id}`}>{c.full_name ?? "No name yet"}</RowLink>
                  <span className="block text-[12px] text-muted">{c.id.slice(0, 8)}</span>
                </>
              ),
            },
            { label: "Phone", cell: (c) => c.phone },
            { label: "City", cell: (c) => c.city ?? "-" },
            { label: "Jobs", cell: (c) => c.jobs },
            { label: "Joined", cell: (c) => shortDate(c.created_at) },
            { label: "Status", cell: (c) => <Pill tone={customerStatusTone[customerStatus(c)]}>{customerStatus(c)}</Pill> },
          ]}
        />
      </Card>

      <Card title="Recent activity">
        <ActivityList items={auditActivity(activity.data?.items ?? [])} />
      </Card>
    </>
  );
}
