import { PageHeader, ButtonLink, Card, DataTable, Pill, RowLink } from "@/components/admin/ui";
import { versions, stateTone } from "@/data/admin-catalogue";
import CatalogueFooter from "../_components/CatalogueFooter";

// A-24 Catalogue category list & versions
export default function CategoryVersionsPage() {
  return (
    <>
      <PageHeader
        title="Category Versions"
        text="Drafts and published versions"
        back={{ href: "/admin/catalogue", label: "Catalogue" }}
        actions={
          <>
            <ButtonLink href="/admin/catalogue/publish">Compare versions</ButtonLink>
            <ButtonLink href="/admin/catalogue/plumbing" variant="primary">
              Open editor
            </ButtonLink>
          </>
        }
      />

      <Card>
        <DataTable
          rows={versions}
          rowKey={(v) => v.version}
          columns={[
            {
              label: "Version",
              cell: (v) =>
                v.status === "Draft" ? <RowLink href="/admin/catalogue/publish">{v.version}</RowLink> : <span className="font-semibold text-ink">{v.version}</span>,
            },
            { label: "Changes", cell: (v) => v.changes },
            { label: "Author", cell: (v) => v.author },
            { label: "Date", cell: (v) => v.date },
            { label: "Status", cell: (v) => <Pill tone={stateTone[v.status]}>{v.status}</Pill> },
          ]}
        />
      </Card>

      <CatalogueFooter />
    </>
  );
}
