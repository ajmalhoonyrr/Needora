import { notFound } from "next/navigation";
import { PageHeader, ButtonLink, StatCard, Card, DataTable, Pill, RowLink, KeyValues, ActivityList, Split } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { customers, getCustomer, customerStatusTone, customerJobs, customerActivity } from "@/data/admin-people";

// demo ids are known ahead of time
export const instant = false;

export function generateStaticParams() {
  return customers.map((c) => ({ id: c.id }));
}

// A-20 Customer detail workspace
export default async function CustomerDetailPage(props: PageProps<"/admin/customers/[id]">) {
  const { id } = await props.params;
  const customer = getCustomer(id);
  if (!customer) notFound();

  return (
    <>
      <PageHeader
        title={customer.name}
        text={`Customer workspace · ${customer.id}`}
        back={{ href: "/admin/customers", label: "Customers" }}
        actions={
          <>
            <ConfirmAction
              label={customer.status === "Suspended" ? "Reinstate" : "Suspend"}
              variant={customer.status === "Suspended" ? "ghost" : "danger"}
              title={customer.status === "Suspended" ? `Reinstate ${customer.name}` : `Suspend ${customer.name}`}
              done={customer.status === "Suspended" ? "Customer reinstated" : "Customer suspended"}
            />
            <ButtonLink href={`/admin/jobs/${customerJobs[0].id}`} variant="primary">
              Open job
            </ButtonLink>
          </>
        }
      />

      <div className="mb-4 grid gap-3 sm:grid-cols-3">
        <StatCard label="Jobs" value={String(customer.jobs)} icon="wrench" />
        <StatCard label="Total spent" value={customer.spent} icon="wallet" tone="green" />
        <StatCard label="Disputes" value={String(customer.disputes)} icon="alert" tone={customer.disputes ? "amber" : "green"} />
      </div>

      <Split
        side={
          <Card title="Profile">
            <KeyValues
              items={[
                { label: "Phone", value: customer.phone },
                { label: "City", value: customer.city },
                { label: "Joined", value: customer.joined },
                { label: "Account", value: <Pill tone={customerStatusTone[customer.status]}>{customer.status}</Pill> },
              ]}
            />
          </Card>
        }
      >
        <Card title="Recent jobs">
          <DataTable
            rows={customerJobs}
            rowKey={(j) => j.id}
            columns={[
              { label: "Job", cell: (j) => <RowLink href={`/admin/jobs/${j.id}`}>{j.id}</RowLink> },
              { label: "Category", cell: (j) => j.category },
              { label: "Amount", cell: (j) => j.amount },
              { label: "Date", cell: (j) => j.date },
              { label: "Status", cell: (j) => <Pill tone={j.tone}>{j.status}</Pill> },
            ]}
          />
        </Card>
        <div className="grid gap-4 lg:grid-cols-2">
          <Card title="Recent activity">
            <ActivityList items={customerActivity} />
          </Card>
          <Card title="Related records">
            <ActivityList
              items={[
                { title: "Job history", text: "Open the customer's jobs", href: "/admin/jobs" },
                { title: "Disputes", text: "Open customer disputes", href: "/admin/disputes" },
                { title: "Payments", text: "Payments made by this customer", href: "/admin/payments" },
                { title: "Audit trail", text: "See every change", href: "/admin/staff" },
              ]}
            />
          </Card>
        </div>
      </Split>
    </>
  );
}
