"use client";

import { useState } from "react";
import { PageHeader, Card, InfoNote, buttonClass } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { TextField } from "@/components/ui/FormFields";
import { thresholds, configActivity, configRelated } from "@/data/admin-ai";
import BottomCards from "../_components/BottomCards";

function percentError(value: string) {
  const n = Number(value);
  return value.trim() === "" || isNaN(n) || n < 0 || n > 100 ? "Enter a number from 0 to 100." : "";
}

// A-33 AI Safety Rules & Thresholds
export default function AiSafetyPage() {
  const [form, setForm] = useState(thresholds);

  const errors = {
    minConfidence: percentError(form.minConfidence),
    autoReview:
      percentError(form.autoReview) ||
      (Number(form.autoReview) >= Number(form.minConfidence) ? "Must be lower than the minimum confidence." : ""),
    keywords: form.keywords.trim() ? "" : "Add at least one keyword.",
    maxPhotos: /^\d+$/.test(form.maxPhotos) && Number(form.maxPhotos) >= 1 && Number(form.maxPhotos) <= 10 ? "" : "Enter 1 to 10.",
  };
  const valid = Object.values(errors).every((e) => !e);

  function set(field: keyof typeof thresholds) {
    return (e: React.ChangeEvent<HTMLInputElement>) => setForm({ ...form, [field]: e.target.value });
  }

  return (
    <>
      <PageHeader
        title="Safety Rules & Thresholds"
        text="When AI must hand over to people"
        actions={
          valid ? (
            <ConfirmAction label="Save thresholds" variant="primary" title="Save thresholds" done="Thresholds sent for team sign-off" />
          ) : (
            <button type="button" disabled className={buttonClass("primary")}>
              Save thresholds
            </button>
          )
        }
      />

      <Card title="Thresholds">
        <div className="grid gap-4 sm:grid-cols-2">
          <TextField label="Min confidence (%)" name="minConfidence" inputMode="numeric" value={form.minConfidence} onChange={set("minConfidence")} error={errors.minConfidence} />
          <TextField label="Emergency keywords" name="keywords" value={form.keywords} onChange={set("keywords")} error={errors.keywords} />
          <TextField label="Auto-review below (%)" name="autoReview" inputMode="numeric" value={form.autoReview} onChange={set("autoReview")} error={errors.autoReview} />
          <TextField label="Max photos" name="maxPhotos" inputMode="numeric" value={form.maxPhotos} onChange={set("maxPhotos")} error={errors.maxPhotos} />
        </div>
        <div className="mt-4">
          <InfoNote tone="amber">Proposed thresholds. Awaiting team sign-off.</InfoNote>
        </div>
      </Card>

      <BottomCards activity={configActivity} related={configRelated} />
    </>
  );
}
