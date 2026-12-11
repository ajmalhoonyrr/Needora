import { notFound } from "next/navigation";
import { PageHeader, Card, Pill, KeyValues } from "@/components/admin/ui";
import { ConfirmAction } from "@/components/admin/interactive";
import { aiRequests, getAiRequest, confidenceTone, confidenceLabel, caseActivity, caseRelated } from "@/data/admin-ai";
import { tones } from "@/data/admin";
import BottomCards from "../_components/BottomCards";

// demo ids are known ahead of time
export const instant = false;

export function generateStaticParams() {
  return aiRequests.map((r) => ({ id: r.id }));
}

// A-31 AI Request Case Detail & Result Inspector
export default async function AiCasePage(props: PageProps<"/admin/ai/[id]">) {
  const { id } = await props.params;
  const req = getAiRequest(id);
  if (!req) notFound();

  const results = [
    { label: "Category", value: req.category.split(" / ")[0], score: req.confidence },
    { label: "Urgency", value: req.urgency, score: req.urgencyConfidence },
  ];

  return (
    <>
      <PageHeader
        title={`AI Case ${req.id}`}
        text="Customer request and model output"
        back={{ href: "/admin/ai", label: "Requests & AI Analyses" }}
        actions={
          <>
            <ConfirmAction label="Override result" title={`Override AI result for ${req.id}`} done="AI result overridden" />
            <ConfirmAction label="Send to review" variant="primary" title={`Send ${req.id} to review`} done="Case sent to the review queue" />
          </>
        }
      />

      <div className="grid items-start gap-4 lg:grid-cols-3">
        <Card title="Customer request">
          <KeyValues
            items={[
              { label: "Text", value: req.text },
              { label: "Photos", value: req.photos },
              { label: "Language", value: req.language },
              { label: "Submitted", value: req.submitted },
            ]}
          />
        </Card>

        <Card title="AI result">
          <ul className="divide-y divide-[#eef2f8]">
            {results.map((r) => (
              <li key={r.label} className="flex items-center justify-between gap-3 py-3 text-[13.5px]">
                <span>
                  <span className="block text-muted">{r.label}</span>
                  <span className="font-semibold text-ink">{r.value}</span>
                </span>
                <span className="flex items-center gap-2">
                  <span className={`font-display font-semibold ${tones[confidenceTone(r.score)].text}`}>{r.score}%</span>
                  <Pill tone={r.score >= 80 ? "green" : "amber"}>{confidenceLabel(r.score)}</Pill>
                </span>
              </li>
            ))}
          </ul>
        </Card>

        <Card title="Provider">
          <KeyValues
            items={[
              { label: "Model", value: req.model },
              { label: "Prompt", value: req.prompt },
              { label: "Latency", value: req.latency },
              { label: "Safety", value: req.safetyFlag === "None" ? <Pill tone="green">Passed</Pill> : <Pill tone="amber">Flagged</Pill> },
            ]}
          />
        </Card>
      </div>

      <BottomCards activity={caseActivity} related={caseRelated(req.id, req.customerId)} />
    </>
  );
}
