"use client";

import { useParams } from "next/navigation";
import { PageHeader, Card, Pill, KeyValues, ActivityList, ProgressRow, InfoNote } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { proRelated, auditActivity, trustFactors, type AdminProDetail } from "@/data/admin-pros";
import { api, useAdminData, shortDate } from "@/lib/admin-api";

// A-41 Trust score breakdown & recalculation
export default function TrustScorePage() {
  const { id } = useParams<{ id: string }>();
  const { data: pro, error, reload } = useAdminData<AdminProDetail>(`/admin/professionals/${id}`, ["job.", "review.", "verification."]);

  if (!pro) {
    return (
      <>
        <PageHeader title="Trust Score" back={{ href: "/admin/ratings", label: "Ratings & Trust" }} />
        <InfoNote tone={error ? "red" : "blue"}>{error ? error.message : "Loading trust score..."}</InfoNote>
      </>
    );
  }

  const { score: newScore, factors } = trustFactors(pro);
  const change = newScore - pro.trust_score;

  async function recalculate(reason: string) {
    // endpoint not in the backend yet (see backend-gaps.md)
    await api(`/admin/professionals/${id}/recalculate-trust`, { body: { reason } });
    reload();
  }

  return (
    <>
      <PageHeader
        title="Trust Score"
        text={`${pro.name} · ${pro.trust_score}`}
        back={{ href: "/admin/ratings", label: "Ratings & Trust" }}
        actions={
          <ConfirmAction
            label="Recalculate"
            icon="star"
            variant="primary"
            title={`Recalculate score for ${pro.name}`}
            text={`The score will move from ${pro.trust_score} to ${newScore}. This is recorded in the audit log.`}
            done={`Trust score updated to ${newScore}`}
            onConfirm={recalculate}
          />
        }
      />

      <div className="mb-4 grid items-start gap-4 xl:grid-cols-[minmax(0,1fr)_380px]">
        <Card title="Score factors">
          <div className="flex flex-col gap-4">
            {factors.map((f) => (
              <ProgressRow key={f.label} label={f.label} percent={f.percent} tone={f.percent < 60 ? "amber" : "green"} />
            ))}
          </div>
        </Card>

        <Card title="Result">
          <KeyValues
            items={[
              { label: "Current", value: pro.trust_score },
              {
                label: "After recalculation",
                value: <Pill tone={change < 0 ? "red" : "green"}>{newScore}</Pill>,
              },
              { label: "Last job", value: shortDate(pro.jobs[0]?.updated_at) },
            ]}
          />
        </Card>
      </div>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={auditActivity([...pro.review_history].reverse().slice(0, 4))} />
        </Card>
        <Card title="Related records">
          <ActivityList items={proRelated} />
        </Card>
      </div>
    </>
  );
}
