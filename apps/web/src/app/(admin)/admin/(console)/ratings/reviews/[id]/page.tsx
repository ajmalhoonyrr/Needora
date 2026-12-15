"use client";

import { useParams } from "next/navigation";
import AdminIcon from "@/components/admin/AdminIcon";
import { PageHeader, Card, Pill, RowLink, KeyValues, ActivityList, InfoNote } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { reviewStatus, reviewStatusTone, proRelated, auditActivity, type AdminReview, type AuditItem } from "@/data/admin-pros";
import { api, useAdminData } from "@/lib/admin-api";

// A-40 Review detail & moderation
export default function ReviewDetailPage() {
  const { id } = useParams<{ id: string }>();
  // there is no single review endpoint, so pick it out of the moderation list
  const { data, error, loading, reload } = useAdminData<{ items: AdminReview[] }>("/admin/reviews", ["review."]);
  const activity = useAdminData<{ items: AuditItem[] }>(`/admin/audit?target_type=review&target_id=${id}&limit=4`, ["review."]);
  const review = data?.items.find((r) => r.id === id);

  if (!review) {
    return (
      <>
        <PageHeader title="Review Moderation" back={{ href: "/admin/ratings", label: "Ratings & Trust" }} />
        <InfoNote tone={error || !loading ? "red" : "blue"}>
          {error ? error.message : loading ? "Loading review..." : "This review could not be found."}
        </InfoNote>
      </>
    );
  }

  const reported = review.moderation_state === "FLAGGED";
  const status = reviewStatus(review.moderation_state);

  function moderate(state: "PUBLISHED" | "REMOVED") {
    return async (reason: string) => {
      await api(`/admin/reviews/${id}/moderate`, { body: { state, reason } });
      reload();
      activity.reload();
    };
  }

  return (
    <>
      <PageHeader
        title="Review Moderation"
        text={reported ? "Reported review" : `Review by a customer of ${review.professional}`}
        back={{ href: "/admin/ratings", label: "Ratings & Trust" }}
        actions={
          <>
            {review.moderation_state !== "REMOVED" && (
              <ConfirmAction
                label="Remove"
                title="Remove this review"
                done="Review removed"
                variant="danger"
                confirmLabel="Remove"
                onConfirm={moderate("REMOVED")}
              />
            )}
            {reported && (
              <ConfirmAction
                label="Keep published"
                icon="shield"
                title="Keep this review published"
                done="Report closed, review kept"
                variant="primary"
                onConfirm={moderate("PUBLISHED")}
              />
            )}
          </>
        }
      />

      <div className="mb-4 grid items-start gap-4 xl:grid-cols-[minmax(0,1fr)_380px]">
        <div className="flex min-w-0 flex-col gap-4">
          <Card title="Review text">
            <p className="text-[14px] leading-6 text-[#3a4a63]">{review.text || "The customer left a rating without text."}</p>
          </Card>

          <Card title="Report">
            {review.reported_reason ? (
              <div className="flex flex-col gap-2.5">
                <div className="flex items-center gap-3 rounded-xl bg-canvas px-3.5 py-3">
                  <span className="flex size-9 items-center justify-center rounded-[10px] bg-[#fff4dc] text-[#c77a00]">
                    <AdminIcon name="users" className="size-4" />
                  </span>
                  <div>
                    <p className="text-[13.5px] font-semibold text-ink">Reported by</p>
                    <p className="text-[12.5px] text-muted">{review.professional} (professional)</p>
                  </div>
                </div>
                <div className="flex items-center gap-3 rounded-xl bg-canvas px-3.5 py-3">
                  <span className="flex size-9 items-center justify-center rounded-[10px] bg-[#fdecec] text-[#dc3b3b]">
                    <AdminIcon name="alert" className="size-4" />
                  </span>
                  <div>
                    <p className="text-[13.5px] font-semibold text-ink">Reason</p>
                    <p className="text-[12.5px] text-muted">{review.reported_reason}</p>
                  </div>
                </div>
              </div>
            ) : (
              <InfoNote>Nobody has reported this review.</InfoNote>
            )}
          </Card>
        </div>

        <Card title="Review">
          <KeyValues
            items={[
              { label: "Rating", value: review.rating },
              { label: "Customer", value: review.customer_name },
              { label: "Job", value: <RowLink href={`/admin/jobs/${review.job_id}`}>{review.job_title}</RowLink> },
              { label: "Status", value: <Pill tone={reviewStatusTone[status]}>{status}</Pill> },
            ]}
          />
        </Card>
      </div>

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
