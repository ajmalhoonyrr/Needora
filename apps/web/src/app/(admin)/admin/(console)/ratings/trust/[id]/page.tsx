import { notFound } from "next/navigation";
import { PageHeader, Card, Pill, KeyValues, ActivityList, ProgressRow } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { trustProfiles, getTrustProfile, trustActivity, trustLinks } from "@/data/admin-money";

export const instant = false;

export function generateStaticParams() {
  return trustProfiles.map((p) => ({ id: p.id }));
}

// A-41 Trust score breakdown & recalculation
export default async function TrustScorePage(props: PageProps<"/admin/ratings/trust/[id]">) {
  const { id } = await props.params;
  const pro = getTrustProfile(id);
  if (!pro) notFound();

  const change = pro.newScore - pro.score;

  return (
    <>
      <PageHeader
        title="Trust Score"
        text={`${pro.name} · ${pro.score}`}
        back={{ href: "/admin/ratings", label: "Ratings & Trust" }}
        actions={
          <ConfirmAction
            label="Recalculate"
            icon="star"
            variant="primary"
            title={`Recalculate score for ${pro.name}`}
            text={`The score will move from ${pro.score} to ${pro.newScore}. This is recorded in the audit log.`}
            done={`Trust score updated to ${pro.newScore}`}
          />
        }
      />

      <div className="mb-4 grid items-start gap-4 xl:grid-cols-[minmax(0,1fr)_380px]">
        <Card title="Score factors">
          <div className="flex flex-col gap-4">
            {pro.factors.map((f) => (
              <ProgressRow key={f.label} label={f.label} percent={f.weight} tone={f.tone} />
            ))}
          </div>
        </Card>

        <Card title="Result">
          <KeyValues
            items={[
              { label: "Current", value: pro.score },
              {
                label: "After recalculation",
                value: <Pill tone={change < 0 ? "red" : "green"}>{pro.newScore}</Pill>,
              },
              { label: "Last updated", value: pro.updated },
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
