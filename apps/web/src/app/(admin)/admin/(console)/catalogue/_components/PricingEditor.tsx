"use client";

import { useState } from "react";
import { PageHeader, Card, InfoNote, buttonClass } from "@/components/admin/ui";
import { Modal } from "@/components/admin/interactive";
import { TextField, SelectField } from "@/components/ui/FormFields";
import { api, ApiError } from "@/lib/admin-api";
import { priceUnits, type ApiCategory } from "@/data/admin-catalogue";
import EditorNav from "./EditorNav";
import SavedNote from "./SavedNote";
import CatalogueFooter from "./CatalogueFooter";

function rupees(value: string) {
  return `Rs ${Number(value).toLocaleString("en-PK")}`;
}

type Errors = Partial<Record<"fee" | "min" | "max", string>>;

// A-26 pricing of one category, with a "what the customer sees" preview.
// The visit fee is stored on the category; the price range has no table yet (see backend-gaps.md).
export default function PricingEditor({ category, onSaved }: { category: ApiCategory; onSaved: () => void }) {
  const slug = category.slug;
  const [fee, setFee] = useState(String(category.visit_fee));
  const [min, setMin] = useState("");
  const [max, setMax] = useState("");
  const [unit, setUnit] = useState(priceUnits[0]);
  const [errors, setErrors] = useState<Errors>({});
  const [saved, setSaved] = useState(false);
  const [saveError, setSaveError] = useState("");
  const [preview, setPreview] = useState(false);

  async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const next: Errors = {};
    if (fee === "" || Number(fee) < 0) next.fee = "Enter a visit fee (0 if none).";
    // price range is optional, but if one is given both are needed
    if (min || max) {
      if (!(Number(min) > 0)) next.min = "Enter a minimum price.";
      if (!(Number(max) > 0)) next.max = "Enter a maximum price.";
      else if (Number(max) < Number(min)) next.max = "Max price must be more than the min price.";
    }
    setErrors(next);
    setSaved(false);
    setSaveError("");
    if (Object.keys(next).length) return;

    try {
      await api(`/admin/categories/${category.id}`, { method: "PATCH", body: { visit_fee: Number(fee), reason: "Visit fee changed" } });
      if (min && max) {
        await api(`/admin/categories/${category.id}/pricing`, { method: "PUT", body: { min_price: Number(min), max_price: Number(max), unit } });
      }
      setSaved(true);
      onSaved();
    } catch (err) {
      setSaveError(err instanceof ApiError ? err.message : "Could not save the pricing.");
    }
  }

  const feeText = Number(fee) > 0 ? `${rupees(fee)} visit fee, credited to the final price.` : "No visit fee.";

  return (
    <>
      <PageHeader
        title="Service & Pricing"
        text={category.name}
        back={{ href: "/admin/catalogue", label: "Catalogue" }}
        actions={
          <>
            <button type="button" onClick={() => setPreview(true)} className={buttonClass("ghost")}>
              Simulate display
            </button>
            <button type="submit" form="pricing-form" className={buttonClass("primary")}>
              Save
            </button>
          </>
        }
      />
      <EditorNav slug={slug} />

      <Card title="Pricing rule">
        <form id="pricing-form" onSubmit={handleSubmit} noValidate className="flex flex-col gap-4">
          <div className="grid gap-4 sm:grid-cols-2">
            <TextField label="Base visit fee (Rs)" name="fee" type="number" min={0} inputMode="numeric" value={fee} onChange={(e) => setFee(e.target.value)} error={errors.fee} />
            <TextField label="Max price (Rs)" name="max" type="number" min={0} inputMode="numeric" value={max} onChange={(e) => setMax(e.target.value)} error={errors.max} />
            <TextField label="Min price (Rs)" name="min" type="number" min={0} inputMode="numeric" value={min} onChange={(e) => setMin(e.target.value)} error={errors.min} />
            <SelectField label="Unit" name="unit" placeholder="Choose unit" options={priceUnits} value={unit} onChange={(e) => setUnit(e.target.value)} />
          </div>
          <InfoNote tone="amber">Proposed: {feeText} To be confirmed by the team.</InfoNote>
          {saved && <SavedNote>Pricing saved. Live in all apps.</SavedNote>}
          {saveError && <InfoNote tone="red">{saveError}</InfoNote>}
        </form>
      </Card>

      <CatalogueFooter />

      <Modal open={preview} onClose={() => setPreview(false)} title="Customer display" text="How this price shows in the customer app.">
        <div className="rounded-2xl border border-line bg-canvas px-4 py-3.5">
          <p className="font-display text-[15px] font-semibold text-ink">{category.name}</p>
          {min && max && (
            <p className="mt-1 text-[13.5px] text-brand-ink">
              {rupees(min)} – {rupees(max)} · {unit.toLowerCase()}
            </p>
          )}
          <p className="mt-0.5 text-[12.5px] text-muted">{feeText}</p>
        </div>
      </Modal>
    </>
  );
}
