"use client";

import { PageHeader, ButtonLink, Card, DataTable, Pill, RowLink } from "@/components/admin/ui";
import { FilterBar, useListFilter } from "@/components/admin/interactive";
import { label, timeAgo, useAdminData } from "@/lib/admin-api";
import { percent, requestFilter, reviewTone, type AiRequest } from "@/data/admin-ai";
import LoadNote from "../staff/_components/LoadNote";

// A-07 Requests & AI Analyses
export default function AiRequestsPage() {
  const { data, loading, error } = useAdminData<{ items: AiRequest[] }>("/admin/ai/requests", ["ai."]);
  const list = useListFilter(data?.items ?? [], (r) => `${r.code} ${r.text} ${r.category ?? ""}`, requestFilter);

  return (
    <>
      <PageHeader
        title="Requests & AI Analyses"
        text="What customers asked and what the AI suggested"
        actions={
          <>
            <ButtonLink href="/admin/ai/knowledge">Knowledge</ButtonLink>
            <ButtonLink href="/admin/ai/models">Models</ButtonLink>
            <ButtonLink href="/admin/ai/safety">Safety rules</ButtonLink>
            <ButtonLink href="/admin/ai/review" variant="primary">
              Review queue
            </ButtonLink>
          </>
        }
      />
      <FilterBar
        query={list.query}
        onQuery={list.setQuery}
        placeholder="Search code or text"
        filters={["All", "Safety", "Low confidence", "Changed by customer"]}
        active={list.filter}
        onFilter={list.setFilter}
      />
      <Card>
        {!data ? (
          <LoadNote loading={loading} error={error} />
        ) : (
          <DataTable
            rows={list.filtered}
            rowKey={(r) => r.id}
            empty="AI requests show here when customers describe a problem in the app."
            columns={[
              { label: "Request", cell: (r) => <RowLink href={`/admin/ai/${r.id}`}>{r.code}</RowLink> },
              { label: "Text", cell: (r) => <span dir="auto" className="line-clamp-2 block w-[220px]">{r.text}</span> },
              { label: "AI guess", cell: (r) => r.category ?? "-" },
              { label: "Confidence", cell: (r) => percent(r.confidence) },
              { label: "Customer chose", cell: (r) => r.customer_category ?? "-" },
              { label: "Safety", cell: (r) => (r.risk_types.length ? <Pill tone="red">{r.risk_types.map(label).join(", ")}</Pill> : "None") },
              { label: "Review", cell: (r) => <Pill tone={reviewTone(r)}>{r.review_status === "NONE" ? "Not needed" : label(r.review_status)}</Pill> },
              { label: "Time", cell: (r) => timeAgo(r.created_at) },
            ]}
          />
        )}
      </Card>
    </>
  );
}
