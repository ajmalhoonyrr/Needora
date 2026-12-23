"use client";

import { PageHeader, Card, DataTable, Pill, StatCard, StatGrid, KeyValues, InfoNote } from "@/components/admin/ui";
import { shortDate, useAdminData } from "@/lib/admin-api";
import { percent, type AiModels } from "@/data/admin-ai";
import type { ApiCategory } from "@/data/admin-catalogue";
import LoadNote from "../../staff/_components/LoadNote";

// A-32 AI Model, Provider & Prompt Registry
export default function AiModelsPage() {
  const { data, loading, error } = useAdminData<AiModels>("/admin/ai/models", ["ai.", "settings."]);
  const categories = useAdminData<{ items: ApiCategory[] }>("/admin/categories", ["catalogue."]);
  if (!data) {
    return (
      <>
        <PageHeader title="AI Models" />
        <Card>
          <LoadNote loading={loading} error={error} />
        </Card>
      </>
    );
  }

  const { classifier, llm, last_30_days: month } = data;
  const m = classifier.metrics;
  const name = (slug: string) => categories.data?.items.find((c) => c.slug === slug)?.name ?? slug;
  const llmState = !llm.configured ? "No key added" : llm.enabled ? "Active" : "Switched off";

  return (
    <>
      <PageHeader title="AI Models" text="What is running and how well it does" back={{ href: "/admin/ai", label: "Requests & AI Analyses" }} />

      <StatGrid>
        <StatCard label="Requests (30 days)" value={String(month.requests)} icon="chart" />
        <StatCard label="Customer agreed" value={month.agreed === null ? "-" : percent(month.agreed)} note={`${month.customer_answered} answered`} tone="green" icon="users" />
        <StatCard label="Test score (macro F1)" value={m.test_macro_f1?.toFixed(2) ?? "-"} note="Target 0.80" icon="chart" />
        <StatCard label="Waiting for review" value={String(data.pending_reviews)} tone="amber" icon="alert" href="/admin/ai/review" />
      </StatGrid>

      <div className="grid items-start gap-4 lg:grid-cols-2">
        <Card title="Category classifier" action={<Pill tone={classifier.ready && classifier.enabled ? "green" : "red"}>{!classifier.ready ? "Not loaded" : classifier.enabled ? "Active" : "Switched off"}</Pill>}>
          <KeyValues
            items={[
              { label: "Version", value: classifier.version },
              { label: "Trained", value: shortDate(m.trained_at) },
              { label: "Training examples", value: m.rows?.train ?? "-" },
              { label: "Test accuracy", value: percent(m.test_accuracy) },
              { label: "Right answer in top two", value: percent(m.test_top2_accuracy) },
              { label: "Accuracy when sure (75%+)", value: percent(m.high_confidence?.accuracy) },
            ]}
          />
          <div className="mt-3">
            <InfoNote tone="amber">Trained and tested on complaints written by the team, not on real customer requests. Check it again with real requests.</InfoNote>
          </div>
        </Card>

        <Card title="Follow-up questions" action={<Pill tone={llmState === "Active" ? "green" : "amber"}>{llmState}</Pill>}>
          <KeyValues
            items={[
              { label: "Provider", value: "Google Gemini" },
              { label: "Model", value: llm.model },
              { label: "Used (30 days)", value: month.llm_used },
              { label: "When it is off or fails", value: "Fixed questions" },
            ]}
          />
        </Card>
      </div>

      <Card title="Test result per category" className="mt-4">
        <DataTable
          rows={Object.entries(m.per_class ?? {}).map(([slug, score]) => ({ slug, ...score }))}
          rowKey={(r) => r.slug}
          columns={[
            { label: "Category", cell: (r) => <span className="font-semibold text-ink">{name(r.slug)}</span> },
            { label: "Precision", cell: (r) => percent(r.precision) },
            { label: "Recall", cell: (r) => percent(r.recall) },
            { label: "F1", cell: (r) => r.f1.toFixed(2) },
          ]}
        />
      </Card>
    </>
  );
}
