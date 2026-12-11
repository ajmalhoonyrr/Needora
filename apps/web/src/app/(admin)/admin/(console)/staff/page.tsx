import { PageHeader, Card, DataTable, Pill, RowLink, ActivityList } from "@/components/admin/ui";
import { Tabs } from "@/components/admin/interactive";
import { staffMembers, staffStatusTone, roleMatrix, permissions, auditEvents } from "@/data/admin-staff";
import { InviteStaffButton } from "./_components/InviteForm";
import BottomCards from "./_components/BottomCards";

// A-18 Staff, Roles & Audit Logs
export default function StaffPage() {
  const staffTable = (
    <DataTable
      rows={staffMembers}
      rowKey={(m) => m.email}
      columns={[
        { label: "Name", cell: (m) => <span className="font-semibold text-ink">{m.name}</span> },
        { label: "Email", cell: (m) => m.email },
        { label: "Role", cell: (m) => m.role },
        { label: "Last active", cell: (m) => m.lastActive },
        { label: "2FA", cell: (m) => (m.twoFactor ? "On" : <span className="font-medium text-[#b42318]">Off</span>) },
        { label: "Status", cell: (m) => <Pill tone={staffStatusTone[m.status]}>{m.status}</Pill> },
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

  const auditTable = (
    <DataTable
      rows={auditEvents}
      rowKey={(e) => e.id}
      columns={[
        { label: "Event", cell: (e) => <RowLink href={`/admin/staff/audit/${e.id}`}>{e.id}</RowLink> },
        { label: "Action", cell: (e) => e.action },
        { label: "Actor", cell: (e) => e.actor },
        { label: "Area", cell: (e) => e.area },
        { label: "Time", cell: (e) => <span className="whitespace-nowrap">{e.time}</span> },
      ]}
    />
  );

  return (
    <>
      <PageHeader title="Staff, Roles & Audit" text="Who can do what, and what they did" actions={<InviteStaffButton />} />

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
