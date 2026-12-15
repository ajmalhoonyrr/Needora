"use client";

import { useState } from "react";
import { PageHeader, Card, DataTable, type Column } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { api } from "@/lib/admin-api";
import { roleMatrix, permissions } from "@/data/admin-staff";
import BottomCards from "../_components/BottomCards";

type Row = (typeof roleMatrix)[number] & { index: number };

// A-52 Role & Permission Matrix
// Permissions are fixed in the backend for now; saving calls PUT /admin/roles (see backend-gaps.md).
export default function RolesPage() {
  const [matrix, setMatrix] = useState(roleMatrix.map((r) => r.allowed));

  function toggle(row: number, col: number) {
    setMatrix(matrix.map((allowed, r) => (r === row ? allowed.map((on, c) => (c === col ? !on : on)) : allowed)));
  }

  const columns: Column<Row>[] = [
    { label: "Permission", cell: (r) => <span className="font-medium text-ink">{r.role}</span> },
    // one checkbox column per permission
    ...permissions.map((perm, col) => ({
      label: perm,
      className: "w-[110px] text-center",
      cell: (r: Row) => (
        <input
          type="checkbox"
          checked={matrix[r.index][col]}
          onChange={() => toggle(r.index, col)}
          aria-label={`${r.role}: ${perm}`}
          className="size-[18px] cursor-pointer accent-brand"
        />
      ),
    })),
  ];

  return (
    <>
      <PageHeader
        title="Role Permissions"
        text="What each role can do"
        back={{ href: "/admin/staff", label: "Staff, Roles & Audit" }}
        actions={
          <ConfirmAction
            label="Save"
            variant="primary"
            title="Save role permissions"
            done="Permissions saved"
            confirmLabel="Save"
            onConfirm={(reason) =>
              api("/admin/roles", {
                method: "PUT",
                body: { roles: roleMatrix.map((r, i) => ({ role: r.role, allowed: permissions.filter((_, c) => matrix[i][c]) })), reason },
              })
            }
          />
        }
      />

      <Card title="Permissions">
        <DataTable rows={roleMatrix.map((r, index) => ({ ...r, index }))} rowKey={(r) => r.role} columns={columns} />
      </Card>

      <BottomCards />
    </>
  );
}
