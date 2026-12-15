"use client";

import { PageHeader, ButtonLink, Card, DataTable, Pill, EmptyState } from "@/components/admin/ui";
import { label, shortDate, useAdminData } from "@/lib/admin-api";
import { stateTone } from "@/data/admin-catalogue";
import type { AuditEntry } from "@/data/admin-staff";
import CatalogueFooter from "../_components/CatalogueFooter";
import LoadNote from "../../staff/_components/LoadNote";
import { useCategories } from "../_components/useCategory";

// what changed, from the audit meta (e.g. "visit_fee, name" or "Geyser")
function changeText(a: AuditEntry) {
  const meta = a.meta ?? {};
  if (meta.changes && typeof meta.changes === "object") return `${label(a.action)}: ${Object.keys(meta.changes).join(", ")}`;
  if (meta.name) return `${label(a.action)}: ${String(meta.name)}`;
  return label(a.action);
}

// A-24 Catalogue category list & versions
// The backend has no catalogue versions yet, so every saved change (audit log) is listed here.
export default function CategoryVersionsPage() {
  const { data, loading, error } = useAdminData<{ items: AuditEntry[] }>("/admin/audit?target_type=category&limit=100", ["catalogue."]);
  const categories = useCategories().data?.items ?? [];
  const nameOf = (id: string | null) => categories.find((c) => c.id === id)?.name ?? "-";
  const first = categories[0];

  return (
    <>
      <PageHeader
        title="Category Versions"
        text="Saved catalogue changes"
        back={{ href: "/admin/catalogue", label: "Catalogue" }}
        actions={
          <>
            <ButtonLink href="/admin/catalogue/publish">Compare versions</ButtonLink>
            {first && (
              <ButtonLink href={`/admin/catalogue/${first.slug}`} variant="primary">
                Open editor
              </ButtonLink>
            )}
          </>
        }
      />

      <Card>
        {!data ? (
          <LoadNote loading={loading} error={error} />
        ) : data.items.length === 0 ? (
          <EmptyState title="No changes yet" text="Saved category changes will show here." />
        ) : (
          <DataTable
            rows={data.items}
            rowKey={(a) => a.id}
            columns={[
              { label: "Category", cell: (a) => <span className="font-semibold text-ink">{nameOf(a.target_id)}</span> },
              { label: "Changes", cell: (a) => changeText(a) },
              { label: "Author", cell: (a) => a.admin ?? "-" },
              { label: "Date", cell: (a) => shortDate(a.created_at) },
              { label: "Status", cell: () => <Pill tone={stateTone.Published}>Published</Pill> },
            ]}
          />
        )}
      </Card>

      <CatalogueFooter />
    </>
  );
}
