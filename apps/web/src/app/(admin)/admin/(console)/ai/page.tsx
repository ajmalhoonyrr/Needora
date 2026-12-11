"use client";

import { PageHeader, Card, DataTable, Pill, RowLink } from "@/components/admin/ui";
import { FilterBar, useListFilter } from "@/components/admin/interactive";
import { requestRows, requestStatusTone, confidenceTone, caseActivity, caseRelated } from "@/data/admin-ai";
import { tones } from "@/data/admin";
import BottomCards from "./_components/BottomCards";

// A-07 Requests & AI Analyses
export default function AiRequestsPage() {
  const list = useListFilter(
    requestRows,
    (r) => `${r.id} ${r.text} ${r.category}`,
    (r) => r.filter ?? "",
  );

  return (
    <>
      <PageHeader title="Requests & AI Analyses" text="What customers asked and what the AI decided" />

      <FilterBar
        query={list.query}
        onQuery={list.setQuery}
        placeholder="Search request ID or text"
        filters={["All", "Low confidence", "Corrected", "Escalated"]}
        active={list.filter}
        onFilter={list.setFilter}
      />

      <Card>
        <DataTable
          rows={list.filtered}
          rowKey={(r) => r.id}
          empty="No request matches this search or filter."
          columns={[
            { label: "Request", cell: (r) => <RowLink href={`/admin/ai/${r.id}`}>{r.id}</RowLink> },
            { label: "Predicted category", cell: (r) => r.category },
            {
              label: "Confidence",
              cell: (r) => <span className={`font-display font-semibold ${tones[confidenceTone(r.confidence)].text}`}>{r.confidence}%</span>,
            },
            { label: "Safety flag", cell: (r) => (r.safetyFlag === "None" ? "None" : <Pill tone="amber">{r.safetyFlag}</Pill>) },
            { label: "Reviewed", cell: (r) => r.reviewed },
            { label: "Status", cell: (r) => <Pill tone={requestStatusTone[r.status]}>{r.status}</Pill> },
          ]}
        />
      </Card>

      <BottomCards activity={caseActivity} related={caseRelated("REQ-2041", "CUS-0412")} />
    </>
  );
}
