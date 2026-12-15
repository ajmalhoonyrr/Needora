"use client";

import { useState } from "react";
import Link from "next/link";
import { PageHeader, ButtonLink, Card, KeyValues, InfoNote, Pill, Split, buttonClass } from "@/components/admin/ui";
import { TextArea, TextField } from "@/components/ui/FormFields";
import { api, ApiError, rupees, label } from "@/lib/admin-api";
import { isOpenDispute, type ApiDisputeDetail } from "@/data/admin-money";

// value = outcome sent to POST /admin/disputes/{id}/decision
const outcomes = [
  { value: "RESOLVED_CUSTOMER", title: "Refund full amount", text: "Return the whole payment" },
  { value: "PARTIAL_REFUND", title: "Partial refund", text: "Return part of the payment" },
  { value: "RESOLVED_PRO", title: "Reject dispute", text: "No refund" },
];

// A-39 decision form. The header "Confirm decision" button submits it.
export default function DecisionForm({ dispute, onSaved }: { dispute: ApiDisputeDetail; onSaved: () => void }) {
  const pay = dispute.payment;
  const maxRefund = pay ? pay.amount - pay.refunded_amount : 0;

  const [outcome, setOutcome] = useState(pay ? "PARTIAL_REFUND" : "RESOLVED_PRO");
  const [partial, setPartial] = useState("");
  const [error, setError] = useState("");
  const [amountError, setAmountError] = useState("");
  const [saving, setSaving] = useState(false);
  const [result, setResult] = useState("");

  const done = !isOpenDispute(dispute.status);

  let refund = Number(partial) || 0;
  if (outcome === "RESOLVED_CUSTOMER") refund = maxRefund;
  if (outcome === "RESOLVED_PRO") refund = 0;

  async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const note = String(new FormData(e.currentTarget).get("note") ?? "").trim();
    if (outcome === "PARTIAL_REFUND" && (refund <= 0 || refund > maxRefund)) {
      setAmountError(`Enter an amount between 1 and ${maxRefund}.`);
      return;
    }
    if (note.length < 5) {
      setError("Write a short reason (at least 5 characters).");
      document.getElementById("note")?.focus();
      return;
    }
    setSaving(true);
    try {
      await api(`/admin/disputes/${dispute.id}/decision`, {
        body: { outcome, resolution: note, refund_amount: refund, job_status_after: "CLOSED" },
      });
      setResult(refund > 0 ? `Decision saved. ${rupees(refund)} refund sent for processing.` : "Decision saved. The dispute was rejected with no refund.");
      onSaved();
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Something went wrong. Please try again.");
    } finally {
      setSaving(false);
    }
  }

  const locked = Boolean(result) || done || saving;

  return (
    <>
      <PageHeader
        title="Dispute Decision"
        text={dispute.code}
        back={{ href: `/admin/disputes/${dispute.id}`, label: `${dispute.code} Evidence` }}
        actions={
          !result &&
          !done && (
            <>
              <ButtonLink href={`/admin/disputes/${dispute.id}`}>Cancel</ButtonLink>
              <button type="submit" form="decision-form" disabled={saving} className={buttonClass("primary")}>
                {saving ? "Saving..." : "Confirm decision"}
              </button>
            </>
          )
        }
      />

      {(result || done) && (
        <div role="status" className="mb-4 flex flex-col items-start gap-3">
          <InfoNote tone="green">
            {result || `${label(dispute.status)}: ${dispute.resolution ?? ""}${dispute.refund_amount ? ` (refund ${rupees(dispute.refund_amount)})` : ""}`}
          </InfoNote>
          <Link href="/admin/payments/refunds" className="text-[13px] font-semibold text-brand-ink hover:underline">
            Open refunds
          </Link>
        </div>
      )}

      <Split
        side={
          <Card title="Amounts">
            <KeyValues
              items={[
                { label: "Job total", value: pay ? rupees(pay.amount) : "No payment yet" },
                { label: "Already refunded", value: rupees(pay?.refunded_amount ?? 0) },
                { label: "Refund", value: rupees(refund) },
                { label: "Platform fee", value: rupees(pay?.platform_fee ?? 0) },
              ]}
            />
            {outcome === "PARTIAL_REFUND" && !locked && (
              <div className="mt-3">
                <TextField
                  label="Refund amount (Rs)"
                  name="refund"
                  type="number"
                  min={1}
                  max={maxRefund}
                  value={partial}
                  error={amountError}
                  onChange={(e) => {
                    setPartial(e.target.value);
                    setAmountError("");
                  }}
                />
              </div>
            )}
            <div className="mt-3">
              <InfoNote>
                Proposed: full refund before the visit starts; the visit fee is kept after the professional arrives. To be confirmed by the team.
              </InfoNote>
            </div>
          </Card>
        }
      >
        <form id="decision-form" noValidate onSubmit={handleSubmit} className="flex flex-col gap-4">
          <Card title="Outcome">
            <fieldset>
              <legend className="sr-only">Outcome</legend>
              <div className="flex flex-col gap-2.5">
                {outcomes.map((o) => {
                  // refunds need a payment on the job
                  const disabled = locked || (!pay && o.value !== "RESOLVED_PRO");
                  return (
                    <label
                      key={o.value}
                      className={`flex cursor-pointer items-center gap-3 rounded-xl border-[1.5px] px-4 py-3 transition ${
                        outcome === o.value ? "border-brand bg-brand-soft" : "border-[#d5deef] hover:border-brand/40"
                      }`}
                    >
                      <input
                        type="radio"
                        name="outcome"
                        value={o.value}
                        checked={outcome === o.value}
                        onChange={() => setOutcome(o.value)}
                        disabled={disabled}
                        className="size-4 accent-[#006dfc]"
                      />
                      <span className="min-w-0 flex-1">
                        <span className="block text-[13.5px] font-semibold text-ink">{o.title}</span>
                        <span className="block text-[12.5px] text-muted">{o.text}</span>
                      </span>
                      {outcome === o.value && <Pill>Selected</Pill>}
                    </label>
                  );
                })}
              </div>
            </fieldset>
          </Card>

          <Card title="Reason">
            <TextArea
              label="Internal note"
              name="note"
              rows={3}
              defaultValue={dispute.resolution ?? ""}
              placeholder="Why this outcome?"
              disabled={locked}
              error={error}
              onChange={() => error && setError("")}
            />
          </Card>
        </form>
      </Split>
    </>
  );
}
