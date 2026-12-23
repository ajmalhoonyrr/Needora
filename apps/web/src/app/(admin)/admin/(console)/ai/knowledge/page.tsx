"use client";

import { PageHeader, ButtonLink, Card, DataTable, Pill, RowLink } from "@/components/admin/ui";
import { FilterBar, useListFilter } from "@/components/admin/interactive";
import { label, timeAgo, useAdminData } from "@/lib/admin-api";
import { knowledgeTone, languageName, type KnowledgeItem } from "@/data/admin-ai";
import LoadNote from "../../staff/_components/LoadNote";

// A-09 Knowledge Base
export default function KnowledgePage() {
  const { data, loading, error } = useAdminData<{ items: KnowledgeItem[] }>("/admin/ai/knowledge", []);
  const list = useListFilter(data?.items ?? [], (k) => `${k.title} ${k.category} ${k.tags}`, (k) => label(k.status));

  return (
    <>
      <PageHeader
        title="Knowledge Base"
        text="Approved notes that guide the AI questions"
        back={{ href: "/admin/ai", label: "Requests & AI Analyses" }}
        actions={
          <ButtonLink href="/admin/ai/knowledge/new" variant="primary">
            New item
          </ButtonLink>
        }
      />
      <FilterBar query={list.query} onQuery={list.setQuery} placeholder="Search items" filters={["All", "Published", "Draft", "Retired"]} active={list.filter} onFilter={list.setFilter} />
      <Card>
        {!data ? (
          <LoadNote loading={loading} error={error} />
        ) : (
          <DataTable
            rows={list.filtered}
            rowKey={(k) => k.id}
            emptyTitle="No items"
            empty="Add a note about what professionals need to know before a visit."
            columns={[
              { label: "Item", cell: (k) => <RowLink href={`/admin/ai/knowledge/${k.id}`}>{k.title}</RowLink> },
              { label: "Category", cell: (k) => k.category },
              { label: "Language", cell: (k) => languageName(k.language) },
              { label: "Updated", cell: (k) => timeAgo(k.updated_at) },
              { label: "Status", cell: (k) => <Pill tone={knowledgeTone[k.status]}>{label(k.status)}</Pill> },
            ]}
          />
        )}
      </Card>
    </>
  );
}
