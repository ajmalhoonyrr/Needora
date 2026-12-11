import { notFound } from "next/navigation";
import AdminIcon from "@/components/admin/AdminIcon";
import { PageHeader, Card, Pill, RowLink, KeyValues, ActivityList, InfoNote } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { reviews, getReview, reviewStatusTone, jobHref, trustActivity, trustLinks } from "@/data/admin-money";

export const instant = false;

export function generateStaticParams() {
  return reviews.map((r) => ({ id: r.id }));
}

// A-40 Review detail & moderation
export default async function ReviewDetailPage(props: PageProps<"/admin/ratings/reviews/[id]">) {
  const { id } = await props.params;
  const review = getReview(id);
  if (!review) notFound();

  return (
    <>
      <PageHeader
        title="Review Moderation"
        text={review.reported ? "Reported review" : `Review by a customer of ${review.pro}`}
        back={{ href: "/admin/ratings", label: "Ratings & Trust" }}
        actions={
          <>
            <ConfirmAction label="Remove" title="Remove this review" done="Review removed" variant="danger" confirmLabel="Remove" />
            {review.reported && (
              <ConfirmAction label="Keep published" icon="shield" title="Keep this review published" done="Report closed, review kept" variant="primary" />
            )}
          </>
        }
      />

      <div className="mb-4 grid items-start gap-4 xl:grid-cols-[minmax(0,1fr)_380px]">
        <div className="flex min-w-0 flex-col gap-4">
          <Card title="Review text">
            <p className="text-[14px] leading-6 text-[#3a4a63]">{review.text}</p>
          </Card>

          <Card title="Report">
            {review.reportedBy ? (
              <div className="flex flex-col gap-2.5">
                <div className="flex items-center gap-3 rounded-xl bg-canvas px-3.5 py-3">
                  <span className="flex size-9 items-center justify-center rounded-[10px] bg-[#fff4dc] text-[#c77a00]">
                    <AdminIcon name="users" className="size-4" />
                  </span>
                  <div>
                    <p className="text-[13.5px] font-semibold text-ink">Reported by</p>
                    <p className="text-[12.5px] text-muted">{review.reportedBy}</p>
                  </div>
                </div>
                <div className="flex items-center gap-3 rounded-xl bg-canvas px-3.5 py-3">
                  <span className="flex size-9 items-center justify-center rounded-[10px] bg-[#fdecec] text-[#dc3b3b]">
                    <AdminIcon name="alert" className="size-4" />
                  </span>
                  <div>
                    <p className="text-[13.5px] font-semibold text-ink">Reason</p>
                    <p className="text-[12.5px] text-muted">{review.reason}</p>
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
              { label: "Job", value: <RowLink href={jobHref(review.job)}>{review.job}</RowLink> },
              { label: "Status", value: <Pill tone={reviewStatusTone[review.status]}>{review.status}</Pill> },
            ]}
          />
        </Card>
      </div>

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
