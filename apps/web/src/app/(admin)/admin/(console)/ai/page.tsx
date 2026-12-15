import { PageHeader, ComingSoon } from "@/components/admin/ui";

// A-07 Requests & AI Analyses (AI module not built yet)
export default function AiRequestsPage() {
  return (
    <>
      <PageHeader title="Requests & AI Analyses" text="What customers asked and what the AI decided" />
      <ComingSoon
        title="AI analysis is on the way"
        text="Once the AI module is live, every customer request and the AI's assessment will show here. Requests are matched without AI for now."
      />
    </>
  );
}
