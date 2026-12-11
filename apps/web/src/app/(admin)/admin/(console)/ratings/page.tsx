import { PageHeader, Card, DataTable, Pill, RowLink, StatCard, ActivityList } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { reviews, reviewStatusTone, trustActivity, trustLinks } from "@/data/admin-money";

// A-13 Ratings & Trust
export default function RatingsPage() {
  return (
    <>
      <PageHeader
        title="Ratings & Trust"
        text="Reviews and trust scores"
        actions={
          <ConfirmAction
            label="Recalculate trust"
            icon="star"
            variant="primary"
            title="Recalculate all trust scores"
            text="Every professional's trust score is worked out again from their latest jobs. This is recorded in the audit log."
            done="Trust scores recalculated"
          />
        }
      />

      <div className="mb-4 grid gap-3 sm:grid-cols-3">
        <StatCard label="Avg rating" value="4.7" note="+0.1" icon="star" tone="green" />
        <StatCard label="Reviews reported" value="9" note="3 new" icon="alert" tone="amber" href="/admin/ratings/reviews/REV-3298" />
        <StatCard label="Low trust pros" value="6" note="below 60" icon="shield" tone="red" />
      </div>

      <Card className="mb-4">
        <DataTable
          rows={reviews}
          rowKey={(r) => r.id}
          columns={[
            { label: "Review", cell: (r) => <RowLink href={`/admin/ratings/reviews/${r.id}`}>{r.title}</RowLink> },
            { label: "Professional", cell: (r) => <RowLink href={`/admin/ratings/trust/${r.proId}`}>{r.pro}</RowLink> },
            { label: "Rating", cell: (r) => r.rating },
            { label: "Reported", cell: (r) => (r.reported ? "Yes" : "No") },
            { label: "Date", cell: (r) => r.date },
            { label: "Status", cell: (r) => <Pill tone={reviewStatusTone[r.status]}>{r.status}</Pill> },
          ]}
        />
      </Card>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={trustActivity} />
        </Card>
        <Card title="Related records">
          <ActivityList items={trustLinks} />
        </Card>
      </div>
    </>
  );
}
