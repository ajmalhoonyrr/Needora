"use client";

import { PageHeader, ButtonLink, Card, KeyValues, ProgressRow, InfoNote, ActivityList } from "@/components/admin/ui";
import { useAdminData } from "@/lib/admin-api";
import { weightLabels } from "@/data/admin-money";
import { settingValue, matchingLinks, type Setting, type MatchingWeights } from "@/data/admin";
import { settingActivity, type AuditRow } from "@/data/admin-jobs";
import AdminLoading from "../loading";

// A-15 Matching configuration
export default function MatchingPage() {
  const { data, error, loading } = useAdminData<{ items: Setting[] }>("/admin/settings", ["settings."]);
  const audit = useAdminData<{ items: AuditRow[] }>("/admin/audit?target_type=setting&limit=4", ["settings."]);

  if (loading) return <AdminLoading />;
  if (!data) return <InfoNote tone="red">{error?.message}</InfoNote>;

  const weights = settingValue<MatchingWeights>(data.items, "matching_weights", { distance: 0, trust: 0, response: 0, category: 0 });
  const radius = settingValue(data.items, "matching_radius_km", 0);
  const offers = settingValue(data.items, "matching_max_offers", 0);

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
        <Card title="Active settings">
          <KeyValues
            items={[
              ...weightLabels.map((w) => ({ label: w.long, value: `${weights[w.key]}%` })),
              { label: "Max radius", value: `${radius} km` },
              { label: "Max offers per request", value: offers },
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
          <ActivityList items={settingActivity(audit.data?.items)} />
        </Card>
        <Card title="Related records">
          <ActivityList items={matchingLinks} />
        </Card>
      </div>
    </>
  );
}
