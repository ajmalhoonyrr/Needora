"use client";

import { useState } from "react";
import Link from "next/link";
import { PageHeader, ButtonLink, Card, KeyValues, InfoNote, Pill, Split, buttonClass } from "@/components/admin/ui";
import { TextArea } from "@/components/ui/FormFields";
import { outcomes, rupees, type Dispute } from "@/data/admin-jobs";

// A-39 decision form. The header "Confirm decision" button submits it.
export default function DecisionForm({ dispute }: { dispute: Dispute }) {
  const [outcome, setOutcome] = useState("Partial refund");
  const [error, setError] = useState("");
  const [result, setResult] = useState("");

  let refund = dispute.suggested;
  if (outcome === "Refund full amount") refund = dispute.total;
  if (outcome === "Reject dispute") refund = 0;

  function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const note = String(new FormData(e.currentTarget).get("note") ?? "").trim();
    if (note.length < 5) {
      setError("Write a short reason (at least 5 characters).");
      document.getElementById("note")?.focus();
      return;
    }
    // TODO: POST /api/v1/admin/disputes/{id}/decision
    setResult(refund > 0 ? `Decision saved. ${rupees(refund)} refund sent for processing.` : "Decision saved. The dispute was rejected with no refund.");
  }

  return (
    <>
      <PageHeader
        title="Dispute Decision"
        text={dispute.id}
        back={{ href: `/admin/disputes/${dispute.id}`, label: `${dispute.id} Evidence` }}
        actions={
          !result && (
            <>
              <ButtonLink href={`/admin/disputes/${dispute.id}`}>Cancel</ButtonLink>
              <button type="submit" form="decision-form" className={buttonClass("primary")}>
                Confirm decision
              </button>
            </>
          )
        }
      />

      {result && (
        <div role="status" className="mb-4 flex flex-col items-start gap-3">
          <InfoNote tone="green">{result}</InfoNote>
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
                { label: "Job total", value: rupees(dispute.total) },
                { label: "Suggested refund", value: rupees(refund) },
                { label: "Fee impact", value: "Rs 0" },
              ]}
            />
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
                {outcomes.map((o) => (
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
                      disabled={Boolean(result)}
                      className="size-4 accent-[#006dfc]"
                    />
                    <span className="min-w-0 flex-1">
                      <span className="block text-[13.5px] font-semibold text-ink">{o.value}</span>
                      <span className="block text-[12.5px] text-muted">{o.text}</span>
                    </span>
                    {outcome === o.value && <Pill>Selected</Pill>}
                  </label>
                ))}
              </div>
            </fieldset>
          </Card>

          <Card title="Reason">
            <TextArea
              label="Internal note"
              name="note"
              rows={3}
              defaultValue={dispute.id === "DSP-311" ? "Work partly done" : ""}
              placeholder="Why this outcome?"
              disabled={Boolean(result)}
              error={error}
              onChange={() => error && setError("")}
            />
          </Card>
        </form>
      </Split>
    </>
  );
}
