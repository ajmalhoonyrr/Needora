import { PageHeader, Card, DataTable, Pill, StatCard, ActivityList } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { simExamples, matchingActivity, matchingLinks } from "@/data/admin-money";

// A-46 Matching simulation & explainability
export default function MatchingSimulatePage() {
  return (
    <>
      <PageHeader
        title="Matching Simulation"
        text="Compare v7 and v8 on 200 past requests"
        back={{ href: "/admin/matching", label: "Matching" }}
        actions={
          <ConfirmAction
            label="Publish v8"
            variant="primary"
            title="Publish matching v8"
            text="New requests will be matched with the v8 weights. This is recorded in the audit log."
            done="Matching v8 published"
            confirmLabel="Publish"
          />
        }
      />

      <div className="mb-4 grid gap-3 sm:grid-cols-3">
        <StatCard label="Match rate" value="92%" note="+2%" icon="shuffle" tone="green" />
        <StatCard label="Avg response" value="6 min" note="-1 min" icon="bell" tone="green" />
        <StatCard label="Changed top pick" value="18%" icon="users" />
      </div>

      <Card title="Examples" className="mb-4">
        <DataTable
          rows={simExamples}
          rowKey={(r) => r.request}
          columns={[
            { label: "Request", cell: (r) => <span className="font-semibold text-ink">{r.request}</span> },
            { label: "v7 pick", cell: (r) => r.v7 },
            { label: "v8 pick", cell: (r) => r.v8 },
            { label: "Why changed", cell: (r) => <Pill tone={r.v7 === r.v8 ? "blue" : "green"}>{r.why}</Pill> },
          ]}
        />
      </Card>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={matchingActivity} />
        </Card>
        <Card title="Related records">
          <ActivityList items={matchingLinks} />
        </Card>
      </div>
    </>
  );
}
