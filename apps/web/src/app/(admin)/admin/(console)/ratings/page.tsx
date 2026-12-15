"use client";

import { PageHeader, Card, DataTable, Pill, RowLink, StatCard, ActivityList, InfoNote } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { reviewStatus, reviewStatusTone, proRelated, auditActivity, type AdminReview, type AdminPro, type AuditItem } from "@/data/admin-pros";
import { api, useAdminData, shortDate } from "@/lib/admin-api";

// first words of the review stand in for a title
function reviewTitle(r: AdminReview) {
  if (!r.text) return `${r.rating} star rating`;
  return r.text.length > 40 ? `${r.text.slice(0, 40)}...` : r.text;
}

// A-13 Ratings & Trust
export default function RatingsPage() {
  const { data, error, loading } = useAdminData<{ items: AdminReview[] }>("/admin/reviews", ["review.", "job."]);
  const pros = useAdminData<{ items: AdminPro[] }>("/admin/professionals?status=APPROVED&limit=200", ["verification.", "job."]);
  const activity = useAdminData<{ items: AuditItem[] }>("/admin/audit?target_type=review&limit=4", ["review."]);

  const reviews = data?.items ?? [];
  const live = reviews.filter((r) => r.moderation_state !== "REMOVED");
  const avg = live.length ? live.reduce((sum, r) => sum + r.rating, 0) / live.length : 0;
  const reported = reviews.filter((r) => r.moderation_state === "FLAGGED");
  const lowTrust = (pros.data?.items ?? []).filter((p) => p.trust_score < 60).length;

  async function recalculate(reason: string) {
    // endpoint not in the backend yet (see backend-gaps.md)
    await api("/admin/trust/recalculate", { body: { reason } });
    pros.reload();
  }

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
            onConfirm={recalculate}
          />
        }
      />

      <div className="mb-4 grid gap-3 sm:grid-cols-3">
        <StatCard label="Avg rating" value={live.length ? avg.toFixed(1) : "-"} note={`${live.length} reviews`} icon="star" tone="green" />
        <StatCard
          label="Reviews reported"
          value={String(reported.length)}
          icon="alert"
          tone="amber"
          href={reported.length ? `/admin/ratings/reviews/${reported[0].id}` : undefined}
        />
        <StatCard label="Low trust pros" value={String(lowTrust)} note="below 60" icon="shield" tone="red" />
      </div>

      {error && (
        <div className="mb-4">
          <InfoNote tone="red">{error.message}</InfoNote>
        </div>
      )}

      <Card className="mb-4">
        <DataTable
          rows={reviews}
          rowKey={(r) => r.id}
          emptyTitle={loading ? "Loading reviews" : "No reviews yet"}
          empty={loading ? "Please wait a moment." : "Reviews show up here after customers rate a finished job."}
          columns={[
            { label: "Review", cell: (r) => <RowLink href={`/admin/ratings/reviews/${r.id}`}>{reviewTitle(r)}</RowLink> },
            { label: "Professional", cell: (r) => <RowLink href={`/admin/ratings/trust/${r.professional_id}`}>{r.professional}</RowLink> },
            { label: "Rating", cell: (r) => r.rating },
            { label: "Reported", cell: (r) => (r.reported_reason ? "Yes" : "No") },
            { label: "Date", cell: (r) => shortDate(r.created_at) },
            { label: "Status", cell: (r) => <Pill tone={reviewStatusTone[reviewStatus(r.moderation_state)]}>{reviewStatus(r.moderation_state)}</Pill> },
          ]}
        />
      </Card>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={auditActivity(activity.data?.items ?? [])} />
        </Card>
        <Card title="Related records">
          <ActivityList items={proRelated} />
        </Card>
      </div>
    </>
  );
}
