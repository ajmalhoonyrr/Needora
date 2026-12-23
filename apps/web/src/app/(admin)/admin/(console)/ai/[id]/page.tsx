"use client";

import { useState } from "react";
import { useParams } from "next/navigation";
import { PageHeader, Card, Pill, KeyValues, RowLink } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { SelectField } from "@/components/ui/FormFields";
import { api, label, shortDate, timeAgo, useAdminData } from "@/lib/admin-api";
import { languageName, percent, reviewTone, type AiRequestDetail } from "@/data/admin-ai";
import type { ApiCategory } from "@/data/admin-catalogue";
import LoadNote from "../../staff/_components/LoadNote";

// A-31 AI Request Case Detail & Result Inspector
export default function AiCasePage() {
  const { id } = useParams<{ id: string }>();
  const { data: item, loading, error, reload } = useAdminData<AiRequestDetail>(`/admin/ai/requests/${id}`, ["ai."]);
  const categories = useAdminData<{ items: ApiCategory[] }>("/admin/categories", ["catalogue."]);
  const [picked, setPicked] = useState("");
  const back = { href: "/admin/ai", label: "Requests & AI Analyses" };

  async function decide(decision: string, note: string) {
    const category = categories.data?.items.find((c) => c.name === picked);
    if (decision === "CORRECTED" && !category) throw new Error("Choose the correct category first.");
    await api(`/admin/ai/requests/${id}/review`, { body: { decision, note, category_id: decision === "CORRECTED" ? category?.id : null } });
    await reload();
  }

  if (!item) {
    return (
      <>
        <PageHeader title="AI Case" back={back} />
        <Card>
          <LoadNote loading={loading} error={error} />
        </Card>
      </>
    );
  }

  return (
    <>
      <PageHeader
        title={`AI Case ${item.code}`}
        text={`Sent ${timeAgo(item.created_at)}`}
        back={back}
        actions={
          item.review_status === "NONE" ? (
            <ConfirmAction label="Send to review" variant="primary" title={`Send ${item.code} to review`} done="Added to the review queue" onConfirm={(note) => decide("QUEUE", note)} />
          ) : undefined
        }
      />

      <div className="grid items-start gap-4 lg:grid-cols-3">
        <Card title="Customer request">
          <p dir="auto" className="rounded-xl bg-canvas px-3.5 py-3 text-[13.5px] text-ink">
            {item.text}
          </p>
          <KeyValues
            items={[
              { label: "Customer", value: <RowLink href={`/admin/customers/${item.customer.id}`}>{item.customer.name}</RowLink> },
              { label: "Language", value: languageName(item.language) },
              { label: "Job", value: item.job ? <RowLink href={`/admin/jobs/${item.job.id}`}>{item.job.code}</RowLink> : "Not created" },
              { label: "Customer chose", value: item.customer_category ?? "-" },
            ]}
          />
        </Card>

        <Card title="AI result">
          {item.guesses.length === 0 && <p className="text-[13.5px] text-muted">The text was too short for a guess.</p>}
          <KeyValues
            items={[
              ...item.guesses.map((g) => ({ label: g.name, value: percent(g.confidence) })),
              { label: "Shown to customer", value: { SUGGEST: "One suggestion", CHOOSE: "Top two", MANUAL: "Manual selection" }[item.decision ?? "MANUAL"] ?? "-" },
              { label: "Urgency", value: label(item.urgency) },
              { label: "Safety", value: item.risk_types.length ? <Pill tone="red">{item.risk_types.map(label).join(", ")}</Pill> : <Pill tone="green">Passed</Pill> },
            ]}
          />
        </Card>

        <Card title="Model">
          <KeyValues
            items={[
              { label: "Classifier", value: item.model_version },
              { label: "Questions from", value: item.llm_used ? "Gemini" : "Fixed list" },
              { label: "Time taken", value: `${item.latency_ms} ms` },
            ]}
          />
        </Card>

        <Card title="Review" action={<Pill tone={reviewTone(item)}>{item.review_status === "NONE" ? "Not needed" : label(item.review_status)}</Pill>}>
          {item.review_status === "RESOLVED" ? (
            <KeyValues
              items={[
                { label: "Decision", value: label(item.review_decision) },
                { label: "Correct category", value: item.review_decision === "UNSUPPORTED" ? "None" : (item.corrected_category ?? item.category ?? "-") },
                { label: "Reviewed by", value: item.reviewed_by || "Staff" },
                { label: "Date", value: shortDate(item.reviewed_at) },
                { label: "Note", value: item.review_note || "-" },
              ]}
            />
          ) : (
            <div className="flex flex-col gap-4">
              <SelectField
                label="Correct category"
                name="category"
                placeholder="Choose if the AI was wrong"
                options={(categories.data?.items ?? []).map((c) => c.name)}
                value={picked}
                onChange={(e) => setPicked(e.target.value)}
              />
              <div className="flex flex-wrap gap-2">
                <ConfirmAction small label="AI was right" variant="primary" title="Approve the AI result" done="Result approved" onConfirm={(note) => decide("APPROVED", note)} />
                <ConfirmAction small label="Save correction" title="Save the correct category" done="Correction saved" onConfirm={(note) => decide("CORRECTED", note)} />
                <ConfirmAction small label="Not our service" title="Mark as not supported" done="Marked as not supported" onConfirm={(note) => decide("UNSUPPORTED", note)} />
              </div>
            </div>
          )}
        </Card>

        <Card title="Follow-up questions" className="lg:col-span-2">
          <ul className="flex flex-col gap-2.5">
            {item.questions.map((q) => (
              <li key={q.text} className="rounded-xl bg-canvas px-3.5 py-3 text-[13.5px]">
                <span className="block font-semibold text-ink">{q.text}</span>
                <span className="text-muted">{q.options.join(", ")}</span>
              </li>
            ))}
          </ul>
        </Card>
      </div>
    </>
  );
}
