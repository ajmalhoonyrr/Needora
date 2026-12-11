"use client";

import { PageHeader, ButtonLink, Card, DataTable, Pill, RowLink } from "@/components/admin/ui";
import { FilterBar, ToastButton, useListFilter } from "@/components/admin/interactive";
import { knowledgeItems, kbStatusTone, configActivity, configRelated } from "@/data/admin-ai";
import BottomCards from "../_components/BottomCards";

// A-09 Knowledge Base (RAG)
export default function KnowledgePage() {
  const list = useListFilter(
    knowledgeItems,
    (k) => `${k.title} ${k.category} ${k.tags}`,
    (k) => k.status,
  );

  return (
    <>
      <PageHeader
        title="Knowledge Base"
        text="Items that ground AI answers"
        actions={
          <>
            <ToastButton label="Re-index" message="Re-indexing published items" />
            <ButtonLink href="/admin/ai/knowledge/new" variant="primary">
              New item
            </ButtonLink>
          </>
        }
      />

      <FilterBar
        query={list.query}
        onQuery={list.setQuery}
        placeholder="Search knowledge items"
        filters={["All", "Published", "Draft", "Retired"]}
        active={list.filter}
        onFilter={list.setFilter}
      />

      <Card>
        <DataTable
          rows={list.filtered}
          rowKey={(k) => k.id}
          empty="No knowledge item matches this search or filter."
          columns={[
            { label: "Item", cell: (k) => <RowLink href={`/admin/ai/knowledge/${k.id}`}>{k.title}</RowLink> },
            { label: "Category", cell: (k) => k.category },
            { label: "Language", cell: (k) => k.language },
            { label: "Index", cell: (k) => k.index },
            { label: "Updated", cell: (k) => k.updated },
            { label: "Status", cell: (k) => <Pill tone={kbStatusTone[k.status]}>{k.status}</Pill> },
          ]}
        />
      </Card>

      <BottomCards activity={configActivity} related={configRelated} />
    </>
  );
}
