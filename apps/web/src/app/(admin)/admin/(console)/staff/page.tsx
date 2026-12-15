"use client";

import { PageHeader, Card, DataTable, Pill, RowLink, ActivityList } from "@/components/admin/ui";
import { ConfirmAction, Tabs } from "@/components/admin/interactive";
import { api, label, shortDate, useAdminData } from "@/lib/admin-api";
import { staffStatusTone, staffRole, staffRoles, roleMatrix, permissions, type ApiStaff, type AuditEntry } from "@/data/admin-staff";
import { InviteStaffButton } from "./_components/InviteForm";
import BottomCards from "./_components/BottomCards";
import LoadNote from "./_components/LoadNote";

function auditTime(iso: string) {
  return `${shortDate(iso)} ${new Date(iso).toLocaleTimeString("en-PK", { hour: "2-digit", minute: "2-digit" })}`;
}

// A-18 Staff, Roles & Audit Logs
export default function StaffPage() {
  const staff = useAdminData<{ items: ApiStaff[] }>("/admin/staff", ["account."]);
  const audit = useAdminData<{ items: AuditEntry[] }>("/admin/audit?limit=100");

  // removes every staff role the person has
  async function removeStaff(m: ApiStaff) {
    for (const role of m.roles.filter((r) => staffRoles.includes(r))) {
      await api(`/admin/staff/${m.id}/roles/${role}`, { method: "DELETE" });
    }
    await staff.reload();
  }

  const staffTable = !staff.data ? (
    <LoadNote loading={staff.loading} error={staff.error} />
  ) : (
    <DataTable
      rows={staff.data.items}
      rowKey={(m) => m.id}
      columns={[
        { label: "Name", cell: (m) => <span className="font-semibold text-ink">{m.full_name ?? "-"}</span> },
        { label: "Phone", cell: (m) => m.phone },
        { label: "Role", cell: (m) => staffRole(m) },
        { label: "Joined", cell: (m) => shortDate(m.created_at) },
        { label: "Status", cell: (m) => <Pill tone={staffStatusTone[label(m.account_status)] ?? "blue"}>{label(m.account_status)}</Pill> },
        {
          label: "",
          // the server refuses removing your own role and says so
          cell: (m) => (
            <ConfirmAction
              label="Remove"
              small
              variant="danger"
              title={`Remove ${m.full_name ?? m.phone} from staff`}
              text="They lose access to the admin portal. A reason is required for the audit log."
              done="Staff access removed"
              onConfirm={() => removeStaff(m)}
            />
          ),
        },
      ]}
    />
  );

  // each role with what it is allowed to do; the full matrix is on A-52
  const rolesList = (
    <ActivityList
      items={roleMatrix.map((r) => ({
        title: r.role,
        text: permissions.filter((_, i) => r.allowed[i]).join(", "),
        meta: "Edit",
        href: "/admin/staff/roles",
      }))}
    />
  );

  const auditTable = !audit.data ? (
    <LoadNote loading={audit.loading} error={audit.error} />
  ) : (
    <DataTable
      rows={audit.data.items}
      rowKey={(e) => e.id}
      columns={[
        { label: "Event", cell: (e) => <RowLink href={`/admin/staff/audit/${e.id}`}>{e.id.slice(0, 8).toUpperCase()}</RowLink> },
        { label: "Action", cell: (e) => label(e.action) },
        { label: "Actor", cell: (e) => e.admin ?? "-" },
        { label: "Area", cell: (e) => label(e.target_type) },
        { label: "Time", cell: (e) => <span className="whitespace-nowrap">{auditTime(e.created_at)}</span> },
      ]}
    />
  );

  return (
    <>
      <PageHeader title="Staff, Roles & Audit" text="Who can do what, and what they did" actions={<InviteStaffButton onAdded={staff.reload} />} />

      <Card>
        <Tabs
          items={[
            { label: "Staff", content: staffTable },
            { label: "Roles", content: rolesList },
            { label: "Audit log", content: auditTable },
          ]}
        />
      </Card>

      <BottomCards />
    </>
  );
}
