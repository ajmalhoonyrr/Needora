import { PageHeader, Card, DataTable, InfoNote, type Column } from "@/components/admin/ui";
import { roleMatrix, permissions } from "@/data/admin-staff";
import BottomCards from "../_components/BottomCards";

type Row = (typeof roleMatrix)[number];

// A-52 Role & Permission Matrix. The API checks these itself, so this page only shows them.
export default function RolesPage() {
  const columns: Column<Row>[] = [
    { label: "Role", cell: (r) => <span className="font-medium text-ink">{r.role}</span> },
    ...permissions.map((perm, col) => ({
      label: perm,
      className: "w-[110px] text-center",
      cell: (r: Row) => <span className={r.allowed[col] ? "font-semibold text-[#027a50]" : "text-muted"}>{r.allowed[col] ? "Yes" : "No"}</span>,
    })),
  ];

  return (
    <>
      <PageHeader title="Role Permissions" text="What each role can do" back={{ href: "/admin/staff", label: "Staff, Roles & Audit" }} />
      <Card title="Permissions">
        <DataTable rows={roleMatrix} rowKey={(r) => r.role} columns={columns} />
        <div className="mt-4">
          <InfoNote>Permissions are fixed for each role. To change what a person can do, change their role in the staff list.</InfoNote>
        </div>
      </Card>
      <BottomCards />
    </>
  );
}
