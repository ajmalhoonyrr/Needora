"use client";

import { useState } from "react";
import { PageHeader, ButtonLink, Card, ProgressRow, InfoNote, ActivityList, buttonClass } from "@/components/admin/ui";
import { TextField } from "@/components/ui/FormFields";
import { api, useAdminData, ApiError } from "@/lib/admin-api";
import { weightLabels } from "@/data/admin-money";
import { settingValue, matchingLinks, type Setting, type MatchingWeights } from "@/data/admin";
import { settingActivity, type AuditRow } from "@/data/admin-jobs";
import AdminLoading from "../../loading";

type Errors = { weights?: string; radius?: string; offers?: string; reason?: string; server?: string };
type Activity = { title: string; text?: string; meta?: string };

// A-45 Matching configuration editor
export default function MatchingEditPage() {
  const { data, error, loading, reload } = useAdminData<{ items: Setting[] }>("/admin/settings", ["settings."]);
  const audit = useAdminData<{ items: AuditRow[] }>("/admin/audit?target_type=setting&limit=4", ["settings."]);

  if (loading) return <AdminLoading />;
  if (!data) return <InfoNote tone="red">{error?.message}</InfoNote>;

  // the form only mounts once the live values are here, so it can start from them
  return <MatchingForm settings={data.items} activity={settingActivity(audit.data?.items)} onSaved={reload} />;
}

function MatchingForm({ settings, activity, onSaved }: { settings: Setting[]; activity: Activity[]; onSaved: () => void }) {
  const live = settingValue<MatchingWeights>(settings, "matching_weights", { distance: 0, trust: 0, response: 0, category: 0 });
  const liveRadius = settingValue(settings, "matching_radius_km", 15);
  const liveOffers = settingValue(settings, "matching_max_offers", 5);

  const [weights, setWeights] = useState<Record<keyof MatchingWeights, string>>({
    distance: String(live.distance),
    trust: String(live.trust),
    response: String(live.response),
    category: String(live.category),
  });
  const [radius, setRadius] = useState(String(liveRadius));
  const [offers, setOffers] = useState(String(liveOffers));
  const [reason, setReason] = useState("");
  const [errors, setErrors] = useState<Errors>({});
  const [saved, setSaved] = useState(false);
  const [busy, setBusy] = useState(false);

  const total = weightLabels.reduce((sum, w) => sum + (Number(weights[w.key]) || 0), 0);

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    const next: Errors = {};
    if (total !== 100) next.weights = `Weights must add up to 100. Right now they add up to ${total}.`;
    if (!(Number(radius) >= 1 && Number(radius) <= 50)) next.radius = "Enter a radius from 1 to 50 km.";
    if (!(Number(offers) >= 1 && Number(offers) <= 10)) next.offers = "Enter a number from 1 to 10.";
    if (reason.trim().length < 5) next.reason = "Please write a short reason (at least 5 characters).";
    setErrors(next);
    setSaved(false);
    if (Object.keys(next).length) return;

    // only send the settings that really changed
    const newWeights = {
      distance: Number(weights.distance),
      trust: Number(weights.trust),
      response: Number(weights.response),
      category: Number(weights.category),
    };
    const changes: [string, unknown][] = [];
    if (JSON.stringify(newWeights) !== JSON.stringify(live)) changes.push(["matching_weights", newWeights]);
    if (Number(radius) !== liveRadius) changes.push(["matching_radius_km", Number(radius)]);
    if (Number(offers) !== liveOffers) changes.push(["matching_max_offers", Number(offers)]);

    setBusy(true);
    try {
      for (const [key, value] of changes) {
        await api(`/admin/settings/${key}`, { method: "PATCH", body: { value, reason: reason.trim() } });
      }
      setSaved(true);
      setReason("");
      onSaved();
    } catch (err) {
      setErrors({ server: err instanceof ApiError ? err.message : "Could not save. Please try again." });
    } finally {
      setBusy(false);
    }
  }

  return (
    <>
      <PageHeader
        title="Edit Matching"
        text="Saved changes apply to new requests straight away"
        back={{ href: "/admin/matching", label: "Matching" }}
        actions={
          <>
            <ButtonLink href="/admin/matching/simulate" icon="shuffle">
              Run simulation
            </ButtonLink>
            <button type="submit" form="matching-form" disabled={busy} className={buttonClass("primary")}>
              Save
            </button>
          </>
        }
      />

      <form id="matching-form" noValidate onSubmit={handleSubmit} className="mb-4 grid items-start gap-4 xl:grid-cols-[minmax(0,1fr)_380px]">
        <div className="flex min-w-0 flex-col gap-4">
          <Card title="Weights (must add up to 100)">
            {/* column-first on wider screens: distance and trust on the left, like Figma */}
            <div className="grid gap-4 sm:grid-flow-col sm:grid-cols-2 sm:grid-rows-2">
              {weightLabels.map((w) => (
                <TextField
                  key={w.key}
                  label={`${w.long} (%)`}
                  name={`weight-${w.key}`}
                  inputMode="numeric"
                  value={weights[w.key]}
                  onChange={(e) => {
                    setWeights({ ...weights, [w.key]: e.target.value.replace(/\D/g, "") });
                    setSaved(false);
                  }}
                />
              ))}
            </div>
            {errors.weights && (
              <p role="alert" className="mt-3 text-[13px] text-[#d92d20]">
                {errors.weights}
              </p>
            )}
            {errors.server && (
              <p role="alert" className="mt-3 text-[13px] text-[#d92d20]">
                {errors.server}
              </p>
            )}
            {saved && (
              <p role="status" className="mt-3 rounded-xl bg-[#e8f7f0] px-3.5 py-3 text-[13px] font-medium text-[#027a50]">
                Matching settings saved. New requests use them now.
              </p>
            )}
          </Card>

          <Card title="Limits">
            <div className="grid gap-4 sm:grid-cols-2">
              <TextField
                label="Max radius (km)"
                name="radius"
                inputMode="numeric"
                value={radius}
                onChange={(e) => setRadius(e.target.value.replace(/\D/g, ""))}
                error={errors.radius}
              />
              <TextField
                label="Max offers per request"
                name="offers"
                inputMode="numeric"
                value={offers}
                onChange={(e) => setOffers(e.target.value.replace(/\D/g, ""))}
                error={errors.offers}
              />
            </div>
            <div className="mt-4">
              <TextField
                label="Reason for this change"
                name="reason"
                placeholder="Saved in the audit log"
                value={reason}
                onChange={(e) => setReason(e.target.value)}
                error={errors.reason}
              />
            </div>
          </Card>
        </div>

        <div className="flex min-w-0 flex-col gap-4">
          <Card title="Preview of weights">
            <div className="flex flex-col gap-4">
              {weightLabels.map((w) => (
                <ProgressRow key={w.key} label={w.label} percent={Number(weights[w.key]) || 0} tone={w.tone} />
              ))}
            </div>
          </Card>
          <InfoNote>Run a simulation before publishing.</InfoNote>
        </div>
      </form>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="Recent activity">
          <ActivityList items={activity} />
        </Card>
        <Card title="Related records">
          <ActivityList items={matchingLinks} />
        </Card>
      </div>
    </>
  );
}
