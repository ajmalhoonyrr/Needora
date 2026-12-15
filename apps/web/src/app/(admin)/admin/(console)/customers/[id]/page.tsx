"use client";

import { useParams } from "next/navigation";
import { PageHeader, ButtonLink, StatCard, Card, DataTable, Pill, RowLink, KeyValues, ActivityList, Split, InfoNote } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { customerStatus, customerStatusTone, jobTone, type CustomerDetail } from "@/data/admin-people";
import { auditActivity, type AuditItem } from "@/data/admin-pros";
import { api, useAdminData, rupees, shortDate, label } from "@/lib/admin-api";

// A-20 Customer detail workspace
export default function CustomerDetailPage() {
  const { id } = useParams<{ id: string }>();
  const { data: customer, error, reload } = useAdminData<CustomerDetail>(`/admin/customers/${id}`, ["account.", "job.", "payment.", "dispute."]);
  const activity = useAdminData<{ items: AuditItem[] }>(`/admin/audit?target_type=user&target_id=${id}&limit=4`, ["account."]);

  if (!customer) {
    return (
      <>
        <PageHeader title="Customer" back={{ href: "/admin/customers", label: "Customers" }} />
        <InfoNote tone={error ? "red" : "blue"}>{error ? error.message : "Loading customer..."}</InfoNote>
      </>
    );
  }

  const name = customer.full_name ?? customer.phone;
  const status = customerStatus(customer);
  const suspended = customer.account_status === "SUSPENDED";
  const paid = customer.payments.filter((p) => ["CASH_CONFIRMED", "PAID"].includes(p.status));
  const spent = paid.reduce((sum, p) => sum + p.amount, 0);
  const disputes = customer.jobs.filter((j) => j.status === "DISPUTED").length;

  async function setStatus(reason: string) {
    await api(`/admin/users/${id}/status`, { method: "PATCH", body: { status: suspended ? "ACTIVE" : "SUSPENDED", reason } });
    reload();
    activity.reload();
  }

  return (
    <>
      <PageHeader
        title={name}
        text={`Customer workspace · ${customer.id.slice(0, 8)}`}
        back={{ href: "/admin/customers", label: "Customers" }}
        actions={
          <>
            <ConfirmAction
              label={suspended ? "Reinstate" : "Suspend"}
              variant={suspended ? "ghost" : "danger"}
              title={suspended ? `Reinstate ${name}` : `Suspend ${name}`}
              done={suspended ? "Customer reinstated" : "Customer suspended"}
              onConfirm={setStatus}
            />
            {customer.jobs.length > 0 && (
              <ButtonLink href={`/admin/jobs/${customer.jobs[0].id}`} variant="primary">
                Open job
              </ButtonLink>
            )}
          </>
        }
      />

      <div className="mb-4 grid gap-3 sm:grid-cols-3">
        <StatCard label="Jobs" value={String(customer.jobs.length)} icon="wrench" />
        <StatCard label="Total spent" value={rupees(spent)} icon="wallet" tone="green" />
        <StatCard label="Disputes" value={String(disputes)} icon="alert" tone={disputes ? "amber" : "green"} />
      </div>

      <Split
        side={
          <Card title="Profile">
            <KeyValues
              items={[
                { label: "Phone", value: customer.phone },
                { label: "City", value: customer.city ?? "-" },
                { label: "Joined", value: shortDate(customer.created_at) },
                { label: "Account", value: <Pill tone={customerStatusTone[status]}>{status}</Pill> },
              ]}
            />
          </Card>
        }
      >
        <Card title="Recent jobs">
          <DataTable
            rows={customer.jobs}
            rowKey={(j) => j.id}
            empty="This customer has not booked a job yet."
            columns={[
              { label: "Job", cell: (j) => <RowLink href={`/admin/jobs/${j.id}`}>{j.code}</RowLink> },
              { label: "Category", cell: (j) => j.category.name },
              { label: "Amount", cell: (j) => rupees(customer.payments.find((p) => p.job_id === j.id)?.amount) },
              { label: "Date", cell: (j) => shortDate(j.created_at) },
              { label: "Status", cell: (j) => <Pill tone={jobTone(j.status)}>{label(j.status)}</Pill> },
            ]}
          />
        </Card>
        <div className="grid gap-4 lg:grid-cols-2">
          <Card title="Recent activity">
            <ActivityList items={auditActivity(activity.data?.items ?? [])} />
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
