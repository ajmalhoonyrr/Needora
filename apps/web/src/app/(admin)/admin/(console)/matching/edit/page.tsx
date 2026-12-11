"use client";

import { useState } from "react";
import { PageHeader, ButtonLink, Card, ProgressRow, InfoNote, ActivityList, buttonClass } from "@/components/admin/ui";
import { TextField } from "@/components/ui/FormFields";
import { activeConfig, weightLabels, matchingActivity, matchingLinks, type Weights } from "@/data/admin-money";

type Errors = { weights?: string; radius?: string; offers?: string };

// A-45 Matching configuration editor
export default function MatchingEditPage() {
  // v8 starts as a copy of the live v7 values
  const [weights, setWeights] = useState<Record<keyof Weights, string>>({
    distance: String(activeConfig.weights.distance),
    trust: String(activeConfig.weights.trust),
    response: String(activeConfig.weights.response),
    category: String(activeConfig.weights.category),
  });
  const [radius, setRadius] = useState(String(activeConfig.maxRadius));
  const [offers, setOffers] = useState(String(activeConfig.maxOffers));
  const [errors, setErrors] = useState<Errors>({});
  const [saved, setSaved] = useState(false);

  const total = weightLabels.reduce((sum, w) => sum + (Number(weights[w.key]) || 0), 0);

  function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    const next: Errors = {};
    if (total !== 100) next.weights = `Weights must add up to 100. Right now they add up to ${total}.`;
    if (!(Number(radius) >= 1 && Number(radius) <= 50)) next.radius = "Enter a radius from 1 to 50 km.";
    if (!(Number(offers) >= 1 && Number(offers) <= 10)) next.offers = "Enter a number from 1 to 10.";
    setErrors(next);
    setSaved(Object.keys(next).length === 0);
  }

  return (
    <>
      <PageHeader
        title="Edit Matching v8"
        text={`Draft based on ${activeConfig.version}`}
        back={{ href: "/admin/matching", label: "Matching" }}
        actions={
          <>
            <ButtonLink href="/admin/matching/simulate" icon="shuffle">
              Run simulation
            </ButtonLink>
            <button type="submit" form="matching-form" className={buttonClass("primary")}>
              Save draft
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
            {saved && (
              <p role="status" className="mt-3 rounded-xl bg-[#e8f7f0] px-3.5 py-3 text-[13px] font-medium text-[#027a50]">
                Draft v8 saved. Run a simulation before publishing.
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
          <ActivityList items={matchingActivity} />
        </Card>
        <Card title="Related records">
          <ActivityList items={matchingLinks} />
        </Card>
      </div>
    </>
  );
}
