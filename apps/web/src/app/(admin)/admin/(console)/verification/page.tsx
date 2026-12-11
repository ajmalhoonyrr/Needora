"use client";

import { useState } from "react";
import { PageHeader, Card, DataTable, Pill, RowLink, StatCard, ActivityList } from "@/components/admin/ui";
import { FilterBar, ToastButton, useListFilter } from "@/components/admin/interactive";
import { verificationCases, caseStatusTone, proActivity, proRelated, type VerificationCase } from "@/data/admin-pros";

// chips here overlap (an unclaimed case can also be over SLA), so each one is its own test
const chipTest: Record<string, (c: VerificationCase) => boolean> = {
  All: () => true,
  Unclaimed: (c) => c.reviewer === "Unassigned",
  Mine: (c) => c.reviewer === "Ayesha",
  "Over SLA": (c) => c.overSla,
};

// A-05 Verification queue & review
export default function VerificationPage() {
  const [chip, setChip] = useState("All");
  const list = useListFilter(verificationCases, (c) => `${c.applicant} ${c.category} ${c.id}`);
  const rows = list.filtered.filter(chipTest[chip]);

  return (
    <>
      <PageHeader
        title="Verification Queue"
        text="Review professional applications"
        actions={<ToastButton label="Claim application" variant="primary" message="Kamran Yusuf's application is now yours" />}
      />

      <div className="mb-4 grid gap-3 sm:grid-cols-3">
        <StatCard label="In queue" value="19" note="5 over 24h" icon="file" tone="amber" />
        <StatCard label="Avg review time" value="6.2 h" note="-1.1 h" icon="chart" tone="green" />
        <StatCard label="Approved today" value="11" icon="shield" tone="green" />
      </div>

      <FilterBar
        query={list.query}
        onQuery={list.setQuery}
        placeholder="Search applicant"
        filters={Object.keys(chipTest)}
        active={chip}
        onFilter={setChip}
      />

      <Card className="mb-4">
        <DataTable
          rows={rows}
          rowKey={(c) => c.id}
          empty="No application matches this search. Try another name or filter."
          columns={[
            {
              label: "Applicant",
              cell: (c) => (
                <>
                  <RowLink href={`/admin/verification/${c.id}`}>{c.applicant}</RowLink>
                  <span className="block text-[12px] text-muted">{c.id}</span>
                </>
              ),
            },
            { label: "Category", cell: (c) => c.category },
            { label: "Submitted", cell: (c) => (c.overSla ? <span className="font-semibold text-[#b42318]">{c.submitted}</span> : c.submitted) },
            { label: "Documents", cell: (c) => c.documents },
            { label: "Reviewer", cell: (c) => c.reviewer },
            { label: "Status", cell: (c) => <Pill tone={caseStatusTone[c.status]}>{c.status}</Pill> },
          ]}
        />
      </Card>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={proActivity} />
        </Card>
        <Card title="Related records">
          <ActivityList items={proRelated} />
        </Card>
      </div>
    </>
  );
}
