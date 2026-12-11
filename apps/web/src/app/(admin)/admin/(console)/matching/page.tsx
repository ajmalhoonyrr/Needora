import { PageHeader, ButtonLink, Card, KeyValues, ProgressRow, InfoNote, ActivityList } from "@/components/admin/ui";
import { activeConfig, weightLabels, matchingActivity, matchingLinks } from "@/data/admin-money";

// A-15 Matching configuration
export default function MatchingPage() {
  const { weights } = activeConfig;

  return (
    <>
      <PageHeader
        title="Matching Configuration"
        text="How requests find professionals"
        actions={
          <>
            <ButtonLink href="/admin/matching/simulate" icon="shuffle">
              Simulate
            </ButtonLink>
            <ButtonLink href="/admin/matching/edit" variant="primary" icon="settings">
              Edit
            </ButtonLink>
          </>
        }
      />

      <div className="mb-4 grid items-start gap-4 lg:grid-cols-2">
        <Card title={`Active version ${activeConfig.version}`}>
          <KeyValues
            items={[
              ...weightLabels.map((w) => ({ label: w.long, value: `${weights[w.key]}%` })),
              { label: "Max radius", value: `${activeConfig.maxRadius} km` },
            ]}
          />
        </Card>

        <div className="flex flex-col gap-4">
          <InfoNote>Simulate a change before publishing.</InfoNote>
          <Card title="Current weights">
            <div className="flex flex-col gap-4">
              {weightLabels.map((w) => (
                <ProgressRow key={w.key} label={w.label} percent={weights[w.key]} tone={w.tone} />
              ))}
            </div>
          </Card>
        </div>
      </div>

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
